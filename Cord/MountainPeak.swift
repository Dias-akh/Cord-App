import Foundation
import CoreLocation

struct MountainPeak: Identifiable {
    let id = UUID()
    let name: String
    let elevation: Int
    let coordinate: CLLocationCoordinate2D
}
