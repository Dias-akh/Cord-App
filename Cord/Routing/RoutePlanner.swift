import SwiftUI
import MapKit
import Combine
import CordRouting

/// Состояние вкладки «Маршруты»: поля «Старт», промежуточные точки, «Финиш» и построенный маршрут.
///
/// Каждое изменение полей сразу перестраивает маршрут: предыдущий запрос отменяется, а результат
/// устаревшего запроса (если он всё же успел прийти) отбрасывается по номеру поколения.
@MainActor
final class RoutePlanner: ObservableObject {
    /// Первое поле — старт, последнее — финиш, между ними — промежуточные точки.
    @Published private(set) var stops: [RouteStop] = [RouteStop(), RouteStop()]

    /// Последний построенный маршрут. Во время перестроения остаётся на карте (приглушённым).
    @Published private(set) var outcome: RoutingOutcome?
    /// Растёт с каждым новым маршрутом — чтобы карта показала его целиком.
    @Published private(set) var routeVersion = 0
    /// Участки линии для текущего режима раскраски.
    @Published private(set) var runs: [RouteRun] = []
    @Published private(set) var isRouting = false
    /// Ошибка последнего запроса (`RoutingFailure` или другая).
    @Published private(set) var error: (any Error)?

    @Published var colorMode: RouteColorMode {
        didSet {
            UserDefaults.standard.set(colorMode.rawValue, forKey: Self.colorModeKey)
            rebuildRuns()
        }
    }

    /// Поле, для которого выбирают место касанием карты.
    @Published private(set) var pickingStopID: UUID?
    /// Поле, для которого сейчас определяется местоположение.
    @Published private(set) var locatingStopID: UUID?
    /// Поле, для которого определить местоположение не удалось.
    @Published private(set) var locationFailedStopID: UUID?

    static let maxViaCount = 5
    private static let colorModeKey = "routing.colorMode"

    private let service: RoutingService
    private let location = RoutingLocationProvider()
    private var task: Task<Void, Never>?
    private var generation = 0
    /// Индексы полей, которые ушли в последний запрос (пустые промежуточные пропускаются).
    private var requestStopIndices: [Int] = []
    private var didAutoLocate = false

    init(service: RoutingService = .shared) {
        self.service = service
        colorMode = UserDefaults.standard.string(forKey: Self.colorModeKey).flatMap(RouteColorMode.init(rawValue:)) ?? .difficulty
    }

    var startID: UUID { stops[0].id }
    var finishID: UUID { stops[stops.count - 1].id }
    var canAddVia: Bool { stops.count - 2 < Self.maxViaCount }

    func role(of id: UUID) -> WaypointRole {
        WaypointRole(index: stops.firstIndex { $0.id == id } ?? 0, count: stops.count)
    }

    func name(of id: UUID) -> String {
        guard let index = stops.firstIndex(where: { $0.id == id }) else { return "" }
        return RoutePlannerText.name(ofStopAt: index, in: stops)
    }

    /// Название точки последнего запроса по её индексу — для сообщений об ошибках.
    func requestPointName(_ index: Int) -> String {
        guard requestStopIndices.indices.contains(index) else { return RoutePlannerText.roleTitle(.via(index)) }
        return RoutePlannerText.name(ofStopAt: requestStopIndices[index], in: stops)
    }

    var errorMessage: String? {
        error.map { RoutePlannerText.message(for: $0, name: requestPointName) }
    }

    // MARK: - Появление экрана

    /// При первом открытии вкладки старт — текущее местоположение.
    func prepare() {
        guard !didAutoLocate else { return }
        didAutoLocate = true
        if stops[0].point == nil { useMyLocation(for: startID) }
    }

    // MARK: - Правка полей

    func set(_ id: UUID, to point: PlannerWaypoint?) {
        guard let index = stops.firstIndex(where: { $0.id == id }) else { return }
        if locatingStopID == id { locatingStopID = nil }
        if locationFailedStopID == id { locationFailedStopID = nil }
        if pickingStopID == id { pickingStopID = nil }
        guard stops[index].point != point else { return }
        stops[index].point = point
        recompute()
    }

    /// Пустая промежуточная точка перед финишем. Возвращает её id.
    @discardableResult
    func addVia() -> UUID? {
        guard canAddVia else { return nil }
        let stop = RouteStop()
        stops.insert(stop, at: stops.count - 1)
        return stop.id
    }

    /// Убирает промежуточную точку; у старта и финиша только очищает место.
    func remove(_ id: UUID) {
        guard let index = stops.firstIndex(where: { $0.id == id }) else { return }
        if pickingStopID == id { pickingStopID = nil }
        if locatingStopID == id { locatingStopID = nil }
        if index == 0 || index == stops.count - 1 {
            set(id, to: nil)
            return
        }
        let hadPoint = stops[index].point != nil
        stops.remove(at: index)
        if hadPoint { recompute() }
    }

    /// Меняет направление: старт становится финишем, порядок промежуточных — обратным.
    func swapDirection() {
        stops.reverse()
        recompute()
    }

    /// Сброс: старт — снова текущее местоположение, финиш пуст, промежуточных нет.
    func reset() {
        pickingStopID = nil
        stops = [RouteStop(), RouteStop()]
        recompute()
        useMyLocation(for: startID)
    }

    func useMyLocation(for id: UUID) {
        guard stops.contains(where: { $0.id == id }) else { return }
        if pickingStopID == id { pickingStopID = nil }
        locationFailedStopID = nil
        locatingStopID = id
        Task {
            let found = await location.currentLocation()
            guard locatingStopID == id else { return } // поле уже заполнили иначе
            locatingStopID = nil
            if let found {
                set(id, to: PlannerWaypoint(coordinate: found.coordinate, isMyLocation: true))
            } else {
                locationFailedStopID = id
            }
        }
    }

    // MARK: - Выбор места на карте

    func beginPicking(_ id: UUID) {
        guard stops.contains(where: { $0.id == id }) else { return }
        if locatingStopID == id { locatingStopID = nil }
        pickingStopID = id
    }

    func cancelPicking() {
        cancelPendingTap()
        pickingStopID = nil
    }

    /// Сколько ждать второго касания: двойное касание приближает карту и место не выбирает.
    private static let doubleTapWindow: Duration = .milliseconds(280)

    private struct PendingTap {
        let point: CGPoint
        let cameraDistance: Double?
        let task: Task<Void, Never>
    }

    private var pendingTap: PendingTap?
    private var cameraDistance: Double?

    /// Касание карты в режиме выбора: по пику, месту или станции — точно на него, иначе — точка касания.
    /// Срабатывает с задержкой `doubleTapWindow`: второе касание рядом (двойной тап) или начавшийся
    /// зум одним пальцем отменяют его.
    func handleMapTap(at point: CGPoint, proxy: MapProxy, places: [RoutePlace]) {
        guard let stopID = pickingStopID else { return }

        if let pending = pendingTap {
            cancelPendingTap()
            if hypot(pending.point.x - point.x, pending.point.y - point.y) < 40 { return } // двойной тап
        }

        // Место определяем сразу: к моменту срабатывания карта уже могла сдвинуться.
        let target: PlannerWaypoint
        if let place = place(at: point, proxy: proxy, places: places) {
            target = PlannerWaypoint(place: place)
        } else if let coordinate = proxy.convert(point, from: .local) {
            target = PlannerWaypoint(coordinate: coordinate)
        } else {
            return
        }

        let task = Task { [weak self] in
            try? await Task.sleep(for: Self.doubleTapWindow)
            guard !Task.isCancelled, let self else { return }
            self.pendingTap = nil
            self.set(stopID, to: target)
            UISelectionFeedbackGenerator().selectionChanged()
        }
        pendingTap = PendingTap(point: point, cameraDistance: cameraDistance, task: task)
    }

    /// Камера карты изменилась. Заметная смена масштаба сразу после касания — это зум одним пальцем
    /// (касание и протяжка), а не выбор места.
    func mapCameraDidChange(distance: Double) {
        cameraDistance = distance
        guard let pending = pendingTap, let before = pending.cameraDistance, before > 0 else { return }
        if abs(distance - before) / before > 0.02 { cancelPendingTap() }
    }

    private func cancelPendingTap() {
        pendingTap?.task.cancel()
        pendingTap = nil
    }

    /// Место под пальцем: касание внутри его значка (`RoutePlace.hitArea`), ближайшее к центру.
    private func place(at point: CGPoint, proxy: MapProxy, places: [RoutePlace]) -> RoutePlace? {
        places
            .compactMap { place -> (RoutePlace, CGFloat)? in
                guard let anchor = proxy.convert(place.coordinate, to: .local) else { return nil }
                let offset = CGPoint(x: point.x - anchor.x, y: point.y - anchor.y)
                guard place.hitArea.contains(offset) else { return nil }
                return (place, hypot(offset.x, offset.y))
            }
            .min { $0.1 < $1.1 }?.0
    }

    // MARK: - Поход по маршруту

    /// Поход, начатый кнопкой «Старт»: маршрут зафиксирован, форма скрыта.
    struct Hike: Equatable {
        let startedAt: Date
        let lengthM: Double
        let gainM: Double
        let durationS: Double
        /// Пик на финише — для кнопки «Покорить пик».
        let finishPeak: RoutePlace?
        let finishCoordinate: CLLocationCoordinate2D

        static func == (a: Self, b: Self) -> Bool { a.startedAt == b.startedAt }
    }

    @Published private(set) var hike: Hike?

    /// Можно начинать: маршрут построен по текущим полям и не перестраивается.
    var canStartHike: Bool { outcome != nil && !isRouting && error == nil && hike == nil }

    /// Пик на финише, если он выбран из списка или касанием значка.
    var finishPeak: RoutePlace? {
        guard let place = stops.last?.point?.place, place.isPeak else { return nil }
        return place
    }

    /// Чек-лист безопасности: по категории пика на финише; без пика — технический, если на маршруте
    /// есть участки T4+, иначе общий.
    var safetyChecklistCategory: String {
        if let peak = finishPeak, case let .peak(imageName, _) = peak.kind { return imageName }
        if let route = outcome?.route, route.segments.contains(where: { (4...6).contains($0.sacScale) }) { return "elite_peak" }
        return ""
    }

    /// «Медеу → Гора Фурманова 3053м».
    var routeTitle: String {
        "\(name(of: startID)) → \(name(of: finishID))"
    }

    func startHike() {
        guard canStartHike, let route = outcome?.route, let finish = stops.last?.point else { return }
        pickingStopID = nil
        hike = Hike(startedAt: Date(), lengthM: route.stats.lengthM, gainM: route.stats.gainM,
                    durationS: route.stats.durationS, finishPeak: finishPeak, finishCoordinate: finish.coordinate)
    }

    func stopHike() {
        hike = nil
    }

    // MARK: - Построение

    private func recompute() {
        task?.cancel()
        generation += 1
        let current = generation
        error = nil

        // Нужны старт и финиш; пустые промежуточные пропускаем.
        let indices = stops.indices.filter { stops[$0].point != nil }
        guard stops.first?.point != nil, stops.last?.point != nil, indices.count >= 2 else {
            task = nil
            requestStopIndices = []
            outcome = nil
            runs = []
            isRouting = false
            return
        }

        requestStopIndices = indices
        isRouting = true
        let coordinates = indices.compactMap { stops[$0].point?.routingCoordinate }
        let service = service
        task = Task { [weak self] in
            do {
                let result = try await service.route(waypoints: coordinates)
                guard let self, self.generation == current else { return }
                self.outcome = result
                self.isRouting = false
                self.routeVersion += 1
                self.rebuildRuns()
            } catch is CancellationError {
                // Запрос заменён более новым — его результат не нужен.
            } catch {
                guard let self, self.generation == current else { return }
                self.outcome = nil
                self.runs = []
                self.error = error
                self.isRouting = false
            }
        }
    }

    private func rebuildRuns() {
        runs = outcome.map { RouteRuns.build($0.route, mode: colorMode) } ?? []
    }
}
