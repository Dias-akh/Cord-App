import SwiftUI
import MapKit
import CoreLocation

// MARK: Landmark Model

struct Landmark: Identifiable {
    let id = UUID()
    let name: String
    let coordinate: CLLocationCoordinate2D
    let kind: LandmarkKind
}

enum LandmarkKind {
    case rink          // каток / стадион
    case viewpoint      // смотровая
    case generic

    var systemImage: String {
        switch self {
        case .rink: return "figure.skating"
        case .viewpoint: return "binoculars.fill"
        case .generic: return "mappin.circle.fill"
        }
    }

    
    var accentColor: Color {
        switch self {
        case .rink: return Color(red: 0.35, green: 0.65, blue: 0.95)   // голубой — лёд
        case .viewpoint: return Color(red: 0.2, green: 0.8, blue: 0.5) // ваш зелёный акцент
        case .generic: return .white
        }
    }
}

extension Landmark {
    var localizedName: String {
        // Подключите к вашей L10n-системе так же, как Peak.localizedName
        L10n.t("landmark.\(name)") ?? name
    }
}

// MARK: Landmarks Data

enum LandmarksData {
    static let all: [Landmark] = [
        Landmark(
            name: "Медеу",
            coordinate: CLLocationCoordinate2D(latitude: 43.164938, longitude: 77.084638),
            kind: .rink
        )
        // добавляйте сюда новые точки — Кок-Тобе, Чимбулак-плато и т.д.
    ]
}

// MARK: Cable Car Model

struct CableCarStation: Identifiable {
    let id = UUID()
    let name: String
    let coordinate: CLLocationCoordinate2D
}

struct CableCarLine: Identifiable {
    let id = UUID()
    let name: String
    let stations: [CableCarStation]

    var lineCoordinates: [CLLocationCoordinate2D] {
        stations.map(\.coordinate)
    }
}

enum CableCarsData {
    
    static let all: [CableCarLine] = [
        CableCarLine(
            name: "Медеу — Шымбулак",
            stations: [
                CableCarStation(name: "Медеу", coordinate: CLLocationCoordinate2D(latitude: 43.164938, longitude: 77.084638)),
                CableCarStation(name: "Промежуточная", coordinate: CLLocationCoordinate2D(latitude: 43.1428, longitude: 77.1035)),
                CableCarStation(name: "Шымбулак - Комби-2", coordinate: CLLocationCoordinate2D(latitude: 43.127803, longitude: 77.081125)),
                CableCarStation(name: "Промежуточная", coordinate: CLLocationCoordinate2D(latitude: 43.119142, longitude: 77.100011)),
                CableCarStation(name: "Комби-2", coordinate: CLLocationCoordinate2D(latitude: 43.113192, longitude: 77.110917))
                
            ]
        )
    ]
}

// MARK: - Landmark Annotation View

/// Читаемая подпись на любом фоне hybrid-карты: капсула с полупрозрачной
/// заливкой + тонкая белая обводка, вместо нативного чёрного title MapKit.
struct LandmarkAnnotationView: View {
    let landmark: Landmark
    let currentDistance: Double

    private let fullVisibleDistance: Double = 60000
    private let hiddenDistance: Double = 110000

    private var opacityForDistance: Double {
        if currentDistance <= fullVisibleDistance { return 1.0 }
        if currentDistance >= hiddenDistance { return 0.0 }
        let delta = hiddenDistance - fullVisibleDistance
        return 1.0 - ((currentDistance - fullVisibleDistance) / delta)
    }

    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: landmark.kind.systemImage)
                .font(.system(size: 12, weight: .bold))
            Text(landmark.localizedName)
                .font(.system(size: 12, weight: .bold))
                .lineLimit(1)
        }
        .foregroundColor(.white)
        .padding(.horizontal, 9)
        .padding(.vertical, 5)
        .background(
            Capsule()
                .fill(landmark.kind.accentColor.opacity(0.85))
                .overlay(Capsule().stroke(Color.white.opacity(0.5), lineWidth: 1))
        )
        .shadow(color: .black.opacity(0.4), radius: 3, x: 0, y: 1)
        .opacity(opacityForDistance)
        .animation(.easeOut(duration: 0.2), value: opacityForDistance)
    }
}

// MARK: - Cable Car Station View

struct CableCarStationView: View {
    let name: String
    private let tint = Color(red: 0.55, green: 0.55, blue: 0.6)

    var body: some View {
        VStack(spacing: 3) {
            ZStack {
                Circle()
                    .fill(Color.white)
                    .frame(width: 26, height: 26)
                    .shadow(color: .black.opacity(0.35), radius: 3, x: 0, y: 1)
                Image(systemName: "tram.fill")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundColor(tint)
            }
            Text(name)
                .font(.system(size: 10, weight: .bold))
                .foregroundColor(.white)
                .padding(.horizontal, 5)
                .padding(.vertical, 2)
                .background(Color.black.opacity(0.7))
                .cornerRadius(4)
        }
    }
}

// MARK: - Cable Car Line Overlay (для использования внутри Map { ... })

/// Отдельный @MapContentBuilder, чтобы не захламлять body в MainMapView.
/// Использование: внутри Map { ... } вызовите CableCarMapContent(lines: CableCarsData.all)
struct CableCarMapContent: MapContent {
    let lines: [CableCarLine]

    var body: some MapContent {
        ForEach(lines) { line in
            // Толстая полупрозрачная белая "подложка" троса
            MapPolyline(coordinates: line.lineCoordinates)
                .stroke(Color.white.opacity(0.5), style: StrokeStyle(lineWidth: 5, lineCap: .round))

            // Серый пунктир поверх — читается как трос, а не как маршрут
            MapPolyline(coordinates: line.lineCoordinates)
                .stroke(
                    Color(red: 0.55, green: 0.55, blue: 0.6),
                    style: StrokeStyle(lineWidth: 2, lineCap: .round, dash: [1, 9])
                )

            ForEach(line.stations) { station in
                Annotation(station.name, coordinate: station.coordinate) {
                    CableCarStationView(name: station.name)
                }
                .annotationTitles(.hidden)
            }
        }
    }
}
