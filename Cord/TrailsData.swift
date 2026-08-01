import Foundation
import CoreLocation


enum TrailsData {
    static let all: [Trail] = [
        Trail(
            name: "Медео - Пик Фурманова",
            targetPeakName: "Гора Фурманова 3053м",
            startTitle: "Медео",
            startCoordinate: CLLocationCoordinate2D(latitude: 43.159722, longitude: 77.058056),
            endTitle: "Пик Фурманова",
            endCoordinate: CLLocationCoordinate2D(latitude: 43.149454, longitude: 77.116492),
            gpxFileName: "Furmanov",
            distanceKm: 5.4,
            durationText: "Подъем 5-6 часов (В среднем темпе)"
        ),
        Trail(
            name: "Аюсай - БАО",
            targetPeakName: "Большое Алматинское Озеро",
            startTitle: " Аюсай",
            startCoordinate: CLLocationCoordinate2D(latitude: 43.101481, longitude: 76.944975),
            endTitle: "Скамейка возле БАО",
            endCoordinate: CLLocationCoordinate2D(latitude: 43.056534, longitude: 76.980349),
            gpxFileName: "бао",
            distanceKm: 7.5,
            durationText: "2-3 часа (В среднем темпе)"
        ),
        Trail(
            name: "Шлагбаум - БАП",
            targetPeakName: "Большой Алматинский Пик 3681 м",
            startTitle: "Шлагбаум",
            startCoordinate: CLLocationCoordinate2D(latitude: 43.074346, longitude: 76.988581),
            endTitle: "БАО_фр",
            endCoordinate: CLLocationCoordinate2D(latitude: 43.055289, longitude: 76.933592),
            gpxFileName: "БАП",
            distanceKm: 12,
            durationText: "Подъем 6-8 часов (В среднем темпе)"
        ),Trail(
            name: "Медео - Пик Букреева",
            targetPeakName: "Пик Букреева 3010 м",
            startTitle: "Медео",
            startCoordinate: CLLocationCoordinate2D(latitude: 43.166619, longitude: 77.134807),
            endTitle: "Пик Букреева",
            endCoordinate: CLLocationCoordinate2D(latitude: 43.159895, longitude: 77.058176),
            gpxFileName: "букреева",
            distanceKm: 9.1,
            durationText: "Подъем 6-7 часов (В среднем темпе)"
        ),Trail(
            name: "Кок Жайлау",
            targetPeakName: "Кок Жайлау 2250 м",
            startTitle: "Акбулак(Остановка)",
            startCoordinate: CLLocationCoordinate2D(latitude: 43.162023, longitude: 77.040937),
            endTitle: "Кок Жайлау",
            endCoordinate: CLLocationCoordinate2D(latitude: 43.140435, longitude: 77.000769),
            gpxFileName: "как_жайлау",
            distanceKm: 3.8,
            durationText: "Подъем 2-3 часа (В среднем темпе)"
        ),Trail(
            name: "Медео - Пик Панорама",
            targetPeakName: "Пик Панорама 3260 м",
            startTitle: "Медео",
            startCoordinate: CLLocationCoordinate2D(latitude: 43.159904, longitude: 77.058098),
            endTitle: "Пик Панорама",
            endCoordinate: CLLocationCoordinate2D(latitude: 43.142874, longitude: 77.116703),
            gpxFileName: "Panorama",
            distanceKm: 9,
            durationText: "Подъем 5 часов (В среднем темпе)"
        ),Trail(
            name: "Малая Алматинская кругосветка (Пик Башута по пути)",
            targetPeakName: "Пик Башута 3355 м",
            startTitle: "Медео",
            startCoordinate: CLLocationCoordinate2D(latitude: 43.159858, longitude: 77.058196),
            endTitle: "Пик Чимбулачка",
            endCoordinate: CLLocationCoordinate2D(latitude: 43.113268, longitude: 77.110987),
            gpxFileName: "МАК",
            distanceKm: 13,
            durationText: "Путь от 8 часов (В среднем темпе)"
        ),Trail(
            name: "Малая Алматинская кругосветка (Пик Чимбулачка по пути)",
            targetPeakName: "Пик Чимбулачка 3450 м м",
            startTitle: "Медео",
            startCoordinate: CLLocationCoordinate2D(latitude: 43.159858, longitude: 77.058196),
            endTitle: "Пик Чимбулачка",
            endCoordinate: CLLocationCoordinate2D(latitude: 43.113268, longitude: 77.110987),
            gpxFileName: "МАК",
            distanceKm: 13,
            durationText: "Путь от 8 часов (В среднем темпе)"
        ),Trail(
            name: "Пик Титова",
            targetPeakName: "Пик Титова 3871 м",
            startTitle: "Шымбулак",
            startCoordinate: CLLocationCoordinate2D(latitude: 43.127839, longitude: 77.079961),
            endTitle: "Пик Титова",
            endCoordinate: CLLocationCoordinate2D(latitude: 43.074808, longitude: 77.04854),
            gpxFileName: "пик_титова",
            distanceKm: 11,
            durationText: "Подъем 6-8 часов (В среднем темпе)"
        ),Trail(
            name: "Алма-Арасан - Пик Карнизный",
            targetPeakName: "Пик Карнизный 4075 м",
            startTitle: "Алма-Арасан",
            startCoordinate: CLLocationCoordinate2D(latitude: 43.088841, longitude: 76.910162),
            endTitle: "Пик Карнизный",
            endCoordinate: CLLocationCoordinate2D(latitude: 43.011068, longitude: 76.947005),
            gpxFileName: "Карнизный",
            distanceKm: 16.5,
            durationText: "Подъем 9 часов (Весь маршрут может занять до 17-18 часов)"
        )


    ]
}
