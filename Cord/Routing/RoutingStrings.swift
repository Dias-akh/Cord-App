import Foundation

/// Строки маршрутизации (ru/en). Подключены к `L10n.t`: ключи `routing.*` ищутся здесь,
/// если их нет в общей таблице. Для казахского языка `L10n` берёт русский вариант.
enum RoutingStrings {
    static let table: [String: [AppLanguage: String]] = [
        "routing.tab": [.russian: "Маршруты", .english: "Routes"],
        "routing.title": [.russian: "Маршрут", .english: "Route"],
        "routing.region.zailiysky_alatau": [.russian: "Заилийский Алатау", .english: "Trans-Ili Alatau"],

        "routing.waypoint.start": [.russian: "Старт", .english: "Start"],
        "routing.waypoint.finish": [.russian: "Финиш", .english: "Finish"],
        "routing.waypoint.via": [.russian: "Точка %ld", .english: "Point %ld"],

        "routing.placeholder.start": [.russian: "Откуда?", .english: "From?"],
        "routing.placeholder.finish": [.russian: "Куда? Пик или точка на карте", .english: "Where to? A peak or a point on the map"],
        "routing.placeholder.via": [.russian: "Промежуточная точка", .english: "Stopover"],
        "routing.myLocation": [.russian: "Моё местоположение", .english: "My location"],
        "routing.locating": [.russian: "Определяю местоположение…", .english: "Getting your location…"],
        "routing.location.unavailable": [.russian: "Не удалось определить местоположение", .english: "Couldn't get your location"],
        "routing.mapPoint": [.russian: "Точка на карте", .english: "Point on the map"],

        "routing.action.addPoint": [.russian: "Добавить точку", .english: "Add a point"],
        "routing.action.pickOnMap": [.russian: "Указать на карте", .english: "Choose on the map"],
        "routing.action.removePoint": [.russian: "Убрать точку", .english: "Remove the point"],
        "routing.action.swap": [.russian: "Поменять старт и финиш", .english: "Swap start and finish"],
        "routing.action.reset": [.russian: "Начать заново", .english: "Start over"],

        "routing.pick.title": [.russian: "Коснитесь карты: %@", .english: "Tap the map: %@"],
        "routing.pick.hint": [.russian: "Можно коснуться значка пика", .english: "You can tap a peak icon"],

        "routing.search.prompt": [.russian: "Поиск пика", .english: "Search peaks"],
        "routing.search.places": [.russian: "Места", .english: "Places"],
        "routing.search.peaks": [.russian: "Пики", .english: "Peaks"],
        "routing.search.peaksNearby": [.russian: "Пики, ближе к старту — выше", .english: "Peaks, nearest to the start first"],
        "routing.search.empty": [.russian: "Ничего не найдено", .english: "Nothing found"],

        "routing.colorMode.difficulty": [.russian: "Сложность", .english: "Difficulty"],
        "routing.colorMode.slope": [.russian: "Крутизна", .english: "Steepness"],
        "routing.legend.sac.t1": [.russian: "T1 тропа", .english: "T1 hiking"],
        "routing.legend.sac.t2": [.russian: "T2 горная тропа", .english: "T2 mountain"],
        "routing.legend.sac.t3": [.russian: "T3 сложная", .english: "T3 demanding"],
        "routing.legend.sac.t4": [.russian: "T4+ альпинистская", .english: "T4+ alpine"],
        "routing.legend.sac.none": [.russian: "без оценки", .english: "not rated"],
        "routing.legend.slope.0": [.russian: "до 5%", .english: "under 5%"],
        "routing.legend.slope.1": [.russian: "5–10%", .english: "5–10%"],
        "routing.legend.slope.2": [.russian: "10–15%", .english: "10–15%"],
        "routing.legend.slope.3": [.russian: "15–25%", .english: "15–25%"],
        "routing.legend.slope.4": [.russian: "от 25%", .english: "25% and more"],

        "routing.unit.km": [.russian: "%@ км", .english: "%@ km"],
        "routing.unit.m": [.russian: "%@ м", .english: "%@ m"],

        "routing.status.routing": [.russian: "Строю маршрут…", .english: "Building the route…"],
        "routing.status.chooseStart": [.russian: "Выберите, откуда идти", .english: "Choose where to start"],
        "routing.status.chooseFinish": [.russian: "Выберите, куда идти: пик из поиска или точку на карте",
                                        .english: "Choose where to go: a peak from search or a point on the map"],

        "routing.error.generic": [.russian: "Не удалось построить маршрут.", .english: "Couldn't build the route."],
        "routing.error.noOfflineData": [
            .russian: "Нет офлайн-данных для маршрутов. Переустановите приложение или скачайте регион.",
            .english: "No offline routing data. Reinstall the app or download a region."],
        "routing.error.outsideCoverage": [
            .russian: "%1$@: вне области офлайн-данных. Маршруты строятся в пределах: %2$@.",
            .english: "%1$@: outside the offline data. Routes are available within: %2$@."],
        "routing.error.spansDatasets": [
            .russian: "Точки попали в разные регионы — между ними маршрут не построить.",
            .english: "The points are in different regions, so no route can connect them."],
        "routing.error.noRoute": [
            .russian: "Между «%1$@» и «%2$@» нет пешего пути.",
            .english: "There's no walking path between “%1$@” and “%2$@”."],
        "routing.error.pointTooFar": [
            .russian: "«%1$@»: ближайшая тропа в %2$ld м.",
            .english: "“%1$@”: the nearest trail is %2$ld m away."],
        "routing.error.noTrailNearby": [
            .russian: "Рядом с «%1$@» нет троп (в радиусе %2$ld км).",
            .english: "No trails within %2$ld km of “%1$@”."],
        "routing.error.missingTiles": [
            .russian: "Для этого участка нет офлайн-данных.",
            .english: "Offline data for this area isn't downloaded."],
        "routing.error.dataCorrupted": [
            .russian: "Офлайн-данные повреждены. Переустановите приложение или скачайте регион заново.",
            .english: "The offline data is damaged. Reinstall the app or download the region again."],
    ]
}
