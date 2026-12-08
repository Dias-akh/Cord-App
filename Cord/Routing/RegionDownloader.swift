import Foundation
import CordRouting
import CryptoKit
import Compression
import Synchronization
import os

// MARK: - Источник

/// Откуда скачивать регионы. Раскладка на сервере повторяет выход конвейера (`pipeline/build/<регион>/`):
/// `<base>/<регион>/manifest.json`, рядом `<тайл>.crdg.deflate` (или `.crdg`, если в manifest нет `compressed`).
nonisolated enum RoutingRegionSource {
    /// Ключ Info.plist с базовым URL. Пустая строка — источник не настроен.
    static let infoPlistKey = "CordRoutingTilesBaseURL"
    /// Переопределение через UserDefaults (стенд, отладка); важнее Info.plist.
    static let userDefaultsKey = "routing.tilesBaseURL"

    static func baseURL() -> URL? {
        let raw = UserDefaults.standard.string(forKey: userDefaultsKey)
            ?? Bundle.main.object(forInfoDictionaryKey: infoPlistKey) as? String
        guard let trimmed = raw?.trimmingCharacters(in: .whitespacesAndNewlines), !trimmed.isEmpty,
              let url = URL(string: trimmed), url.scheme != nil else { return nil }
        return url
    }

    static func manifestURL(region: String, base: URL) -> URL {
        base.appending(path: region, directoryHint: .isDirectory).appending(path: "manifest.json")
    }

    /// Имя региона или файла годится как один компонент пути (защита от `../` из сети).
    static func isSafePathComponent(_ s: String) -> Bool {
        !s.isEmpty && s.count <= 128 && s != "." && s != ".."
            && s.unicodeScalars.allSatisfy { CharacterSet.alphanumerics.contains($0) || "._-".unicodeScalars.contains($0) }
    }
}

// MARK: - Модели

nonisolated enum RegionDownloadError: Error, Sendable, Equatable, CustomStringConvertible {
    /// Не задан `CordRoutingTilesBaseURL` (Info.plist) или `routing.tilesBaseURL` (UserDefaults).
    case sourceNotConfigured
    case invalidRegionName(String)
    case http(status: Int, url: URL)
    case transport(String)
    case badManifest(String)
    /// Имя файла из manifest нельзя использовать как имя файла на диске.
    case unsafeFileName(String)
    case sizeMismatch(file: String, expected: Int, actual: Int)
    case checksumMismatch(file: String)
    case decompressionFailed(file: String)
    /// Заголовок тайла не совпадает с manifest (другой тайл или другая сборка).
    case tileMismatch(file: String, reason: String)
    case notEnoughSpace(required: Int64, available: Int64)
    case cannotDeleteBundled
    case io(String)

    var description: String {
        switch self {
        case .sourceNotConfigured: "tiles source URL is not configured"
        case .invalidRegionName(let n): "invalid region name '\(n)'"
        case let .http(status, url): "HTTP \(status) for \(url.absoluteString)"
        case .transport(let s): "network error: \(s)"
        case .badManifest(let s): "bad manifest: \(s)"
        case .unsafeFileName(let s): "unsafe file name in manifest: '\(s)'"
        case let .sizeMismatch(f, e, a): "\(f): size \(a), expected \(e)"
        case .checksumMismatch(let f): "\(f): sha256 mismatch"
        case .decompressionFailed(let f): "\(f): deflate decompression failed"
        case let .tileMismatch(f, r): "\(f): \(r)"
        case let .notEnoughSpace(r, a): "not enough space: need \(r) bytes, available \(a)"
        case .cannotDeleteBundled: "bundled dataset cannot be deleted"
        case .io(let s): "file error: \(s)"
        }
    }
}

nonisolated struct RegionInstallOptions: Sendable {
    /// Не скачивать, если такая же сборка (`dataset_id`) этого региона уже установлена (встроена или скачана).
    var skipIfInstalled = true
    /// Брать тайлы с тем же sha256 из уже установленных наборов вместо скачивания.
    var reuseLocalTiles = true
}

nonisolated struct RegionDownloadProgress: Sendable, Equatable {
    /// Сколько байт нужно скачать (без тайлов, взятых из установленных наборов).
    var totalBytes: Int64 = 0
    var downloadedBytes: Int64 = 0
    var completedTiles = 0
    var totalTiles = 0

    var fraction: Double {
        if totalBytes > 0 { return min(1, Double(downloadedBytes) / Double(totalBytes)) }
        return totalTiles > 0 ? Double(completedTiles) / Double(totalTiles) : 0
    }
}

nonisolated enum RegionInstallResult: Sendable {
    case installed(RoutingDataset, downloadedBytes: Int64, reusedTiles: Int, seconds: Double)
    case alreadyInstalled(RoutingDataset)

    var dataset: RoutingDataset {
        switch self {
        case .installed(let d, _, _, _), .alreadyInstalled(let d): d
        }
    }
}

// MARK: - Загрузчик

/// Скачивает и устанавливает набор тайлов по manifest.json (FORMAT.md §13–14):
/// `.deflate` → sha256 сжатого → потоковая распаковка → размер и sha256 распакованного → проверка заголовка
/// тайла (`tile_id`, `dataset_id`) → manifest.json → атомарный перенос набора из staging в datasets.
/// Старые скачанные сборки того же региона после установки удаляются.
///
/// Тяжёлая работа (хеши, распаковка) идёт вне main thread; отмена Task прерывает загрузку,
/// недокачанное удаляется.
nonisolated final class RegionDownloader: Sendable {
    let storage: RoutingStorage
    let datasets: RoutingDatasetStore
    private let transfer: FileTransfer

    init(storage: RoutingStorage = .appDefault, datasets: RoutingDatasetStore = .shared,
         configuration: URLSessionConfiguration = .default) {
        self.storage = storage
        self.datasets = datasets
        self.transfer = FileTransfer(configuration: configuration)
    }

    /// Регион по имени из настроенного источника (`RoutingRegionSource`).
    func install(region: String, options: RegionInstallOptions = .init(),
                 progress: (@Sendable (RegionDownloadProgress) -> Void)? = nil) async throws -> RegionInstallResult {
        guard RoutingRegionSource.isSafePathComponent(region) else { throw RegionDownloadError.invalidRegionName(region) }
        guard let base = RoutingRegionSource.baseURL() else { throw RegionDownloadError.sourceNotConfigured }
        return try await install(manifestURL: RoutingRegionSource.manifestURL(region: region, base: base),
                                 options: options, progress: progress)
    }

    /// Набор по прямому URL manifest.json; тайлы берутся из той же папки.
    @concurrent
    func install(manifestURL: URL, options: RegionInstallOptions = .init(),
                 progress: (@Sendable (RegionDownloadProgress) -> Void)? = nil) async throws -> RegionInstallResult {
        let started = ContinuousClock.now
        try wrapIO { try storage.prepare() }

        let manifestData = try await transfer.data(from: manifestURL)
        let manifest: Manifest
        do { manifest = try Manifest.load(from: manifestData) } catch {
            throw RegionDownloadError.badManifest(String(describing: error))
        }
        let region = manifest.region.name
        guard RoutingRegionSource.isSafePathComponent(region) else { throw RegionDownloadError.invalidRegionName(region) }
        guard RoutingRegionSource.isSafePathComponent(manifest.datasetID) else {
            throw RegionDownloadError.badManifest("bad dataset_id")
        }
        guard !manifest.tiles.isEmpty else { throw RegionDownloadError.badManifest("no tiles") }

        let installed = datasets.datasets()
        if options.skipIfInstalled,
           let existing = installed.first(where: { $0.regionName == region && $0.datasetID == manifest.datasetID }) {
            RoutingLog.logger.info("region \(region, privacy: .public)@\(manifest.datasetID, privacy: .public) already installed (\(existing.source.rawValue, privacy: .public))")
            return .alreadyInstalled(existing)
        }

        let plan = try makePlan(manifest: manifest, manifestURL: manifestURL,
                                installed: options.reuseLocalTiles ? installed : [])
        try checkFreeSpace(for: plan)

        let staging = storage.stagingDirectory.appending(path: UUID().uuidString, directoryHint: .isDirectory)
        try wrapIO { try FileManager.default.createDirectory(at: staging, withIntermediateDirectories: true) }

        do {
            var state = RegionDownloadProgress(
                totalBytes: plan.reduce(0) { $0 + $1.downloadBytes }, totalTiles: plan.count)
            progress?(state)
            for item in plan {
                try Task.checkCancellation()
                let before = state
                try await fetch(item, into: staging, datasetID: manifest.datasetIDValue) { bytes in
                    var p = before
                    p.downloadedBytes = before.downloadedBytes + bytes
                    progress?(p)
                }
                state.downloadedBytes = before.downloadedBytes + item.downloadBytes
                state.completedTiles += 1
                progress?(state)
            }
            try Task.checkCancellation()

            let final = storage.datasetsDirectory.appending(path: "\(region)-\(manifest.datasetID)", directoryHint: .isDirectory)
            try wrapIO {
                try manifestData.write(to: staging.appending(path: "manifest.json"), options: .atomic)
                let fm = FileManager.default
                if fm.fileExists(atPath: final.path) { try fm.removeItem(at: final) }
                try fm.moveItem(at: staging, to: final)
                try RoutingStorage.excludeFromBackup(final)
            }
            for old in installed where old.source == .downloaded && old.regionName == region
                && old.directory.standardizedFileURL != final.standardizedFileURL {
                try? FileManager.default.removeItem(at: old.directory)
            }
            datasets.reload()

            let d = ContinuousClock.now - started
            let seconds = Double(d.components.seconds) + Double(d.components.attoseconds) / 1e18
            let reused = plan.filter { if case .reuse = $0.source { true } else { false } }.count
            RoutingLog.logger.info("region \(region, privacy: .public)@\(manifest.datasetID, privacy: .public) installed: \(plan.count) tiles (\(reused) reused), downloaded \(Double(state.downloadedBytes) / 1_048_576, format: .fixed(precision: 1)) MB in \(seconds, format: .fixed(precision: 1)) s")
            return .installed(RoutingDataset(source: .downloaded, directory: final, manifest: manifest),
                              downloadedBytes: state.downloadedBytes, reusedTiles: reused, seconds: seconds)
        } catch {
            try? FileManager.default.removeItem(at: staging)
            if error is CancellationError {
                RoutingLog.logger.info("region \(region, privacy: .public) download cancelled")
            } else {
                RoutingLog.logger.error("region \(region, privacy: .public) download failed: \(String(describing: error), privacy: .public)")
            }
            throw error
        }
    }

    /// Удаляет скачанный набор. Встроенный удалить нельзя.
    func delete(_ dataset: RoutingDataset) throws {
        guard dataset.source == .downloaded else { throw RegionDownloadError.cannotDeleteBundled }
        let dir = dataset.directory.standardizedFileURL
        guard dir.deletingLastPathComponent().path == storage.datasetsDirectory.standardizedFileURL.path else {
            throw RegionDownloadError.io("dataset is outside the downloads folder")
        }
        try wrapIO { try FileManager.default.removeItem(at: dir) }
        datasets.reload()
        RoutingLog.logger.info("region \(dataset.regionName, privacy: .public)@\(dataset.datasetID, privacy: .public) deleted")
    }

    // MARK: План

    private struct PlannedTile: Sendable {
        enum Source: Sendable {
            case reuse(URL)
            case compressed(URL, Manifest.Compressed)
            case raw(URL)
        }
        let tile: Manifest.Tile
        /// `<тайл>.crdg` — так его ищет `DirectoryTileProvider`.
        let fileName: String
        let source: Source

        var downloadBytes: Int64 {
            switch source {
            case .reuse: 0
            case .compressed(_, let c): Int64(c.size)
            case .raw: Int64(tile.size)
            }
        }
    }

    private func makePlan(manifest: Manifest, manifestURL: URL, installed: [RoutingDataset]) throws -> [PlannedTile] {
        let folder = manifestURL.deletingLastPathComponent()
        var local: [String: URL] = [:]   // sha256 → файл в уже установленном наборе
        for d in installed {
            for t in d.manifest.tiles {
                let url = d.directory.appending(path: t.file)
                if FileManager.default.fileExists(atPath: url.path) { local[t.sha256.lowercased()] = url }
            }
        }
        var seen = Set<UInt16>()
        return try manifest.tiles.map { t in
            let id = TileID(rawValue: t.tileID)
            guard TileID(name: t.name) == id, seen.insert(t.tileID).inserted else {
                throw RegionDownloadError.badManifest("tile \(t.name) / tile_id \(t.tileID)")
            }
            guard t.file == id.fileName else { throw RegionDownloadError.unsafeFileName(t.file) }
            guard t.size >= 128, t.sha256.count == 64 else { throw RegionDownloadError.badManifest("tile \(t.name) size/sha256") }
            if let url = local[t.sha256.lowercased()] {
                return PlannedTile(tile: t, fileName: id.fileName, source: .reuse(url))
            }
            if let c = t.compressed {
                guard c.encoding == "deflate-raw" else { throw RegionDownloadError.badManifest("encoding \(c.encoding)") }
                guard RoutingRegionSource.isSafePathComponent(c.file), c.file.hasSuffix(".deflate") else {
                    throw RegionDownloadError.unsafeFileName(c.file)
                }
                return PlannedTile(tile: t, fileName: id.fileName, source: .compressed(folder.appending(path: c.file), c))
            }
            return PlannedTile(tile: t, fileName: id.fileName, source: .raw(folder.appending(path: t.file)))
        }
    }

    private func checkFreeSpace(for plan: [PlannedTile]) throws {
        // Сжатый файл и распакованный тайл какое-то время лежат вместе; плюс запас 10 МБ.
        let required = plan.reduce(Int64(10 << 20)) { $0 + $1.downloadBytes + Int64($1.tile.size) }
        let values = try? storage.root.resourceValues(forKeys: [.volumeAvailableCapacityForImportantUsageKey])
        if let available = values?.volumeAvailableCapacityForImportantUsage, available > 0, available < required {
            throw RegionDownloadError.notEnoughSpace(required: required, available: available)
        }
    }

    // MARK: Тайл

    private func fetch(_ item: PlannedTile, into staging: URL, datasetID: UInt64?,
                       onBytes: @escaping @Sendable (Int64) -> Void) async throws {
        let target = staging.appending(path: item.fileName)
        let part = staging.appending(path: item.fileName + ".part")
        switch item.source {
        case .reuse(let url):
            try wrapIO { try FileManager.default.copyItem(at: url, to: part) }
        case .compressed(let url, let c):
            let packed = staging.appending(path: c.file)
            try await transfer.download(url, to: packed, onBytes: onBytes)
            try verify(packed, name: c.file, size: c.size, sha256: c.sha256)
            do {
                try Self.inflateRawDeflate(from: packed, to: part)
            } catch {
                throw RegionDownloadError.decompressionFailed(file: c.file)
            }
            try? FileManager.default.removeItem(at: packed)
        case .raw(let url):
            try await transfer.download(url, to: part, onBytes: onBytes)
        }
        try verify(part, name: item.fileName, size: item.tile.size, sha256: item.tile.sha256)

        // Дешёвые проверки заголовка (FORMAT.md §17) и принадлежность к сборке manifest.
        do {
            let tile = try CRDGTile(contentsOf: part)
            guard tile.id.rawValue == item.tile.tileID else {
                throw RegionDownloadError.tileMismatch(file: item.fileName, reason: "header tile_id \(tile.id.name)")
            }
            guard datasetID == nil || tile.header.datasetID == datasetID else {
                throw RegionDownloadError.tileMismatch(file: item.fileName, reason: "dataset_id \(tile.header.datasetIDString)")
            }
        } catch let e as RegionDownloadError {
            throw e
        } catch {
            throw RegionDownloadError.tileMismatch(file: item.fileName, reason: String(describing: error))
        }
        try wrapIO { try FileManager.default.moveItem(at: part, to: target) }
    }

    private func verify(_ url: URL, name: String, size: Int, sha256: String) throws {
        let (hex, actual) = try wrapIO { try Self.sha256(ofFile: url) }
        guard actual == size else { throw RegionDownloadError.sizeMismatch(file: name, expected: size, actual: actual) }
        guard hex == sha256.lowercased() else { throw RegionDownloadError.checksumMismatch(file: name) }
    }

    static func sha256(ofFile url: URL) throws -> (hex: String, size: Int) {
        let handle = try FileHandle(forReadingFrom: url)
        defer { try? handle.close() }
        var hasher = SHA256()
        var size = 0
        while let chunk = try handle.read(upToCount: 1 << 20), !chunk.isEmpty {
            hasher.update(data: chunk)
            size += chunk.count
        }
        return (hasher.finalize().map { String(format: "%02x", $0) }.joined(), size)
    }

    /// Сырой DEFLATE (RFC 1951) — в Compression это `.zlib` (FORMAT.md §13). Потоково, без загрузки в память.
    static func inflateRawDeflate(from source: URL, to destination: URL) throws {
        guard FileManager.default.createFile(atPath: destination.path, contents: nil) else {
            throw RegionDownloadError.io("cannot create \(destination.lastPathComponent)")
        }
        let output = try FileHandle(forWritingTo: destination)
        defer { try? output.close() }
        let input = try FileHandle(forReadingFrom: source)
        defer { try? input.close() }
        let filter = try OutputFilter(.decompress, using: .zlib) { data in
            if let data, !data.isEmpty { try output.write(contentsOf: data) }
        }
        while let chunk = try input.read(upToCount: 1 << 18), !chunk.isEmpty {
            try filter.write(chunk)
        }
        try filter.finalize()
    }

    private func wrapIO<T>(_ body: () throws -> T) throws -> T {
        do { return try body() } catch let e as RegionDownloadError { throw e } catch {
            throw RegionDownloadError.io((error as NSError).localizedDescription)
        }
    }
}

// MARK: - Сеть

/// Скачивание файлов через URLSession с прогрессом по байтам и отменой через Task.
nonisolated final class FileTransfer: NSObject, URLSessionDownloadDelegate, @unchecked Sendable {
    private struct Pending: Sendable {
        let destination: URL
        let continuation: CheckedContinuation<Void, any Error>
        let onBytes: (@Sendable (Int64) -> Void)?
        var failure: RegionDownloadError?
    }

    // `session` записывается один раз в init; остальное состояние — под Mutex.
    private var session: URLSession!
    private let pending = Mutex<[Int: Pending]>([:])

    init(configuration: URLSessionConfiguration) {
        super.init()
        let queue = OperationQueue()
        queue.maxConcurrentOperationCount = 1
        session = URLSession(configuration: configuration, delegate: self, delegateQueue: queue)
    }

    func data(from url: URL) async throws -> Data {
        do {
            let (data, response) = try await session.data(from: url)
            if let failure = Self.httpFailure(response, url: url) { throw failure }
            return data
        } catch let e as RegionDownloadError {
            throw e
        } catch {
            throw Self.map(error)
        }
    }

    func download(_ url: URL, to destination: URL, onBytes: (@Sendable (Int64) -> Void)?) async throws {
        let task = session.downloadTask(with: url)
        let id = task.taskIdentifier
        try await withTaskCancellationHandler {
            try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, any Error>) in
                pending.withLock { $0[id] = Pending(destination: destination, continuation: continuation, onBytes: onBytes) }
                task.resume()
                if Task.isCancelled { task.cancel() }
            }
        } onCancel: {
            task.cancel()
        }
    }

    func urlSession(_ session: URLSession, downloadTask: URLSessionDownloadTask, didWriteData bytesWritten: Int64,
                    totalBytesWritten: Int64, totalBytesExpectedToWrite: Int64) {
        let onBytes = pending.withLock { $0[downloadTask.taskIdentifier]?.onBytes }
        onBytes?(totalBytesWritten)
    }

    func urlSession(_ session: URLSession, downloadTask: URLSessionDownloadTask, didFinishDownloadingTo location: URL) {
        let id = downloadTask.taskIdentifier
        guard let destination = pending.withLock({ $0[id]?.destination }) else { return }
        var failure: RegionDownloadError?
        if let url = downloadTask.originalRequest?.url, let http = Self.httpFailure(downloadTask.response, url: url) {
            failure = http
        } else {
            // Временный файл URLSession удаляется сразу после возврата из этого метода — переносим здесь.
            do {
                let fm = FileManager.default
                if fm.fileExists(atPath: destination.path) { try fm.removeItem(at: destination) }
                try fm.moveItem(at: location, to: destination)
            } catch {
                failure = .io((error as NSError).localizedDescription)
            }
        }
        if let failure { pending.withLock { $0[id]?.failure = failure } }
    }

    func urlSession(_ session: URLSession, task: URLSessionTask, didCompleteWithError error: (any Error)?) {
        guard let entry = pending.withLock({ $0.removeValue(forKey: task.taskIdentifier) }) else { return }
        if let error {
            entry.continuation.resume(throwing: Self.map(error))
        } else if let failure = entry.failure {
            entry.continuation.resume(throwing: failure)
        } else {
            entry.continuation.resume()
        }
    }

    private static func httpFailure(_ response: URLResponse?, url: URL) -> RegionDownloadError? {
        guard let http = response as? HTTPURLResponse, !(200..<300).contains(http.statusCode) else { return nil }
        return .http(status: http.statusCode, url: url)
    }

    private static func map(_ error: any Error) -> any Error {
        if error is CancellationError { return error }
        if let e = error as? URLError {
            if e.code == .cancelled { return CancellationError() }
            return RegionDownloadError.transport("\(e.code.rawValue) \(e.localizedDescription)")
        }
        return RegionDownloadError.transport((error as NSError).localizedDescription)
    }
}
