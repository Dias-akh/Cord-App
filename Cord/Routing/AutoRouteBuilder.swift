import Foundation
import CoreLocation
import CordRouting

/// Строит отображаемый `Trail` для пиков без готового GPX-маршрута.
///
/// Логика:
/// - старт — ближайшая известная точка входа (`RoutePlace` из landmarks/станций канатки);
/// - длинный выход к высокому пику обязательно проводим через базовый лагерь по пути;
/// - движок CordRouting считает тропы; участки, которые он соединить не может (ледниковые пики
///   вроде Талгара), достраиваем прямой линией — маршрут строится всегда;
/// - если маршрут идёт вдоль линии канатки, этот участок считаем поездкой, а не пешком.
enum AutoRouteBuilder {

    // MARK: Параметры

    /// Средняя скорость канатки, м/с (~18 км/ч).
    static let cableSpeed: Double = 5.0
    /// Ближе этого к линии канатки участок считаем «вдоль канатки», м.
    static let cableProximityM: Double = 80.0
    /// Если движок прилип дальше этого от цели — достраиваем прямой отрезок, м.
    static let bridgeThresholdM: Double = 150.0
    /// Темп по бездорожью/леднику (последний отрезок до вершины), м/с (~1 км/ч).
    static let offTrailSpeed: Double = 1000.0 / 3600.0
    /// Темп прямого отрезка, который движок вообще не смог проложить, м/с (~2.5 км/ч).
    static let straightLegSpeed: Double = 2500.0 / 3600.0
    /// Радиус привязки для автомаршрута — снимает ограничение «точка далеко от тропы».
    static let snapRadiusM: Double = 20_000
    /// Если один маршрут дольше лучшего больше чем в этот раз — длинный не показываем.
    static let dropLongerRatio: Double = 1.3
    /// Пики ниже этой высоты рисуем линией до самой вершины; выше — линия заканчивается базлагерем.
    static let drawToSummitBelowM = 4599

    /// Рисовать ли линию до самой вершины для этого пика (по высоте из названия).
    static func drawsToSummit(_ peak: Peak) -> Bool {
        (PeakElevationParser.parse(from: peak.name) ?? 0) < drawToSummitBelowM
    }

    // MARK: Отбор маршрутов

    /// Оставляет маршруты, близкие по времени к самому быстрому; быстрый — первым.
    static func pruneByTime(_ trails: [Trail]) -> [Trail] {
        let sorted = trails.sorted {
            ($0.estimatedHours ?? .greatestFiniteMagnitude) < ($1.estimatedHours ?? .greatestFiniteMagnitude)
        }
        guard let best = sorted.first?.estimatedHours, best > 0 else { return sorted }
        return sorted.filter { ($0.estimatedHours ?? best) <= best * dropLongerRatio }
    }

    // MARK: Точки входа и базовый лагерь

    /// Ближайшие к пику точки входа (landmarks + станции канатки), ближняя первой.
    static func nearestEntries(to peak: Peak, count: Int = 2) -> [RoutePlace] {
        let candidates = RoutePlace.landmarks + RoutePlace.cableCarStations
        let peakLoc = location(peak.coordinate)
        return candidates
            .sorted { location($0.coordinate).distance(from: peakLoc) < location($1.coordinate).distance(from: peakLoc) }
            .prefix(count)
            .map { $0 }
    }

    // MARK: Черновик маршрута

    /// Промежуточное представление пути: точки, длина, ходовое время движка, участок вдоль канатки.
    struct RouteDraft: Sendable {
        var points: [Coordinate] = []
        var lengthM: Double = 0
        var movingSeconds: Double = 0
        var cableCoveredM: Double = 0
        /// Конец троп перед выходом к вершине — автоматически определённый базовый лагерь.
        var stagingPoint: Coordinate? = nil

        mutating func append(_ other: RouteDraft) {
            points.append(contentsOf: other.points)
            lengthM += other.lengthM
            movingSeconds += other.movingSeconds
            cableCoveredM += other.cableCoveredM
            if let s = other.stagingPoint { stagingPoint = s }
        }
    }

    /// Доли расстояния старт→пик, на которых ищем самую дальнюю достижимую по тропам точку
    /// (ближе к пику — раньше), чтобы прямой «хвост» до вершины был минимальным.
    private static let reachFractions: [Double] = [0.85, 0.7, 0.55, 0.4, 0.25]

    /// Строит путь по точкам, гарантированно возвращая результат. Последний отрезок (до вершины)
    /// ведём по тропам как можно дальше. `drawToSummit` — рисовать ли оставшийся внетропный участок
    /// до вершины (для не очень высоких пиков) или закончить линию на базовом лагере (для высоких).
    static func routeDraft(waypoints: [Coordinate], drawToSummit: Bool) async -> RouteDraft {
        guard waypoints.count >= 2 else { return RouteDraft() }
        var combined = RouteDraft()
        for i in 0..<(waypoints.count - 1) {
            combined.append(await routeLeg(from: waypoints[i], to: waypoints[i + 1],
                                           isSummit: (i + 1) == waypoints.count - 1,
                                           drawToSummit: drawToSummit))
        }
        return combined
    }

    /// Один участок пути. Обычный — по тропам (или прямой, если не вышло). Финишный к вершине —
    /// по тропам максимально близко к пику, остаток — по правилу `drawToSummit`.
    private static func routeLeg(from a: Coordinate, to b: Coordinate, isSummit: Bool, drawToSummit: Bool) async -> RouteDraft {
        if let outcome = try? await RoutingService.shared.route(waypoints: [a, b], snapRadius: snapRadiusM) {
            return engineDraft(outcome, bridgeTo: b, isSummitLeg: isSummit, drawToSummit: drawToSummit)
        }
        return isSummit ? await reachTowardSummit(from: a, to: b, drawToSummit: drawToSummit)
                        : straightDraft(from: a, to: b, isSummitLeg: false)
    }

    /// Движок не смог дойти до вершины напрямую: идём по тропам к самой дальней достижимой точке.
    /// Остаток до вершины рисуем (`drawToSummit`) или оставляем базовым лагерем на конце троп.
    private static func reachTowardSummit(from a: Coordinate, to summit: Coordinate, drawToSummit: Bool) async -> RouteDraft {
        for f in reachFractions {
            let mid = interpolate(a, summit, f)
            guard let outcome = try? await RoutingService.shared.route(waypoints: [a, mid], snapRadius: snapRadiusM) else { continue }
            var draft = engineDraft(outcome, bridgeTo: nil, isSummitLeg: true, drawToSummit: drawToSummit)
            if let last = draft.points.last {
                draft.lengthM += distance(last, summit)          // внетропный участок — в метрике всегда
                draft.movingSeconds += distance(last, summit) / offTrailSpeed
                if drawToSummit { draft.points.append(summit) } // рисуем линию до вершины
                else { draft.stagingPoint = last }               // либо помечаем базовый лагерь
            }
            return draft
        }
        // Совсем ничего не достижимо — показываем прямую до вершины.
        var draft = straightDraft(from: a, to: summit, isSummitLeg: true)
        if !drawToSummit { draft.stagingPoint = a }
        return draft
    }

    /// Черновик из результата движка. Для финишного отрезка: `drawToSummit` — достраиваем линию до
    /// вершины; иначе конец троп становится базовым лагерем (линию до вершины не рисуем). Длину и
    /// время внетропного участка учитываем в любом случае.
    private static func engineDraft(_ outcome: RoutingOutcome, bridgeTo target: Coordinate?, isSummitLeg: Bool, drawToSummit: Bool) -> RouteDraft {
        var points = outcome.route.coordinates.map { Coordinate(lon: $0.lon, lat: $0.lat) }
        var lengthM = outcome.route.stats.lengthM
        var movingS = outcome.route.stats.durationS
        let cableM = cableCoveredMeters(points: points)
        var staging: Coordinate? = nil

        if let target, let last = points.last {
            let gap = distance(last, target)
            if gap > bridgeThresholdM {
                if isSummitLeg {
                    lengthM += gap
                    movingS += gap / offTrailSpeed
                    if drawToSummit { points.append(target) }    // линия до вершины
                    else { staging = last }                       // конец троп — базовый лагерь
                } else {
                    points.append(target)
                    lengthM += gap
                    movingS += gap / straightLegSpeed
                }
            }
        }
        return RouteDraft(points: points, lengthM: lengthM, movingSeconds: movingS, cableCoveredM: cableM, stagingPoint: staging)
    }

    /// Прямой отрезок, когда движок участок проложить не смог.
    private static func straightDraft(from a: Coordinate, to b: Coordinate, isSummitLeg: Bool) -> RouteDraft {
        let d = distance(a, b)
        return RouteDraft(points: [a, b], lengthM: d,
                          movingSeconds: d / (isSummitLeg ? offTrailSpeed : straightLegSpeed),
                          cableCoveredM: cableCoveredMeters(points: [a, b]))
    }

    /// Точка на доле `f` отрезка a→b (по координатам).
    private static func interpolate(_ a: Coordinate, _ b: Coordinate, _ f: Double) -> Coordinate {
        Coordinate(lon: a.lon + (b.lon - a.lon) * f, lat: a.lat + (b.lat - a.lat) * f)
    }

    // MARK: Учёт канатки и реалистичное время

    /// Сколько метров пути проходит вдоль линий канатки (обе точки сегмента рядом с линией).
    static func cableCoveredMeters(points: [Coordinate]) -> Double {
        guard points.count >= 2 else { return 0 }
        let lines = CableCarsData.all.map(\.lineCoordinates)
        var covered = 0.0
        for i in 0..<(points.count - 1) {
            let a = cl(points[i]), b = cl(points[i + 1])
            if nearAnyLine(a, lines) && nearAnyLine(b, lines) { covered += distance(points[i], points[i + 1]) }
        }
        return covered
    }

    // Движок CordRouting считает идеальное «время в движении» по Тоблеру (6 км/ч, без привалов).
    // Реальный выход длиннее: привалы, тропа, ориентирование, усталость — переводим множителем,
    // растущим с длительностью.
    static let fatigueBase = 1.2
    static let fatiguePerHour = 0.05
    static let fatigueMaxBonus = 0.45

    static func fatigueFactor(movingHours: Double) -> Double {
        fatigueBase + min(fatigueMaxBonus, max(0, movingHours) * fatiguePerHour)
    }

    /// Реальная оценка: ходовое время × коэффициент усталости + поездка на канатке (её не растягиваем).
    static func estimatedSeconds(draft: RouteDraft) -> Double {
        let rideS = draft.cableCoveredM / cableSpeed
        let coveredWalkS = draft.lengthM > 0 ? draft.movingSeconds * draft.cableCoveredM / draft.lengthM : 0
        let walkMovingS = max(0, draft.movingSeconds - coveredWalkS)
        return walkMovingS * fatigueFactor(movingHours: walkMovingS / 3600) + rideS
    }

    // MARK: Сезон и акклиматизация

    /// Часов хода в дне: лето (1 мая – 15 октября) — 12, иначе — 9.
    static func dayHours(on date: Date = Date()) -> Double {
        let c = Calendar(identifier: .gregorian).dateComponents([.month, .day], from: date)
        let m = c.month ?? 1, d = c.day ?? 1
        let isSummer: Bool
        switch m {
        case 5, 6, 7, 8, 9: isSummer = true
        case 10:            isSummer = d <= 15
        default:            isSummer = false
        }
        return isSummer ? 12 : 9
    }

    /// Акклиматизационные дни для пика: 0 до 4500 м, иначе 1 + по дню на каждые полные 500 м выше.
    static func acclimDays(peakMeters: Int) -> Int {
        guard peakMeters > 4500 else { return 0 }
        return 1 + (peakMeters - 4500) / 500
    }

    /// Ходовых дней на маршрут с учётом сезонной длины дня.
    static func tripDays(hours: Double, on date: Date = Date()) -> Int {
        max(1, Int((hours / dayHours(on: date)).rounded(.up)))
    }

    // MARK: Сборка Trail

    static func makeTrail(peak: Peak, start: RoutePlace, draft: RouteDraft) -> Trail {
        let coords = draft.points.map { cl($0) }
        let hours = estimatedSeconds(draft: draft) / 3600.0
        let acclim = acclimDays(peakMeters: PeakElevationParser.parse(from: peak.name) ?? 0)
        return Trail(
            name: L10n.formatted("auto.routeName", peak.localizedName),
            targetPeakName: peak.name,
            startTitle: start.name,
            startCoordinate: start.coordinate,
            endTitle: peak.name,
            endCoordinate: peak.coordinate,
            coordinates: coords,
            distanceKm: draft.lengthM / 1000.0,
            timeBadge: durationBadge(hours: hours, acclimDays: acclim),
            estimatedHours: hours,
            isAutoGenerated: true,
            baseCampCoordinate: draft.stagingPoint.map { cl($0) }
        )
    }

    // MARK: Формат времени

    /// В часах, если восхождение укладывается в один «альпинистский день» и нет акклиматизации;
    /// иначе — в днях (ходовые + акклиматизационные).
    static func durationBadge(hours: Double, acclimDays: Int) -> String {
        let hikingDays = tripDays(hours: hours)
        if hikingDays <= 1 && acclimDays == 0 {
            return L10n.formatted("auto.durationBadge", durationText(hours: hours))
        }
        let total = hikingDays + acclimDays
        if acclimDays > 0 {
            return L10n.formatted("auto.durationDaysAcclim", daysText(total), daysText(acclimDays))
        }
        return L10n.formatted("auto.durationDays", daysText(total))
    }

    /// «2 ч 30 мин» / «45 мин».
    static func durationText(hours: Double) -> String {
        if hours < 1 {
            let m = max(5, Int((hours * 60).rounded()))
            return L10n.formatted("auto.minutes", m)
        }
        let h = Int(hours)
        let m = Int(((hours - Double(h)) * 60).rounded())
        if m == 0 { return L10n.formatted("auto.hoursOnly", h) }
        return L10n.formatted("auto.hoursMinutes", h, m)
    }

    /// «1 день» / «2 дня» / «5 дней» с правильной формой по языку.
    static func daysText(_ n: Int) -> String {
        switch AppLanguage.current {
        case .russian:
            let n10 = n % 10, n100 = n % 100
            let form: String
            if n10 == 1 && n100 != 11 { form = "день" }
            else if (2...4).contains(n10) && !(12...14).contains(n100) { form = "дня" }
            else { form = "дней" }
            return "\(n) \(form)"
        case .english:
            return n == 1 ? "1 day" : "\(n) days"
        case .kazakh:
            return "\(n) күн"
        }
    }

    // MARK: Гео-хелперы

    private static func cl(_ c: Coordinate) -> CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: c.lat, longitude: c.lon)
    }

    private static func location(_ c: CLLocationCoordinate2D) -> CLLocation {
        CLLocation(latitude: c.latitude, longitude: c.longitude)
    }

    private static func distance(_ a: CLLocationCoordinate2D, _ b: CLLocationCoordinate2D) -> Double {
        location(a).distance(from: location(b))
    }

    private static func distance(_ a: Coordinate, _ b: Coordinate) -> Double {
        distance(cl(a), cl(b))
    }

    private static func distancePointToSegment(_ p: CLLocationCoordinate2D, _ a: CLLocationCoordinate2D, _ b: CLLocationCoordinate2D) -> Double {
        let mPerDegLat = 111_132.0
        let mPerDegLon = 111_320.0 * cos(a.latitude * .pi / 180)
        func xy(_ c: CLLocationCoordinate2D) -> (Double, Double) {
            ((c.longitude - a.longitude) * mPerDegLon, (c.latitude - a.latitude) * mPerDegLat)
        }
        let (px, py) = xy(p)
        let (bx, by) = xy(b)
        let len2 = bx * bx + by * by
        if len2 == 0 { return hypot(px, py) }
        let t = max(0, min(1, (px * bx + py * by) / len2))
        return hypot(px - t * bx, py - t * by)
    }

    private static func nearAnyLine(_ p: CLLocationCoordinate2D, _ lines: [[CLLocationCoordinate2D]]) -> Bool {
        for line in lines where distanceToPolyline(p, line) <= cableProximityM { return true }
        return false
    }

    private static func distanceToPolyline(_ p: CLLocationCoordinate2D, _ line: [CLLocationCoordinate2D]) -> Double {
        guard line.count >= 2 else { return line.first.map { distance(p, $0) } ?? .infinity }
        var best = Double.infinity
        for i in 0..<(line.count - 1) {
            best = min(best, distancePointToSegment(p, line[i], line[i + 1]))
        }
        return best
    }
}
