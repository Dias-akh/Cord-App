import Foundation
import CoreLocation
struct Trail: Identifiable {
    let id = UUID()

    let name: String                       // Название маршрута для карточки, напр. "Медео — Пик Фурманова"
    let targetPeakName: String             // Имя Peak.name, по тапу на который открывается этот маршрут

    let startTitle: String                 // Подпись точки А
    let startCoordinate: CLLocationCoordinate2D
    let endTitle: String                   // Подпись точки Б
    let endCoordinate: CLLocationCoordinate2D

    let coordinates: [CLLocationCoordinate2D] // Полная линия маршрута (точка А ... точка Б)

    let distanceKm: Double                 // Дистанция для карточки, км
    let durationText: String               // "2 ч 20 мин" — как в референсе

    // Готовая полилиния для этого маршрута.
    // Если coordinates не задан вручную — используется прямая линия start->end.
    var lineCoordinates: [CLLocationCoordinate2D] {
        coordinates.isEmpty ? [startCoordinate, endCoordinate] : coordinates
    }
}

