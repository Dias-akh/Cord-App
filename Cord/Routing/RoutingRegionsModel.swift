import Foundation
import Combine
import CordRouting

/// Состояние офлайн-регионов для UI (экран выбора регионов пока не сделан, эта модель — точка подключения).
///
/// Пример экрана: список `installed` (+ кнопка удаления для `.downloaded`), для региона из каталога —
/// кнопка `install(region:)`, прогресс из `downloads[region]`, отмена `cancel(region:)`.
@MainActor
final class RoutingRegionsModel: ObservableObject {
    static let shared = RoutingRegionsModel()

    enum DownloadState: Equatable {
        case downloading(RegionDownloadProgress)
        /// `nil` — непредвиденная ошибка (подробности в логе «Routing»).
        case failed(RegionDownloadError?)
    }

    /// Установленные наборы (встроенный и скачанные), в порядке выбора для маршрутизации.
    @Published private(set) var installed: [RoutingDataset] = []
    /// Активные и неудачные загрузки по имени региона.
    @Published private(set) var downloads: [String: DownloadState] = [:]

    /// Настроен ли адрес источника тайлов (Info.plist `CordRoutingTilesBaseURL` или UserDefaults).
    var isSourceConfigured: Bool { RoutingRegionSource.baseURL() != nil }

    private let downloader: RegionDownloader
    private var tasks: [String: Task<Void, Never>] = [:]

    init(downloader: RegionDownloader = RegionDownloader()) {
        self.downloader = downloader
        downloader.storage.removeStaleStaging()
        refresh()
    }

    func refresh() {
        installed = downloader.datasets.datasets()
    }

    func install(region: String, options: RegionInstallOptions = .init()) {
        guard tasks[region] == nil else { return }
        downloads[region] = .downloading(RegionDownloadProgress())
        let downloader = downloader
        tasks[region] = Task { [weak self] in
            let state: DownloadState?
            do {
                _ = try await downloader.install(region: region, options: options) { progress in
                    Task { @MainActor [weak self] in
                        // Поздние обновления после завершения или отмены игнорируются.
                        guard let self, case .downloading = self.downloads[region] else { return }
                        self.downloads[region] = .downloading(progress)
                    }
                }
                state = nil
            } catch is CancellationError {
                state = nil
            } catch let error as RegionDownloadError {
                state = .failed(error)
            } catch {
                state = .failed(nil)
            }
            guard let self else { return }
            self.downloads[region] = state
            self.tasks[region] = nil
            self.refresh()
        }
    }

    func cancel(region: String) {
        tasks[region]?.cancel()
    }

    func delete(_ dataset: RoutingDataset) throws {
        try downloader.delete(dataset)
        refresh()
    }
}
