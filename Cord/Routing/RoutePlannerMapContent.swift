import SwiftUI
import MapKit
import CordRouting

/// Слой карты вкладки «Маршруты»: линия маршрута, пунктир привязки к тропе и маркеры полей.
/// Получает значения, а не модель: так SwiftUI видит каждое изменение и перерисовывает слой.
struct RoutePlannerMapContent: MapContent {
    let stops: [RouteStop]
    let route: Route?
    let runs: [RouteRun]
    let isRouting: Bool
    let highlightedStopID: UUID?

    var body: some MapContent {
        if let route {
            // Тёмная подложка под цветными участками — линия читается и на снегу, и на зелени.
            MapPolyline(coordinates: route.coordinates.map(\.clCoordinate))
                .stroke(CordPalette.graphite.opacity(isRouting ? 0.35 : 0.85),
                        style: StrokeStyle(lineWidth: 8, lineCap: .round, lineJoin: .round))

            ForEach(runs) { run in
                MapPolyline(coordinates: run.coordinates)
                    .stroke(run.colorClass.color.opacity(isRouting ? 0.45 : 1),
                            style: StrokeStyle(lineWidth: 5, lineCap: .round, lineJoin: .round))
            }

            // Пунктир от выбранного места до точки, где маршрут подхватил тропу.
            ForEach(Array(route.waypoints.enumerated()), id: \.offset) { _, snapped in
                if snapped.distanceM >= 5 {
                    MapPolyline(coordinates: [snapped.input.clCoordinate, snapped.snapped.clCoordinate])
                        .stroke(CordPalette.milk.opacity(0.95),
                                style: StrokeStyle(lineWidth: 2.5, lineCap: .round, dash: [2, 6]))
                }
            }
        }

        ForEach(Array(stops.enumerated()), id: \.element.id) { index, stop in
            if let point = stop.point {
                Annotation("", coordinate: point.coordinate) {
                    RouteWaypointMarker(role: WaypointRole(index: index, count: stops.count),
                                        isHighlighted: highlightedStopID == stop.id)
                }
                .annotationTitles(.hidden)
            }
        }
    }
}

/// Маркер поля маршрута на карте и в форме.
struct RouteWaypointMarker: View {
    let role: WaypointRole
    let isHighlighted: Bool

    var body: some View {
        ZStack {
            if isHighlighted {
                Circle()
                    .stroke(CordPalette.mint, lineWidth: 3)
                    .frame(width: 40, height: 40)
            }
            switch role {
            case .start:
                Circle()
                    .fill(CordPalette.mint)
                    .overlay(Circle().stroke(CordPalette.graphite, lineWidth: 2))
                    .frame(width: 28, height: 28)
                Image(systemName: "figure.hiking")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundStyle(CordPalette.graphite)
            case .via(let number):
                Circle()
                    .fill(CordPalette.milk)
                    .overlay(Circle().stroke(CordPalette.graphite, lineWidth: 2))
                    .frame(width: 24, height: 24)
                Text("\(number)")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundStyle(CordPalette.graphite)
            case .finish:
                Circle()
                    .fill(CordPalette.graphite)
                    .overlay(Circle().stroke(CordPalette.mint, lineWidth: 2.5))
                    .frame(width: 28, height: 28)
                Image(systemName: "flag.checkered")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundStyle(CordPalette.mint)
            }
        }
        .shadow(color: .black.opacity(0.4), radius: 3, x: 0, y: 1)
        .allowsHitTesting(false)
        .animation(.easeOut(duration: 0.15), value: isHighlighted)
    }
}

/// Пик на карте вкладки «Маршруты»: значок по центру координаты, подпись под ним при приближении.
/// Касания обрабатывает карта (`RoutePlanner.handleMapTap`).
struct RoutePeakMarker: View {
    let name: String
    let imageName: String
    let showsName: Bool

    var body: some View {
        CordPeakIcon(imageName: imageName)
            .overlay(alignment: .top) {
                if showsName {
                    Text(name)
                        .font(.system(size: 10, weight: .bold))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 4)
                        .padding(.vertical, 2)
                        .background(Color.black.opacity(0.7), in: RoundedRectangle(cornerRadius: 4))
                        .fixedSize()
                        .offset(y: CordPeakIcon.defaultSize(for: imageName) + 3)
                }
            }
            .allowsHitTesting(false)
    }
}

/// Места и канатки с главной карты (тот же вид, что на «Карте»). Место, выбранное в поле маршрута,
/// закрыто маркером поля и здесь не рисуется.
struct RoutePlacesMapContent: MapContent {
    let hiddenPlaceIDs: Set<String>
    let cameraDistance: Double

    var body: some MapContent {
        ForEach(LandmarksData.all) { landmark in
            if !hiddenPlaceIDs.contains("landmark:\(landmark.name)") {
                Annotation(landmark.name, coordinate: landmark.coordinate) {
                    LandmarkAnnotationView(landmark: landmark, currentDistance: cameraDistance)
                        .allowsHitTesting(false)
                }
                .annotationTitles(.hidden)
            }
        }

        ForEach(CableCarsData.all) { line in
            MapPolyline(coordinates: line.lineCoordinates)
                .stroke(Color.white.opacity(0.5), style: StrokeStyle(lineWidth: 5, lineCap: .round))
            MapPolyline(coordinates: line.lineCoordinates)
                .stroke(Color(red: 0.55, green: 0.55, blue: 0.6),
                        style: StrokeStyle(lineWidth: 2, lineCap: .round, dash: [1, 9]))

            ForEach(line.stations) { station in
                if !hiddenPlaceIDs.contains("cablecar:\(station.name)") {
                    Annotation(station.name, coordinate: station.coordinate) {
                        CableCarStationView(name: L10n.place(station.name))
                            .allowsHitTesting(false)
                    }
                    .annotationTitles(.hidden)
                }
            }
        }
    }
}

extension RoutePoint {
    var clCoordinate: CLLocationCoordinate2D { CLLocationCoordinate2D(latitude: lat, longitude: lon) }
}

extension Coordinate {
    var clCoordinate: CLLocationCoordinate2D { CLLocationCoordinate2D(latitude: lat, longitude: lon) }
}
