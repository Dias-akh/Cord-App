#if DEBUG
import SwiftUI
import CoreLocation
import CordRouting
import os

/// Отладочные проверки вкладки «Маршруты» без входа в аккаунт (только DEBUG).
///
/// `-CordRoutePlannerTest` — гоняет `RoutePlanner` (поля, отмена устаревших запросов, привязка к
/// тропе, ошибки, тексты ru/en, местоположение) и рисует форму в PNG (путь — в логе «Routing»).
/// `-CordRoutePlannerPreview <route|slope|pick|search|empty>` — открывает экран вкладки с картой
/// поверх экрана входа, чтобы посмотреть его глазами (скриншот симулятора).
@MainActor
enum RoutePlannerSelfTest {
    static let argument = "-CordRoutePlannerTest"
    static let previewArgument = "-CordRoutePlannerPreview"

    private static let medeu = CLLocationCoordinate2D(latitude: 43.159722, longitude: 77.058056)
    private static let furmanov = CLLocationCoordinate2D(latitude: 43.149454, longitude: 77.116492)
    private static let kimasar = CLLocationCoordinate2D(latitude: 43.162479, longitude: 77.087781)
    private static let bao = CLLocationCoordinate2D(latitude: 43.056534, longitude: 76.980349)
    /// В 830 м от ближайшей тропы: с прежним радиусом 300 м была бы ошибка.
    private static let offTrail = CLLocationCoordinate2D(latitude: 43.05, longitude: 77.15)
    private static let kapchagay = CLLocationCoordinate2D(latitude: 43.85, longitude: 77.40)
    private static let astana = CLLocationCoordinate2D(latitude: 51.13, longitude: 71.43)

    private static func point(_ c: CLLocationCoordinate2D, _ placeName: String? = nil) -> PlannerWaypoint {
        if let place = placeName.flatMap(RoutePlace.named) { return PlannerWaypoint(place: place) }
        return PlannerWaypoint(coordinate: c)
    }

    static func run() async {
        let log = RoutingLog.logger
        var failures = 0
        func check(_ ok: Bool, _ what: String) {
            if !ok { failures += 1 }
            log.info("planner-test: \(what, privacy: .public) — \(ok ? "OK" : "FAIL", privacy: .public)")
        }
        log.info("planner-test: start")
        let savedColorMode = UserDefaults.standard.string(forKey: "routing.colorMode")
        let p = RoutePlanner()

        // 1. Пустая форма — маршрута нет.
        check(p.stops.count == 2 && p.outcome == nil && !p.isRouting, "пустая форма: старт и финиш, без запроса")

        // 2. Старт и финиш — маршрут как в CLI; линия раскраски непрерывна.
        p.set(p.startID, to: point(medeu))
        check(!p.isRouting && p.outcome == nil, "только старт: без запроса")
        p.set(p.finishID, to: point(furmanov, "Гора Фурманова 3053м"))
        await settle(p)
        check(near(p, 6847.3), "Медео → Фурманова: \(length(p)) м")
        p.colorMode = .difficulty
        check(runsAreContinuous(p), "сложность: \(p.runs.count) участков, непрерывны, соседние разного цвета")
        p.colorMode = .slope
        check(runsAreContinuous(p) && p.runs.allSatisfy { $0.colorClass >= .slope0 }, "крутизна: \(p.runs.count) участков")
        p.colorMode = .difficulty

        // 3. «Добавить точку»: пустая промежуточная не мешает маршруту.
        let via = p.addVia()
        await settle(p)
        check(p.stops.count == 3 && near(p, 6847.3), "добавить точку: пустое поле, маршрут прежний")

        // 4. Промежуточная точка.
        if let via { p.set(via, to: point(kimasar)) }
        await settle(p)
        check(near(p, 6885.0), "Медео → Кимасар → Фурманова: \(length(p)) м")

        // 5. Быстрые правки подряд: в силе только результат последней.
        if let via {
            p.set(via, to: point(bao))
            p.remove(via)
        }
        await settle(p)
        check(p.stops.count == 2 && near(p, 6847.3), "две правки подряд → снова Медео → Фурманова: \(length(p)) м")

        // 6. Поменять старт и финиш.
        p.swapDirection()
        await settle(p)
        let first = p.outcome?.route.waypoints.first?.input
        check(p.stops.first?.point?.place != nil && first.map { abs($0.lat - furmanov.latitude) < 1e-9 } == true,
              "поменять местами: старт на Фурманова, \(length(p)) м")
        p.swapDirection()
        await settle(p)

        // 7. Точка в стороне от тропы привязывается к ближайшей тропе (раньше — ошибка).
        p.set(p.startID, to: point(offTrail))
        p.set(p.finishID, to: point(medeu))
        await settle(p)
        let snap = p.outcome?.route.waypoints.first?.distanceM ?? 0
        check(p.error == nil && near(p, 23405.1) && snap > 300, "точка в \(Int(snap)) м от тропы: маршрут \(length(p)) м, как в CLI")

        // 8. Ошибки: троп нет в радиусе 5 км; точка вне данных.
        p.set(p.finishID, to: point(kapchagay))
        await settle(p)
        check(p.outcome == nil && p.runs.isEmpty && code(p.error) == "point_too_far", "Капчагай: \(code(p.error))")
        logMessage(p, log: log)
        p.set(p.finishID, to: point(astana))
        await settle(p)
        check(code(p.error) == "outside_coverage", "Астана: \(code(p.error))")
        logMessage(p, log: log)

        // 9. Тексты всех ошибок в обоих языках: ни один ключ не остался непереведённым.
        let samples: [any Error] = [
            RoutingFailure.noOfflineData,
            RoutingFailure.outsideCoverage(waypointIndices: [0, 1], available: RoutingDatasetStore.shared.datasets()),
            RoutingFailure.spansDatasets,
            RoutingFailure.engine(.noRoute(leg: 0)),
            RoutingFailure.engine(.pointTooFarFromTrail(index: 1, radius: 5000, nearestDistance: nil)),
            RoutingFailure.engine(.pointTooFarFromTrail(index: 1, radius: 300, nearestDistance: 1234.4)),
            RoutingFailure.engine(.missingTiles([])),
            RoutingFailure.engine(.corruptTile("E077_N43.crdg", "x")),
            URLError(.badURL),
        ]
        for language in [AppLanguage.russian, .english] {
            withLanguage(language) {
                for error in samples {
                    let text = RoutePlannerText.message(for: error, name: p.requestPointName)
                    check(!text.contains("routing.") && !text.contains("%"), "[\(language.rawValue)] \(text)")
                }
            }
        }

        // 10. «Начать заново»: старт — текущее местоположение (в симуляторе: Features → Location).
        p.reset()
        check(p.stops.count == 2 && p.stops[1].point == nil && p.locatingStopID == p.startID, "начать заново: определяется старт")
        for _ in 0..<1500 where p.locatingStopID != nil { try? await Task.sleep(for: .milliseconds(10)) }
        if let start = p.stops[0].point {
            log.info("planner-test: моё местоположение \(start.coordinate.latitude, format: .fixed(precision: 5)), \(start.coordinate.longitude, format: .fixed(precision: 5))")
            check(start.isMyLocation, "старт — моё местоположение")
        } else {
            check(p.locationFailedStopID == p.startID, "местоположение недоступно — поле помечено")
        }

        // 11. Картинки формы в разных состояниях.
        let files = await renderForms()
        log.info("planner-test: формы нарисованы: \(files.map(\.path).joined(separator: " "), privacy: .public)")

        if let savedColorMode { UserDefaults.standard.set(savedColorMode, forKey: "routing.colorMode") }
        else { UserDefaults.standard.removeObject(forKey: "routing.colorMode") }
        log.info("planner-test: done, \(failures == 0 ? "ALL OK" : "\(failures) FAIL", privacy: .public)")
    }

    // MARK: - Предпросмотр экрана

    private static var previewWindow: UIWindow?

    static func showPreview(_ state: String) async {
        var scene: UIWindowScene?
        for _ in 0..<100 {
            scene = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first
            if scene != nil { break }
            try? await Task.sleep(for: .milliseconds(100))
        }
        guard let scene else { return }

        let planner = RoutePlanner()
        var searchStopID: UUID?
        if state != "empty" {
            planner.set(planner.startID, to: point(medeu))
            if let via = planner.addVia() { planner.set(via, to: point(kimasar)) }
            planner.set(planner.finishID, to: point(furmanov, "Гора Фурманова 3053м"))
        }
        if state == "slope" { planner.colorMode = .slope }
        if state == "pick" { planner.beginPicking(planner.finishID) }
        if state == "search" { searchStopID = planner.finishID }

        let window = UIWindow(windowScene: scene)
        window.rootViewController = UIHostingController(
            rootView: RoutePlannerScreen(planner: planner, searchStopID: searchStopID).preferredColorScheme(.dark))
        window.windowLevel = .normal + 1
        window.makeKeyAndVisible()
        previewWindow = window
        RoutingLog.logger.info("planner-preview: \(state, privacy: .public)")
    }

    // MARK: - Помощники

    private static func settle(_ p: RoutePlanner) async {
        for _ in 0..<1000 where p.isRouting {
            try? await Task.sleep(for: .milliseconds(10))
        }
    }

    private static func length(_ p: RoutePlanner) -> Double { p.outcome?.route.stats.lengthM ?? -1 }

    private static func near(_ p: RoutePlanner, _ expected: Double) -> Bool { abs(length(p) - expected) < 0.5 }

    private static func code(_ error: (any Error)?) -> String {
        switch error {
        case RoutingFailure.engine(let e)?: e.code
        case RoutingFailure.outsideCoverage?: "outside_coverage"
        case nil: "нет ошибки"
        case let other?: String(describing: other)
        }
    }

    /// Участки покрывают всю линию, стыкуются в общих точках, соседние — разных классов.
    private static func runsAreContinuous(_ p: RoutePlanner) -> Bool {
        guard let route = p.outcome?.route, let firstRun = p.runs.first, let lastRun = p.runs.last else { return false }
        func same(_ a: CLLocationCoordinate2D?, _ b: RoutePoint?) -> Bool {
            guard let a, let b else { return false }
            return a.latitude == b.lat && a.longitude == b.lon
        }
        guard same(firstRun.coordinates.first, route.coordinates.first),
              same(lastRun.coordinates.last, route.coordinates.last) else { return false }
        for (a, b) in zip(p.runs, p.runs.dropFirst()) {
            guard a.colorClass != b.colorClass,
                  let end = a.coordinates.last, let start = b.coordinates.first,
                  end.latitude == start.latitude, end.longitude == start.longitude else { return false }
        }
        let points = p.runs.reduce(0) { $0 + $1.coordinates.count } - (p.runs.count - 1)
        return points == route.coordinates.count
    }

    private static func withLanguage(_ language: AppLanguage, _ body: () -> Void) {
        let saved = UserDefaults.standard.string(forKey: "appLanguage")
        UserDefaults.standard.set(language.rawValue, forKey: "appLanguage")
        body()
        if let saved { UserDefaults.standard.set(saved, forKey: "appLanguage") }
        else { UserDefaults.standard.removeObject(forKey: "appLanguage") }
    }

    private static func logMessage(_ p: RoutePlanner, log: Logger) {
        for language in [AppLanguage.russian, .english] {
            withLanguage(language) {
                log.info("planner-test: сообщение [\(language.rawValue, privacy: .public)]: \(p.errorMessage ?? "-", privacy: .public)")
            }
        }
    }

    /// Рисует форму в разных состояниях: по одной склеенной картинке на язык.
    private static func renderForms() async -> [URL] {
        let languages = [AppLanguage.russian, .english]
        var shots: [AppLanguage: [UIImage]] = [:]
        func snap(_ make: () -> some View) {
            for language in languages {
                withLanguage(language) {
                    let renderer = ImageRenderer(content: make().frame(width: 380).padding(10).background(Color(white: 0.35)))
                    renderer.scale = 2
                    if let image = renderer.uiImage { shots[language, default: []].append(image) }
                }
            }
        }

        // Пустая форма.
        let empty = RoutePlanner()
        snap { RoutePlannerForm(planner: empty) { _ in } }
        // Маршрут с промежуточной точкой.
        let p = RoutePlanner()
        p.set(p.startID, to: point(medeu))
        let via = p.addVia()
        if let via { p.set(via, to: point(kimasar)) }
        p.set(p.finishID, to: point(furmanov, "Гора Фурманова 3053м"))
        await settle(p)
        snap { RoutePlannerForm(planner: p) { _ in } }
        // Крутизна и пустая промежуточная точка.
        p.colorMode = .slope
        if let via { p.set(via, to: nil) }
        await settle(p)
        snap { RoutePlannerForm(planner: p) { _ in } }
        p.colorMode = .difficulty
        // Ошибка.
        p.set(p.finishID, to: point(kapchagay))
        await settle(p)
        snap { RoutePlannerForm(planner: p) { _ in } }
        // Плашка выбора на карте.
        snap { RoutePickBanner(title: L10n.formatted("routing.pick.title", RoutePlannerText.roleTitle(.finish))) {} }

        var urls: [URL] = []
        for language in languages {
            let images = shots[language] ?? []
            let width = images.map(\.size.width).max() ?? 1
            let height = images.reduce(0) { $0 + $1.size.height + 8 }
            let combined = UIGraphicsImageRenderer(size: CGSize(width: width, height: height)).image { ctx in
                UIColor.black.setFill()
                ctx.fill(CGRect(x: 0, y: 0, width: width, height: height))
                var y: CGFloat = 0
                for image in images {
                    image.draw(at: CGPoint(x: 0, y: y))
                    y += image.size.height + 8
                }
            }
            let url = FileManager.default.temporaryDirectory.appending(path: "planner-\(language.rawValue).png")
            if let data = combined.pngData(), (try? data.write(to: url)) != nil { urls.append(url) }
        }
        return urls
    }
}
#endif
