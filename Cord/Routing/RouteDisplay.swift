import SwiftUI
import CoreLocation
import CordRouting

// MARK: - Раскраска линии

/// Чем раскрашивать линию маршрута.
enum RouteColorMode: String, CaseIterable, Identifiable {
    /// По sac_scale (T1…T6).
    case difficulty
    /// По среднему уклону участка (`gradeClass` движка).
    case slope

    var id: String { rawValue }
    var titleKey: String { "routing.colorMode.\(rawValue)" }

    func colorClass(of segment: RouteSegment) -> RouteColorClass {
        switch self {
        case .difficulty:
            switch segment.sacScale {
            case 1: .sacT1
            case 2: .sacT2
            case 3: .sacT3
            case 4...6: .sacT4Plus
            default: .sacNone          // 0 — тега нет, 255 — нераспознанное значение
            }
        case .slope:
            switch segment.gradeClass {
            case ...0: .slope0
            case 1: .slope1
            case 2: .slope2
            case 3: .slope3
            default: .slope4
            }
        }
    }
}

/// Класс цвета участка с подписью для легенды.
enum RouteColorClass: Int, CaseIterable, Identifiable, Comparable {
    case sacT1, sacT2, sacT3, sacT4Plus, sacNone
    case slope0, slope1, slope2, slope3, slope4

    var id: Int { rawValue }
    static func < (a: Self, b: Self) -> Bool { a.rawValue < b.rawValue }

    var color: Color {
        switch self {
        case .sacT1, .slope0: CordPalette.mint
        case .sacT2, .slope1: CordPalette.yellow
        case .sacT3, .slope2: CordPalette.orange
        case .sacT4Plus, .slope3: CordPalette.red
        case .slope4: CordPalette.purple
        case .sacNone: CordPalette.milk
        }
    }

    var legendKey: String {
        switch self {
        case .sacT1: "routing.legend.sac.t1"
        case .sacT2: "routing.legend.sac.t2"
        case .sacT3: "routing.legend.sac.t3"
        case .sacT4Plus: "routing.legend.sac.t4"
        case .sacNone: "routing.legend.sac.none"
        case .slope0: "routing.legend.slope.0"
        case .slope1: "routing.legend.slope.1"
        case .slope2: "routing.legend.slope.2"
        case .slope3: "routing.legend.slope.3"
        case .slope4: "routing.legend.slope.4"
        }
    }
}

/// Непрерывный участок линии одного цвета (соседние сегменты движка с одинаковым классом склеены).
struct RouteRun: Identifiable {
    let id: Int
    let colorClass: RouteColorClass
    let coordinates: [CLLocationCoordinate2D]
}

enum RouteRuns {
    static func build(_ route: Route, mode: RouteColorMode) -> [RouteRun] {
        let points = route.coordinates
        guard points.count >= 2 else { return [] }
        func line(_ from: Int, _ to: Int) -> [CLLocationCoordinate2D] {
            let a = max(0, min(from, points.count - 1)), b = max(a, min(to, points.count - 1))
            return points[a...b].map { CLLocationCoordinate2D(latitude: $0.lat, longitude: $0.lon) }
        }
        guard !route.segments.isEmpty else {
            let fallback: RouteColorClass = mode == .difficulty ? .sacNone : .slope0
            return [RouteRun(id: 0, colorClass: fallback, coordinates: line(0, points.count - 1))]
        }
        var runs: [RouteRun] = []
        var current = mode.colorClass(of: route.segments[0])
        var start = route.segments[0].startIndex
        var end = route.segments[0].endIndex
        for segment in route.segments.dropFirst() {
            let cls = mode.colorClass(of: segment)
            if cls != current {
                runs.append(RouteRun(id: runs.count, colorClass: current, coordinates: line(start, end)))
                current = cls
                start = segment.startIndex   // сегменты делят граничную точку — линия остаётся непрерывной
            }
            end = segment.endIndex
        }
        runs.append(RouteRun(id: runs.count, colorClass: current, coordinates: line(start, end)))
        return runs
    }
}

// MARK: - Точки маршрута

/// Именованное место с главной карты, которое можно выбрать стартом, финишем или точкой:
/// пик (в том числе водопады и ледники из `PeaksData`), место из `LandmarksData`, станция канатки.
struct RoutePlace: Identifiable, Equatable {
    enum Kind: Equatable {
        case peak(imageName: String, tier: PeakTier)
        case landmark(LandmarkKind)
        case cableCarStation
    }

    let name: String
    let coordinate: CLLocationCoordinate2D
    let kind: Kind

    var id: String {
        switch kind {
        case .peak: "peak:\(name)"
        case .landmark: "landmark:\(name)"
        case .cableCarStation: "cablecar:\(name)"
        }
    }

    static func == (a: Self, b: Self) -> Bool { a.id == b.id }

    var isPeak: Bool { if case .peak = kind { true } else { false } }

    var localizedName: String {
        switch kind {
        case .peak, .cableCarStation:
            return L10n.place(name)
        case .landmark:
            let key = "landmark.\(name)"
            let translated = L10n.t(key)
            return translated == key || translated.isEmpty ? L10n.place(name) : translated
        }
    }

    /// Область касания вокруг точки привязки аннотации, pt — по тому, как место нарисовано на карте.
    var hitArea: CGRect {
        switch kind {
        case .peak: CGRect(x: -20, y: -20, width: 40, height: 40)
        case .landmark: CGRect(x: -50, y: -15, width: 100, height: 30)
        case .cableCarStation: CGRect(x: -18, y: -26, width: 36, height: 44)
        }
    }

    static let peaks: [RoutePlace] = PeaksData.all.map {
        RoutePlace(name: $0.name, coordinate: $0.coordinate, kind: .peak(imageName: $0.imageName, tier: $0.tier))
    }
    static let landmarks: [RoutePlace] = LandmarksData.all.map {
        RoutePlace(name: $0.name, coordinate: $0.coordinate, kind: .landmark($0.kind))
    }
    static let cableCarStations: [RoutePlace] = CableCarsData.all.flatMap(\.stations).map {
        RoutePlace(name: $0.name, coordinate: $0.coordinate, kind: .cableCarStation)
    }
    /// Места (Медеу, канатка и т. п.), затем пики.
    static let all: [RoutePlace] = landmarks + cableCarStations + peaks

    static func named(_ name: String) -> RoutePlace? { all.first { $0.name == name } }
}

/// Выбранное место: точка на карте, именованное место или текущее местоположение.
struct PlannerWaypoint: Equatable {
    var coordinate: CLLocationCoordinate2D
    var place: RoutePlace?
    var isMyLocation = false

    init(coordinate: CLLocationCoordinate2D, place: RoutePlace? = nil, isMyLocation: Bool = false) {
        self.coordinate = coordinate
        self.place = place
        self.isMyLocation = isMyLocation
    }

    init(place: RoutePlace) {
        self.init(coordinate: place.coordinate, place: place)
    }

    static func == (a: Self, b: Self) -> Bool {
        a.place == b.place && a.isMyLocation == b.isMyLocation
            && a.coordinate.latitude == b.coordinate.latitude && a.coordinate.longitude == b.coordinate.longitude
    }

    var routingCoordinate: Coordinate { Coordinate(lon: coordinate.longitude, lat: coordinate.latitude) }
}

/// Поле формы: старт, промежуточная точка или финиш. `point == nil` — место ещё не выбрано.
struct RouteStop: Identifiable, Equatable {
    let id: UUID
    var point: PlannerWaypoint?

    init(id: UUID = UUID(), point: PlannerWaypoint? = nil) {
        self.id = id
        self.point = point
    }
}

enum WaypointRole: Equatable {
    case start
    case via(Int)
    case finish

    init(index: Int, count: Int) {
        if index == 0 { self = .start }
        else if index == count - 1 { self = .finish }
        else { self = .via(index) }
    }
}

// MARK: - Тексты

extension RoutingDataset {
    /// Название региона для интерфейса: перевод из `RoutingStrings` (`routing.region.<name>`), иначе
    /// `title` из manifest; для английского, если `title` не латиницей, — `name` с заглавными буквами.
    var displayTitle: String {
        let key = "routing.region.\(regionName)"
        if RoutingStrings.table[key] != nil { return L10n.t(key) }
        guard AppLanguage.current == .english else { return title }
        let place = L10n.place(title)
        if place.range(of: "\\p{Cyrillic}", options: .regularExpression) == nil { return place }
        return regionName.split(separator: "_").map { $0.capitalized }.joined(separator: " ")
    }
}

enum RoutePlannerText {
    static func roleTitle(_ role: WaypointRole) -> String {
        switch role {
        case .start: L10n.t("routing.waypoint.start")
        case .finish: L10n.t("routing.waypoint.finish")
        case .via(let n): L10n.formatted("routing.waypoint.via", n)
        }
    }

    /// Название выбранного места: пик, место, станция или «Моё местоположение»; для точки на карте — `nil`.
    static func placeTitle(_ point: PlannerWaypoint) -> String? {
        if let place = point.place { return place.localizedName }
        if point.isMyLocation { return L10n.t("routing.myLocation") }
        return nil
    }

    /// Название поля для сообщений: место, если оно названо, иначе роль («Старт», «Точка 1», «Финиш»).
    static func name(ofStopAt index: Int, in stops: [RouteStop]) -> String {
        guard stops.indices.contains(index) else { return "" }
        if let point = stops[index].point, let title = placeTitle(point) { return title }
        return roleTitle(WaypointRole(index: index, count: stops.count))
    }

    /// Понятное сообщение об ошибке построения. `name` — название точки запроса по её индексу.
    static func message(for error: (any Error)?, name: (Int) -> String) -> String {
        guard let failure = error as? RoutingFailure else { return L10n.t("routing.error.generic") }
        switch failure {
        case .noOfflineData:
            return L10n.t("routing.error.noOfflineData")
        case let .outsideCoverage(indices, datasets):
            let names = indices.map(name).joined(separator: ", ")
            let regions = Array(Set(datasets.map(\.displayTitle))).sorted()
            let available = regions.isEmpty ? "—" : regions.joined(separator: ", ")
            return L10n.formatted("routing.error.outsideCoverage", names, available)
        case .spansDatasets:
            return L10n.t("routing.error.spansDatasets")
        case .engine(let e):
            switch e {
            case .noRoute(let leg):
                return L10n.formatted("routing.error.noRoute", name(leg), name(leg + 1))
            case let .pointTooFarFromTrail(index, _, nearest):
                if let nearest {
                    return L10n.formatted("routing.error.pointTooFar", name(index), Int(nearest.rounded()))
                }
                return L10n.formatted("routing.error.noTrailNearby", name(index),
                                      Int(Router.nearestTrailSearchRadius / 1000))
            case .missingTiles:
                return L10n.t("routing.error.missingTiles")
            case .unsupportedFormat, .corruptTile, .tileIO, .datasetMismatch, .badManifest:
                return L10n.t("routing.error.dataCorrupted")
            case .invalidProfile, .invalidRequest, .cancelled:
                return L10n.t("routing.error.generic")
            }
        }
    }
}
