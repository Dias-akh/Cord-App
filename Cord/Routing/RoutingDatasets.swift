import Foundation
import CordRouting
import Synchronization
import os

/// Общий логгер маршрутизации: Xcode console, а на устройстве — Console.app (категория «Routing»).
nonisolated enum RoutingLog {
    static let logger = Logger(subsystem: Bundle.main.bundleIdentifier ?? "Cord", category: "Routing")
}

/// Набор офлайн-данных маршрутизации: тайлы одной сборки (`dataset_id`) и их manifest.json.
///
/// Роутер не смешивает тайлы разных сборок (FORMAT.md §10.4), поэтому маршрут строится целиком
/// по одному набору. Встроенный набор лежит в бандле, скачанные — в Application Support.
nonisolated struct RoutingDataset: Sendable, Hashable, Identifiable {
    enum Source: String, Sendable, Hashable {
        /// Встроен в приложение (`Cord/RoutingTiles/<регион>/`), работает сразу после установки.
        case bundled
        /// Скачан по manifest.json.
        case downloaded
    }

    let source: Source
    /// Папка с `manifest.json` и `<тайл>.crdg`.
    let directory: URL
    let manifest: Manifest

    var id: String { "\(source.rawValue):\(manifest.region.name):\(manifest.datasetID)" }
    var regionName: String { manifest.region.name }
    /// Название региона из manifest (например, «Заилийский Алатау»).
    var title: String { manifest.region.title ?? manifest.region.name }
    var datasetID: String { manifest.datasetID }
    var buildDate: Date? { manifest.buildTimestamp.flatMap { try? Date($0, strategy: .iso8601) }
    }

    /// Точка лежит в одном из тайлов набора. Тайлы покрывают 1°-клетки региона целиком (FORMAT.md §14),
    /// поэтому проверка по тайлу точнее, чем по bbox региона.
    func covers(_ coordinate: Coordinate) -> Bool {
        guard let tile = TileID(coordinate) else { return false }
        return manifest.tile(tile) != nil
    }
}

/// Реестр установленных наборов данных. Потокобезопасен; читает диск только при первом обращении
/// и после `reload()`.
nonisolated final class RoutingDatasetStore: Sendable {
    static let shared = RoutingDatasetStore()

    /// Папка с встроенными наборами внутри бандла (папка ресурса целиком, см. `explicitFolders` в проекте).
    static let bundledFolderName = "RoutingTiles"

    enum Selection: Sendable, Equatable {
        case dataset(RoutingDataset)
        /// Ни одного набора нет (например, тайлы не попали в сборку).
        case noData
        /// Эти точки (индексы) не покрыты ни одним набором.
        case uncovered([Int])
        /// Каждая точка где-то покрыта, но ни один набор не покрывает все сразу.
        case spansDatasets
    }

    private let bundledRoot: URL?
    private let downloadedRoot: URL?
    private let cache = Mutex<[RoutingDataset]?>(nil)

    init(bundledRoot: URL? = Bundle.main.url(forResource: RoutingDatasetStore.bundledFolderName, withExtension: nil),
         downloadedRoot: URL? = RoutingStorage.appDefault.datasetsDirectory) {
        self.bundledRoot = bundledRoot
        self.downloadedRoot = downloadedRoot
    }

    /// Все установленные наборы: сначала более новые сборки, при равенстве — скачанные.
    func datasets() -> [RoutingDataset] {
        cache.withLock { cached in
            if let cached { return cached }
            let scanned = scan()
            cached = scanned
            return scanned
        }
    }

    /// Перечитать диск (после скачивания или удаления региона).
    func reload() {
        cache.withLock { $0 = nil }
    }

    /// Набор, который покрывает все точки маршрута.
    func select(for waypoints: [Coordinate]) -> Selection {
        let all = datasets()
        guard !all.isEmpty else { return .noData }
        if let best = all.first(where: { d in waypoints.allSatisfy(d.covers) }) {
            return .dataset(best)
        }
        let uncovered = waypoints.indices.filter { i in !all.contains { $0.covers(waypoints[i]) } }
        return uncovered.isEmpty ? .spansDatasets : .uncovered(uncovered)
    }

    private func scan() -> [RoutingDataset] {
        var result: [RoutingDataset] = []
        if let bundledRoot {
            result += Self.datasets(in: bundledRoot, source: .bundled)
        }
        // Фолбэк: папка RoutingTiles не сохранилась как folder reference, и ресурсы легли
        // плоско в корень бандла (manifest.json и *.crdg прямо в .app) — читаем их оттуда.
        if result.isEmpty, let resourceRoot = Bundle.main.resourceURL,
           let flat = Self.dataset(in: resourceRoot, source: .bundled) {
            result.append(flat)
        }
        if result.isEmpty {
            RoutingLog.logger.error("no bundled routing tiles found: neither folder '\(Self.bundledFolderName, privacy: .public)' nor a flat manifest.json in the app bundle")
        }
        if let downloadedRoot {
            result += Self.datasets(in: downloadedRoot, source: .downloaded)
        }
        result.sort { a, b in
            let da = a.buildDate ?? .distantPast, db = b.buildDate ?? .distantPast
            if da != db { return da > db }
            return a.source == .downloaded && b.source == .bundled
        }
        for d in result {
            RoutingLog.logger.info("routing dataset: \(d.regionName, privacy: .public)@\(d.datasetID, privacy: .public) (\(d.source.rawValue, privacy: .public)), \(d.manifest.tiles.count) tiles")
        }
        return result
    }

    /// Один набор, когда `manifest.json` лежит прямо в `dir` (а не в подпапке): например, ресурсы
    /// бандла легли плоско в корень .app. Тайлы `*.crdg` там же, рядом с manifest.
    static func dataset(in dir: URL, source: RoutingDataset.Source) -> RoutingDataset? {
        let manifestURL = dir.appending(path: "manifest.json")
        guard let data = try? Data(contentsOf: manifestURL) else { return nil }
        do {
            return RoutingDataset(source: source, directory: dir, manifest: try Manifest.load(from: data))
        } catch {
            RoutingLog.logger.error("skipping flat routing dataset in \(dir.lastPathComponent, privacy: .public): \(String(describing: error), privacy: .public)")
            return nil
        }
    }

    /// Наборы в подпапках `root`: каждая подпапка с корректным manifest.json — один набор.
    static func datasets(in root: URL, source: RoutingDataset.Source) -> [RoutingDataset] {
        let fm = FileManager.default
        let dirs = (try? fm.contentsOfDirectory(at: root, includingPropertiesForKeys: [.isDirectoryKey],
                                                options: [.skipsHiddenFiles])) ?? []
        return dirs.sorted { $0.lastPathComponent < $1.lastPathComponent }.compactMap { dir in
            let manifestURL = dir.appending(path: "manifest.json")
            guard let data = try? Data(contentsOf: manifestURL) else { return nil }
            do {
                return RoutingDataset(source: source, directory: dir, manifest: try Manifest.load(from: data))
            } catch {
                RoutingLog.logger.error("skipping routing dataset \(dir.lastPathComponent, privacy: .public): \(String(describing: error), privacy: .public)")
                return nil
            }
        }
    }
}
