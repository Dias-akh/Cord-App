import Foundation

/// Где на устройстве лежат скачанные данные маршрутизации.
///
/// ```
/// Application Support/CordRouting/          ← исключена из iCloud-бэкапа (данные можно скачать заново)
///   datasets/<регион>-<dataset_id>/         ← установленный набор: manifest.json + <тайл>.crdg
///   staging/<uuid>/                         ← набор в процессе скачивания; в datasets/ попадает
///                                             одним атомарным переименованием, только целиком
/// ```
nonisolated struct RoutingStorage: Sendable {
    let root: URL

    static let appDefault = RoutingStorage(
        root: URL.applicationSupportDirectory.appending(path: "CordRouting", directoryHint: .isDirectory))

    var datasetsDirectory: URL { root.appending(path: "datasets", directoryHint: .isDirectory) }
    var stagingDirectory: URL { root.appending(path: "staging", directoryHint: .isDirectory) }

    /// Создаёт папки и исключает корень из бэкапа (флаг действует на всё содержимое).
    func prepare() throws {
        let fm = FileManager.default
        try fm.createDirectory(at: datasetsDirectory, withIntermediateDirectories: true)
        try fm.createDirectory(at: stagingDirectory, withIntermediateDirectories: true)
        try Self.excludeFromBackup(root)
    }

    /// Удаляет недокачанные наборы, оставшиеся после прерванной загрузки (вызывать до начала новых загрузок).
    func removeStaleStaging() {
        try? FileManager.default.removeItem(at: stagingDirectory)
    }

    static func excludeFromBackup(_ url: URL) throws {
        var values = URLResourceValues()
        values.isExcludedFromBackup = true
        var url = url
        try url.setResourceValues(values)
    }

    static func isExcludedFromBackup(_ url: URL) -> Bool {
        var url = url
        url.removeAllCachedResourceValues()
        return (try? url.resourceValues(forKeys: [.isExcludedFromBackupKey]).isExcludedFromBackup) ?? false
    }
}
