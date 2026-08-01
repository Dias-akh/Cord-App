import Foundation
import CoreLocation
struct Trail: Identifiable {
    let id = UUID()

    let name: String
    let targetPeakName: String

    let startTitle: String                 // Подпись точки А
    let startCoordinate: CLLocationCoordinate2D
    let endTitle: String                   // Подпись точки Б
    let endCoordinate: CLLocationCoordinate2D
    let gpxFileName: String?


    let coordinates: [CLLocationCoordinate2D]

    let distanceKm: Double
    let durationText: String
    
    let routeDescription: String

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
        routeDescription: String = ""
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
