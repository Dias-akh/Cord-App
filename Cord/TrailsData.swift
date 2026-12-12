import Foundation
import CoreLocation

enum TrailsData {
    static let all: [Trail] = [
        Trail(
            name: "Медео - Пик Фурманова",
            targetPeakName: "Гора Фурманова 3053м",
            difficulty: "Новичок",
            startTitle: "Медео",
            startCoordinate: CLLocationCoordinate2D(latitude: 43.159722, longitude: 77.058056),
            endTitle: "Пик Фурманова",
            endCoordinate: CLLocationCoordinate2D(latitude: 43.149454, longitude: 77.116492),
            gpxFileName: "Furmanov",
            distanceKm: 5.4,
            timeBadge: "Подъем 5-6 часов (В сред. темпе)",
            timingPoints: [
                TrailTimingPoint(id: "1", title: "Медео", coordinate: CLLocationCoordinate2D(latitude: 43.159939, longitude: 77.058333), timingText: "5:00 - 7:30"),
                TrailTimingPoint(id: "2", title: "Кимасар", coordinate: CLLocationCoordinate2D(latitude: 43.162479, longitude: 77.087781), timingText: "6:30 - 9:30"),
                TrailTimingPoint(id: "3", title: "Качели", coordinate: CLLocationCoordinate2D(latitude: 43.159492, longitude: 77.103585), timingText: "7:45 - 10:00"),
                TrailTimingPoint(id: "4", title: "Поляна Энтузиастов", coordinate: CLLocationCoordinate2D(latitude: 43.155253, longitude: 77.114664), timingText: "9:00 - 11:20"),
                TrailTimingPoint(id: "5", title: "Гора Фурманова", coordinate: CLLocationCoordinate2D(latitude: 43.149454, longitude: 77.116492), timingText: "10:00 - 12:20")
                ]
        ),
        Trail(
            name: "Аюсай - БАО",
            targetPeakName: "Большое Алматинское Озеро",
            difficulty: "Новичок",
            startTitle: " Аюсай",
            startCoordinate: CLLocationCoordinate2D(latitude: 43.101481, longitude: 76.944975),
            endTitle: "Скамейка возле БАО",
            endCoordinate: CLLocationCoordinate2D(latitude: 43.056534, longitude: 76.980349),
            gpxFileName: "Бао_труба_7.6",
            distanceKm: 7.6,
            timeBadge: "2-3 часа (В сред. темпе)"
        ),
        Trail(
            name: "Аюсай - БАО",
            targetPeakName: "Большое Алматинское Озеро",
            difficulty: "Новичок",
            startTitle: " Аюсай",
            startCoordinate: CLLocationCoordinate2D(latitude: 43.101481, longitude: 76.944975),
            endTitle: "Скамейка возле БАО",
            endCoordinate: CLLocationCoordinate2D(latitude: 43.056534, longitude: 76.980349),
            gpxFileName: "БАО(асфальт_10.8)",
            distanceKm: 10.8,
            timeBadge: "3.5-4 часа (В сред. темпе)"
        ),
        Trail(
            name: "Шлагбаум - БАП",
            targetPeakName: "Большой Алматинский Пик 3681 м",
            difficulty: "Средний",
            startTitle: "Шлагбаум",
            startCoordinate: CLLocationCoordinate2D(latitude: 43.074346, longitude: 76.988581),
            endTitle: "БАО_фр",
            endCoordinate: CLLocationCoordinate2D(latitude: 43.055289, longitude: 76.933592),
            gpxFileName: "БАП",
            distanceKm: 12,
            timeBadge: "Подъем 6-8 часов (В сред. темпе)"
        ),
        Trail(
            name: "Медео - Пик Букреева",
            targetPeakName: "Пик Букреева 3010 м",
            difficulty: "Новичок",
            startTitle: "Медео",
            startCoordinate: CLLocationCoordinate2D(latitude: 43.166619, longitude: 77.134807),
            endTitle: "Пик Букреева",
            endCoordinate: CLLocationCoordinate2D(latitude: 43.159895, longitude: 77.058176),
            gpxFileName: "букреева",
            distanceKm: 9.1,
            timeBadge: "Подъем 6-7 часов (В сред. темпе)"
        ),
        Trail(
            name: "Кок Жайлау",
            targetPeakName: "Кок Жайлау 2250 м",
            difficulty: "Новичок",
            startTitle: "Акбулак(Остановка)",
            startCoordinate: CLLocationCoordinate2D(latitude: 43.162023, longitude: 77.040937),
            endTitle: "Кок Жайлау",
            endCoordinate: CLLocationCoordinate2D(latitude: 43.140435, longitude: 77.000769),
            gpxFileName: "как_жайлау",
            distanceKm: 3.8,
            timeBadge: "Подъем 2-3 часа (В сред. темпе)"
        ),
        Trail(
            name: "Медео - Пик Панорама",
            targetPeakName: "Пик Панорама 3260 м",
            difficulty: "Новичок",
            startTitle: "Медео",
            startCoordinate: CLLocationCoordinate2D(latitude: 43.159904, longitude: 77.058098),
            endTitle: "Пик Панорама",
            endCoordinate: CLLocationCoordinate2D(latitude: 43.142874, longitude: 77.116703),
            gpxFileName: "Panorama",
            distanceKm: 9,
            timeBadge: "Подъем 5 часов (В сред. темпе)",
            timingPoints: [
                TrailTimingPoint(id: "1", title: "Медео", coordinate: CLLocationCoordinate2D(latitude: 43.159939, longitude: 77.058333), timingText: "5:00 - 7:30"),
                TrailTimingPoint(id: "2", title: "Кимасар", coordinate: CLLocationCoordinate2D(latitude: 43.162479, longitude: 77.087781), timingText: "6:30 - 9:30"),
                TrailTimingPoint(id: "3", title: "Качели", coordinate: CLLocationCoordinate2D(latitude: 43.159492, longitude: 77.103585), timingText: "7:45 - 10:00"),
                TrailTimingPoint(id: "4", title: "Поляна Энтузиастов", coordinate: CLLocationCoordinate2D(latitude: 43.155253, longitude: 77.114664), timingText: "9:00 - 11:20"),
                TrailTimingPoint(id: "5", title: "Гора Фурманова", coordinate: CLLocationCoordinate2D(latitude: 43.149454, longitude: 77.116492), timingText: "10:00 - 12:20"),
                TrailTimingPoint(id: "6", title: "Пик Панорама", coordinate: CLLocationCoordinate2D(latitude: 43.142620, longitude: 77.116685), timingText: "11:10 - 13:30")
                ]
        ),
        Trail(
            name: "Малая Алматинская кругосветка (Пик Башута по пути)",
            targetPeakName: "Пик Башута 3355 м",
            difficulty: "Продвинутый",
            startTitle: "Медео",
            startCoordinate: CLLocationCoordinate2D(latitude: 43.159858, longitude: 77.058196),
            endTitle: "Пик Чимбулачка",
            endCoordinate: CLLocationCoordinate2D(latitude: 43.113268, longitude: 77.110987),
            gpxFileName: "МАК",
            distanceKm: 13,
            timeBadge: "Путь от 8 часов (В сред. темпе)",
            timingPoints: [
                TrailTimingPoint(id: "1", title: "Медео", coordinate: CLLocationCoordinate2D(latitude: 43.159939, longitude: 77.058333), timingText: "5:00 - 7:30"),
                TrailTimingPoint(id: "2", title: "Кимасар", coordinate: CLLocationCoordinate2D(latitude: 43.162479, longitude: 77.087781), timingText: "6:30 - 9:30"),
                TrailTimingPoint(id: "3", title: "Качели", coordinate: CLLocationCoordinate2D(latitude: 43.159492, longitude: 77.103585), timingText: "7:45 - 10:00"),
                TrailTimingPoint(id: "4", title: "Поляна Энтузиастов", coordinate: CLLocationCoordinate2D(latitude: 43.155253, longitude: 77.114664), timingText: "9:00 - 11:20"),
                TrailTimingPoint(id: "5", title: "Гора Фурманова", coordinate: CLLocationCoordinate2D(latitude: 43.149454, longitude: 77.116492), timingText: "10:00 - 12:20"),
                TrailTimingPoint(id: "6", title: "Пик Панорама", coordinate: CLLocationCoordinate2D(latitude: 43.142620, longitude: 77.116685), timingText: "11:10 - 13:30"),
                TrailTimingPoint(id: "7", title: "Пик Башута", coordinate: CLLocationCoordinate2D(latitude: 43.135770, longitude: 77.115955), timingText: "12:00 - 14:30"),
                TrailTimingPoint(id: "8", title: "Пик Чимбулачка", coordinate: CLLocationCoordinate2D(latitude: 43.124088, longitude: 77.116084), timingText: "13:45 - 16:10"),
                TrailTimingPoint(id: "9", title: "Комби 2", coordinate: CLLocationCoordinate2D(latitude: 43.113183, longitude: 77.110878), timingText: "14:55 - 17:00")
            ]
        ),
        Trail(
            name: "Малая Алматинская кругосветка (Пик Чимбулачка по пути)",
            targetPeakName: "Пик Чимбулачка 3450 м",
            difficulty: "Продвинутый",
            startTitle: "Медео",
            startCoordinate: CLLocationCoordinate2D(latitude: 43.159858, longitude: 77.058196),
            endTitle: "Пик Чимбулачка",
            endCoordinate: CLLocationCoordinate2D(latitude: 43.113268, longitude: 77.110987),
            gpxFileName: "МАК",
            distanceKm: 13,
            timeBadge: "Путь от 8 часов (В сред. темпе)"
        ),
        Trail(
            name: "Пик Титова",
            targetPeakName: "Пик Титова 3871 м",
            difficulty: "Средний",
            startTitle: "Шымбулак",
            startCoordinate: CLLocationCoordinate2D(latitude: 43.127839, longitude: 77.079961),
            endTitle: "Пик Титова",
            endCoordinate: CLLocationCoordinate2D(latitude: 43.074808, longitude: 77.04854),
            gpxFileName: "пик_титова",
            distanceKm: 11,
            timeBadge: "Подъем 6-8 часов (В сред. темпе)"
        ),
        Trail(
            name: "Пик Молодежный",
            targetPeakName: "Пик Молодежный 4147 м",
            difficulty: "Продвинутый",
            startTitle: "Эдельвейс",
            startCoordinate: CLLocationCoordinate2D(latitude: 43.084075, longitude: 76.973172),
            endTitle: "Пик Молодежный",
            endCoordinate: CLLocationCoordinate2D(latitude: 43.053176, longitude: 77.061359),
            gpxFileName: "50лет_молодежный_10.8",
            distanceKm: 10.8,
            timeBadge: "Подъем до 13 часов (В сред. темпе)",
            timingPoints: [
                TrailTimingPoint(id: "1", title: "Эдельвейс", coordinate: CLLocationCoordinate2D(latitude: 43.084075, longitude: 76.973172), timingText: "23:00 - 02:00"),
                TrailTimingPoint(id: "2", title: "Альпийская Роза", coordinate: CLLocationCoordinate2D(latitude: 43.074322, longitude: 76.988517), timingText: "00:30 - 03:30"),
                TrailTimingPoint(id: "3", title: "Перевал Шукур", coordinate: CLLocationCoordinate2D(latitude: 43.066967, longitude: 77.017905), timingText: "03:00 - 5:40"),
                TrailTimingPoint(id: "4", title: "пик 50 лет ВЛКСМ", coordinate: CLLocationCoordinate2D(latitude: 43.054019, longitude: 77.050033), timingText: "11:30 - 13:30"),
                TrailTimingPoint(id: "5", title: "пик Молодежный", coordinate: CLLocationCoordinate2D(latitude: 43.053176, longitude: 77.061359), timingText: "12:10 - 14:20")
            ]
        ),
        Trail(
            name: "Пик Приборная",
            targetPeakName: "Пик Приборная 3330 м",
            difficulty: "Средний",
            startTitle: "Конец асфальта",
            startCoordinate: CLLocationCoordinate2D(latitude: 43.116277, longitude: 77.076764),
            endTitle: "Пик Приборная",
            endCoordinate: CLLocationCoordinate2D(latitude: 43.100316, longitude: 77.051909),
            gpxFileName: "приборная+медик+мынжылкы_13.3",
            distanceKm: 13.4,
            timeBadge: "Подъем от 3 до 5 часов (В сред. темпе)",
            timingPoints: [
                TrailTimingPoint(id: "1", title: "Конец асфальта", coordinate: CLLocationCoordinate2D(latitude: 43.116277, longitude: 77.076764), timingText: "07:30 - 08:30"),
                TrailTimingPoint(id: "2", title: "Пик Приборная", coordinate: CLLocationCoordinate2D(latitude: 43.100316, longitude: 77.051909), timingText: "10:00 - 11:30"),
                TrailTimingPoint(id: "3", title: "Пик Медик", coordinate: CLLocationCoordinate2D(latitude: 43.095374, longitude: 77.055509), timingText: "10:30 - 12:00"),
                TrailTimingPoint(id: "4", title: "Пик Мынжылкы", coordinate: CLLocationCoordinate2D(latitude: 43.090564, longitude: 77.058233), timingText: "11:00 - 12:30")
            ]
        ),
        Trail(
            name: "Пик Медик",
            targetPeakName: "Пик Медик 3492 м",
            difficulty: "Средний",
            startTitle: "Конец асфальта",
            startCoordinate: CLLocationCoordinate2D(latitude: 43.116277, longitude: 77.076764),
            endTitle: "Пик Медик",
            endCoordinate: CLLocationCoordinate2D(latitude: 43.095374, longitude: 77.055509),
            gpxFileName: "приборная+медик+мынжылкы_13.3",
            distanceKm: 13.4,
            timeBadge: "Подъем от 3.5 до 5.5 часов (В сред. темпе)",
            timingPoints: [
                TrailTimingPoint(id: "1", title: "Конец асфальта", coordinate: CLLocationCoordinate2D(latitude: 43.116277, longitude: 77.076764), timingText: "07:30 - 08:30"),
                TrailTimingPoint(id: "2", title: "Пик Приборная", coordinate: CLLocationCoordinate2D(latitude: 43.100316, longitude: 77.051909), timingText: "10:00 - 11:30"),
                TrailTimingPoint(id: "3", title: "Пик Медик", coordinate: CLLocationCoordinate2D(latitude: 43.095374, longitude: 77.055509), timingText: "10:30 - 12:00"),
                TrailTimingPoint(id: "4", title: "Пик Мынжылкы", coordinate: CLLocationCoordinate2D(latitude: 43.090564, longitude: 77.058233), timingText: "11:00 - 12:30")
            ]
        ),
        Trail(
            name: "Пик Мынжылкы",
            targetPeakName: "Пик Мынжылкы 3570 м",
            difficulty: "Средний",
            startTitle: "Конец асфальта",
            startCoordinate: CLLocationCoordinate2D(latitude: 43.116277, longitude: 77.076764),
            endTitle: "Пик Мынжылкы",
            endCoordinate: CLLocationCoordinate2D(latitude: 43.090564, longitude: 77.058233),
            gpxFileName: "приборная+медик+мынжылкы_13.3",
            distanceKm: 13.4,
            timeBadge: "Подъем 4-6 часов (В сред. темпе)",
            timingPoints: [
                TrailTimingPoint(id: "1", title: "Конец асфальта", coordinate: CLLocationCoordinate2D(latitude: 43.116277, longitude: 77.076764), timingText: "07:30 - 08:30"),
                TrailTimingPoint(id: "2", title: "Пик Приборная", coordinate: CLLocationCoordinate2D(latitude: 43.100316, longitude: 77.051909), timingText: "10:00 - 11:30"),
                TrailTimingPoint(id: "3", title: "Пик Медик", coordinate: CLLocationCoordinate2D(latitude: 43.095374, longitude: 77.055509), timingText: "10:30 - 12:00"),
                TrailTimingPoint(id: "4", title: "Пик Мынжылкы", coordinate: CLLocationCoordinate2D(latitude: 43.090564, longitude: 77.058233), timingText: "11:00 - 12:30")
            ]
        ),
        Trail(
            name: "Пик 50 лет ВЛКСМ",
            targetPeakName: "Пик 50 лет ВЛКСМ 4020 м",
            difficulty: "Продвинутый",
            startTitle: "Эдельвейс",
            startCoordinate: CLLocationCoordinate2D(latitude: 43.084075, longitude: 76.973172),
            endTitle: "Пик Молодежный",
            endCoordinate: CLLocationCoordinate2D(latitude: 43.053176, longitude: 77.061359),
            gpxFileName: "50лет_молодежный_10.8",
            distanceKm: 10.8,
            timeBadge: "Подъем до 13 часов (В сред. темпе)",
            timingPoints: [
                TrailTimingPoint(id: "1", title: "Эдельвейс", coordinate: CLLocationCoordinate2D(latitude: 43.084075, longitude: 76.973172), timingText: "23:00 - 02:00"),
                TrailTimingPoint(id: "2", title: "Альпийская Роза", coordinate: CLLocationCoordinate2D(latitude: 43.074322, longitude: 76.988517), timingText: "00:30 - 03:30"),
                TrailTimingPoint(id: "3", title: "Перевал Шукур", coordinate: CLLocationCoordinate2D(latitude: 43.066967, longitude: 77.017905), timingText: "03:00 - 5:40"),
                TrailTimingPoint(id: "4", title: "пик 50 лет ВЛКСМ", coordinate: CLLocationCoordinate2D(latitude: 43.054019, longitude: 77.050033), timingText: "11:30 - 13:30"),
                TrailTimingPoint(id: "5", title: "пик Молодежный", coordinate: CLLocationCoordinate2D(latitude: 43.053176, longitude: 77.061359), timingText: "12:10 - 14:20")
            ]
        ),
        Trail(
            name: "Пик Кумбель",
            targetPeakName: "Пик Кумбель 3180 м",
            difficulty: "Новичок",
            startTitle: "Ак Булак",
            startCoordinate: CLLocationCoordinate2D(latitude: 43.162539, longitude: 77.041028),
            endTitle: "Пик Кумбель",
            endCoordinate: CLLocationCoordinate2D(latitude: 43.120154, longitude: 77.030732),
            gpxFileName: "кумбель_9",
            distanceKm: 9.0,
            timeBadge: "Путь от 6 до 8 часов (В сред. темпе)",
            timingPoints: [
                TrailTimingPoint(id: "1", title: "Ак Булак", coordinate: CLLocationCoordinate2D(latitude: 43.162539, longitude: 77.041028), timingText: "06:00 - 08:00"),
                TrailTimingPoint(id: "3", title: "Водопад Батарейка", coordinate: CLLocationCoordinate2D(latitude: 43.140244, longitude: 77.008587), timingText: "08:40 - 10:10"),
                TrailTimingPoint(id: "4", title: "Три Брата", coordinate: CLLocationCoordinate2D(latitude: 43.127823, longitude: 77.013216), timingText: "10:15 - 11:50"),
                TrailTimingPoint(id: "5", title: "Пик Кумбель", coordinate: CLLocationCoordinate2D(latitude: 43.120154, longitude: 77.030732), timingText: "12:15 - 14:00")
            ]
        ),
        Trail(
            name: "1) Алма-Арасан - Пик Карнизный",
            targetPeakName: "Пик Карнизный 4075 м",
            difficulty: "Продвинутый",
            startTitle: "Алма-Арасан",
            startCoordinate: CLLocationCoordinate2D(latitude: 43.088841, longitude: 76.910162),
            endTitle: "Пик Карнизный",
            endCoordinate: CLLocationCoordinate2D(latitude: 43.011068, longitude: 76.947005),
            gpxFileName: "Карнизный",
            distanceKm: 16.5,
            timeBadge: "Подъем 8-12 ч"
        ),
        Trail(
            name: "2) Труба БАО - Пик Карнизный",
            targetPeakName: "Пик Карнизный 4075 м",
            difficulty: "Продвинутый",
            startTitle: "Труба на БАО",
            startCoordinate: CLLocationCoordinate2D(latitude: 43.083526, longitude: 76.976814),
            endTitle: "Пик Карнизный",
            endCoordinate: CLLocationCoordinate2D(latitude: 43.011068, longitude: 76.947005),
            gpxFileName: "карнизпик",
            distanceKm: 16.1,
            timeBadge: "Подъем 7-11 ч"
        ),
        Trail(
            name: "3) Туран-Турист-Карнизный",
            targetPeakName: "Пик Карнизный 4075 м",
            difficulty: "Продвинутый",
            startTitle: "Труба на БАО",
            startCoordinate: CLLocationCoordinate2D(latitude: 43.083526, longitude: 76.976814),
            endTitle: "Пик Карнизный",
            endCoordinate: CLLocationCoordinate2D(latitude: 43.011068, longitude: 76.947005),
            gpxFileName: "ттк14",
            distanceKm: 14.1,
            timeBadge: "Подъем 10-11 ч"
        ),
        Trail(
            name: "Пик Талгар (восхождение)",
            targetPeakName: "Пик Талгар 5017 м",
            difficulty: "Продвинутый",
            startTitle: "Талгарский перевал",
            startCoordinate: CLLocationCoordinate2D(latitude: 43.115118, longitude: 77.112548),
            endTitle: "Пик Талгар",
            endCoordinate: CLLocationCoordinate2D(latitude: 43.118816, longitude: 77.340278),
            gpxFileName: "пик_талгар",
            distanceKm: 52.3,
            timeBadge: "Восхождение от 7 дней",
            routeDescription: """
            Пик Талгар — высшая точка Заилийского Алатау (около 4 979-5017 м по разным данным) и самая заметная вершина на горизонте Алматы. Массив стоит в верховьях долин Левого и Правого Талгара на территории Алматинского государственного природного заповедника, поэтому для посещения района требуется разрешение, а маршрут стоит планировать заранее.

            Это не пеший маршрут выходного дня, а полноценное восхождение: подходы занимают несколько дней по долине Левого Талгара через морены и ледники, классический путь на вершину - снежно-ледовый, категории 3А, с выходом по леднику и гребню.

            Лучшее время — июль и август. Нужны опыт передвижения по льду в связках, кошки, ледоруб и запас дней на непогоду и акклиматизацию: перепад высот от подходов до вершины около трёх километров.
            """,
            baseCampCoordinate: CLLocationCoordinate2D(latitude: 43.085644, longitude: 77.289868)
        ),
        Trail(
            name: " SDT 5 th floor",
            targetPeakName: "5 этаж нархоза хj",
            difficulty: "beginner",
            startTitle: "undefined",
            startCoordinate: CLLocationCoordinate2D(latitude: 43.214486, longitude: 77.871342),
            endTitle: "Пик Карнизный",
            endCoordinate: CLLocationCoordinate2D(latitude: 43.214486, longitude: 77.871342),
            gpxFileName: "test",
            distanceKm: 0.02,
            timeBadge: "Подъем 3 minutes"
        )

    ]
}
