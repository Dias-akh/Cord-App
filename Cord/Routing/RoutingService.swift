import Foundation
import CordRouting
import Synchronization
import UIKit
import os

/// Удачно построенный маршрут.
nonisolated struct RoutingOutcome: Sendable {
    let route: Route
    let dataset: RoutingDataset
    /// Полное время запроса в приложении: выбор набора + привязка + поиск + сборка результата, мс.
    let totalMs: Double
}

/// Почему маршрут не построен. Отмена запроса сюда не входит: она приходит как `CancellationError`.
nonisolated enum RoutingFailure: Error, Sendable, Equatable {
    /// В приложении нет ни одного набора данных.
    case noOfflineData
    /// Точки с этими индексами вне покрытия установленных наборов; `available` — какие наборы есть.
    case outsideCoverage(waypointIndices: [Int], available: [RoutingDataset])
    /// Точки лежат в разных наборах данных, которые нельзя соединить одним маршрутом.
    case spansDatasets
    /// Ошибка движка: `no_route`, `point_too_far`, `missing_tiles`, повреждённые данные и т. п.
    case engine(RoutingError)
}

/// Построение пешеходных маршрутов офлайн (CordRouting, профиль cord-mountain).
///
/// Поиск всегда выполняется вне main thread (`@concurrent`). Отмена вызывающей Task прерывает поиск
/// (движок проверяет её каждые 1024 раскрытых узла); «отменить предыдущий запрос при новом» делает
/// владелец Task (планировщик маршрута на карте).
nonisolated final class RoutingService: Sendable {
    static let shared = RoutingService()

    /// Лимит кэша тайлов для телефона (по умолчанию в движке 256 МБ). Тайлы открываются через mmap,
    /// так что это в основном адресное пространство и page cache; весь встроенный регион — 42 МБ.
    static let tileCacheLimitBytes = 96 << 20
    /// Профиль приложения (hiking-mountain — копия BRouter только для сравнения).
    static let profile = RoutingProfile.cordMountain
    /// Радиус привязки точки к тропе, м. Берём радиус, в котором движок вообще ищет ближайшую тропу (5 км):
    /// точку, поставленную в стороне от тропы, маршрут подхватывает на ближайшей тропе, а не отклоняет.
    static let snapRadius: Double = Router.nearestTrailSearchRadius

    let datasets: RoutingDatasetStore

    private struct RouterSlot: Sendable {
        let datasetID: RoutingDataset.ID
        let router: Router
    }
    /// Один роутер на активный набор: кэш тайлов не дублируется между наборами.
    private let slot = Mutex<RouterSlot?>(nil)

    init(datasets: RoutingDatasetStore = .shared) {
        self.datasets = datasets
        _ = NotificationCenter.default.addObserver(
            forName: UIApplication.didReceiveMemoryWarningNotification, object: nil, queue: nil
        ) { [weak self] _ in
            self?.dropTileCache(reason: "memory warning")
        }
    }

    /// Строит маршрут через `waypoints` (старт, промежуточные, финиш).
    /// - Throws: `RoutingFailure` или `CancellationError`.
    @concurrent
    func route(waypoints: [Coordinate],
               profile: RoutingProfile = RoutingService.profile,
               snapRadius: Double = RoutingService.snapRadius) async throws -> RoutingOutcome {
        let clock = ContinuousClock()
        let started = clock.now
        func elapsedMs() -> Double {
            let d = clock.now - started
            return Double(d.components.seconds) * 1000 + Double(d.components.attoseconds) / 1e15
        }

        let dataset: RoutingDataset
        switch datasets.select(for: waypoints) {
        case .dataset(let d):
            dataset = d
        case .noData:
            RoutingLog.logger.error("route failed: no offline routing data installed")
            throw RoutingFailure.noOfflineData
        case .uncovered(let indices):
            RoutingLog.logger.info("route failed: waypoints \(indices.description, privacy: .public) outside offline data")
            throw RoutingFailure.outsideCoverage(waypointIndices: indices, available: datasets.datasets())
        case .spansDatasets:
            RoutingLog.logger.info("route failed: waypoints span several datasets")
            throw RoutingFailure.spansDatasets
        }

        let router = router(for: dataset)
        let loadsBefore = router.store.stats.loads
        do {
            let route = try await router.route(RouteRequest(waypoints: waypoints, profile: profile, snapRadius: snapRadius))
            let totalMs = elapsedMs()
            logSuccess(route, dataset: dataset, store: router.store, tileLoads: router.store.stats.loads - loadsBefore,
                       totalMs: totalMs)
            return RoutingOutcome(route: route, dataset: dataset, totalMs: totalMs)
        } catch RoutingError.cancelled {
            RoutingLog.logger.debug("route cancelled after \(elapsedMs(), format: .fixed(precision: 1)) ms")
            throw CancellationError()
        } catch let error as RoutingError {
            RoutingLog.logger.info("route failed: \(error.code, privacy: .public) (\(error.description, privacy: .public)), total \(elapsedMs(), format: .fixed(precision: 1)) ms")
            throw RoutingFailure.engine(error)
        }
    }

    /// Сбросить роутеры и перечитать наборы (после скачивания или удаления региона).
    func reloadData() {
        datasets.reload()
        slot.withLock { $0 = nil }
    }

    /// Освободить открытые тайлы (они переоткроются лениво при следующем поиске).
    func dropTileCache(reason: String) {
        let router = slot.withLock { $0?.router }
        guard let router else { return }
        let before = router.store.stats
        router.store.invalidate()
        RoutingLog.logger.info("tile cache dropped (\(reason, privacy: .public)): \(before.cachedTiles) tiles, \(Double(before.cachedBytes) / 1_048_576, format: .fixed(precision: 1)) MB")
    }

    private func router(for dataset: RoutingDataset) -> Router {
        slot.withLock { current in
            if let current, current.datasetID == dataset.id { return current.router }
            let router = Router(provider: DirectoryTileProvider(directory: dataset.directory),
                                cacheLimitBytes: Self.tileCacheLimitBytes)
            current = RouterSlot(datasetID: dataset.id, router: router)
            return router
        }
    }

    private func logSuccess(_ route: Route, dataset: RoutingDataset, store: TileStore, tileLoads: Int, totalMs: Double) {
        let cache = store.stats
        let tiles = route.search.tilesUsed.map(\.name).joined(separator: ",")
        RoutingLog.logger.info("""
            route ok: \(route.waypoints.count) pts, \(route.stats.lengthM / 1000, format: .fixed(precision: 2)) km, \
            total \(totalMs, format: .fixed(precision: 1)) ms (engine \(route.search.elapsedMs, format: .fixed(precision: 1)) ms), \
            settled \(route.search.settledNodes), tiles \(tiles, privacy: .public), opened \(tileLoads), \
            cache \(cache.cachedTiles) tiles/\(Double(cache.cachedBytes) / 1_048_576, format: .fixed(precision: 1)) MB, \
            dataset \(dataset.regionName, privacy: .public)@\(String(dataset.datasetID.prefix(8)), privacy: .public)
            """)
    }
}
