import Foundation
import CoreLocation

struct TrailTimingPoint: Identifiable, Equatable {
    let id: String              // стабильный id для хранения (например "1", "spring", и т.п.)
    let title: String           // подпись точки, например "Родник"
    let coordinate: CLLocationCoordinate2D
    let timingText: String

    static func == (lhs: TrailTimingPoint, rhs: TrailTimingPoint) -> Bool {
        lhs.id == rhs.id
    }
}

struct Trail: Identifiable {
    let id = UUID()

    let name: String
    let targetPeakName: String

    let startTitle: String
    let startCoordinate: CLLocationCoordinate2D
    let endTitle: String
    let endCoordinate: CLLocationCoordinate2D
    let gpxFileName: String?

    let coordinates: [CLLocationCoordinate2D]

    let distanceKm: Double
    let durationText: String

    let routeDescription: String
    let timingPoints: [TrailTimingPoint]
    

    init(
        name: String,
        targetPeakName: String,
        startTitle: String,
        startCoordinate: CLLocationCoordinate2D,
        endTitle: String,
        endCoordinate: CLLocationCoordinate2D,
        gpxFileName: String? = nil,
        coordinates: [CLLocationCoordinate2D] = [],
        distanceKm: Double,
        durationText: String,
        routeDescription: String = "",
        timingPoints: [TrailTimingPoint] = []
    ) {
        self.name = name
        self.targetPeakName = targetPeakName
        self.startTitle = startTitle
        self.startCoordinate = startCoordinate
        self.endTitle = endTitle
        self.endCoordinate = endCoordinate
        self.gpxFileName = gpxFileName
        self.coordinates = coordinates
        self.distanceKm = distanceKm
        self.durationText = durationText
        self.routeDescription = routeDescription
        self.timingPoints = timingPoints
    }

    var lineCoordinates: [CLLocationCoordinate2D] {
        if let gpxFileName {
            let fromGPX = GPXLoader.loadCoordinates(fileName: gpxFileName)
            if !fromGPX.isEmpty {
                return fromGPX
            }
        }
        return coordinates.isEmpty ? [startCoordinate, endCoordinate] : coordinates
    }
}
