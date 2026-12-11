import SwiftUI
import MapKit
import CoreLocation

struct Landmark: Identifiable {
    let id = UUID()
    let name: String
    let coordinate: CLLocationCoordinate2D
    let kind: LandmarkKind
}

enum LandmarkKind {
    case rink
    case viewpoint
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
        case .rink: return Color(red: 0.35, green: 0.65, blue: 0.95)
        case .viewpoint: return Color(red: 0.2, green: 0.8, blue: 0.5)
        case .generic: return Color(red: 0.35, green: 0.65, blue: 0.95)
        }
    }
}

extension Landmark {
    var localizedName: String {
        let key = "landmark.\(name)"
        let translated = L10n.t(key)
        return (translated == key || translated.isEmpty) ? name : translated
    }
}



enum LandmarksData {
    static let all: [Landmark] = [
        Landmark(
            name: "Медеу",
            coordinate: CLLocationCoordinate2D(latitude: 43.157447, longitude: 77.059042),
            kind: .rink
        ),
        Landmark(name: "Аюсай - 1", coordinate: CLLocationCoordinate2D(latitude: 43.096044, longitude: 76.943994), kind: .rink),
        Landmark(name: "Эдельвейс", coordinate: CLLocationCoordinate2D(latitude: 43.083231, longitude: 76.974228), kind: .generic),
        Landmark(name: "Урочище Алма-Арасан", coordinate: CLLocationCoordinate2D(latitude: 43.086389, longitude: 76.906944), kind: .generic),
        Landmark(name: "Шымбулак", coordinate: CLLocationCoordinate2D(latitude: 43.128550, longitude: 77.079881), kind: .generic),
        Landmark(name: "Мемориал Погибшим", coordinate: CLLocationCoordinate2D(latitude: 43.107592, longitude: 77.075167), kind: .generic),
        Landmark(name: "Конец Асфальтированной Дороги", coordinate: CLLocationCoordinate2D(latitude: 43.116314, longitude: 77.076778), kind: .generic),
        Landmark(name: "Пионер", coordinate: CLLocationCoordinate2D(latitude: 43.193506, longitude: 77.129942), kind: .generic)

    ]
}

// MARK: Cable Car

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
                CableCarStation(name: "Медеу - Шымбулак", coordinate: CLLocationCoordinate2D(latitude: 43.162850, longitude: 77.051453)),
                CableCarStation(name: "Шымбулак", coordinate: CLLocationCoordinate2D(latitude: 43.128100, longitude: 77.080661)),
                CableCarStation(name: "Шымбулак - Комби-2", coordinate: CLLocationCoordinate2D(latitude: 43.127803, longitude: 77.081125)),
                CableCarStation(name: "Промежуточная", coordinate: CLLocationCoordinate2D(latitude: 43.119122, longitude: 77.099894)),
                CableCarStation(name: "Комби-2", coordinate: CLLocationCoordinate2D(latitude: 43.113192, longitude: 77.110917))
                
            ]
        )
    ]
}

// MARK: - Base Camp Annotation View

/// Пин автоматически определённого базового лагеря (конец троп перед выходом к вершине).
struct BaseCampAnnotationView: View {
    let name: String
    private let tint = Color(red: 0.85, green: 0.5, blue: 0.2)

    var body: some View {
        VStack(spacing: 3) {
            ZStack {
                Circle()
                    .fill(Color.white)
                    .frame(width: 26, height: 26)
                    .shadow(color: .black.opacity(0.35), radius: 3, x: 0, y: 1)
                Image(systemName: "tent.fill")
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

// MARK: - Landmark Annotation View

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
        HStack(spacing: 3) {
            Image(systemName: landmark.kind.systemImage)
                .font(.system(size: 9, weight: .bold))
            Text(landmark.localizedName)
                .font(.system(size: 9, weight: .bold))
                .lineLimit(1)
        }
        .foregroundColor(.white)
        .padding(.horizontal, 6)
        .padding(.vertical, 3)
        .background(
            Capsule()
                .fill(landmark.kind.accentColor.opacity(0.85))
                .overlay(Capsule().stroke(Color.white.opacity(0.5), lineWidth: 0.75))
        )
        .shadow(color: .black.opacity(0.4), radius: 2, x: 0, y: 1)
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

// MARK: - Cable Car Line Overlay

struct CableCarMapContent: MapContent {
    let lines: [CableCarLine]

    var body: some MapContent {
        ForEach(lines) { line in
            MapPolyline(coordinates: line.lineCoordinates)
                .stroke(Color.white.opacity(0.5), style: StrokeStyle(lineWidth: 5, lineCap: .round))

        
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
