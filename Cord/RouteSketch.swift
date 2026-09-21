import SwiftUI
import CoreLocation

enum RouteSketch {
    static func normalizedPoints(from coordinates: [CLLocationCoordinate2D]) -> [CGPoint] {
        guard coordinates.count >= 2 else { return [] }

        let refLat = coordinates[coordinates.count / 2].latitude
        let lonScale = cos(refLat * .pi / 180)

        let projected = coordinates.map { coord in
            CGPoint(x: coord.longitude * lonScale, y: coord.latitude)
        }

        let minX = projected.map(\.x).min() ?? 0
        let maxX = projected.map(\.x).max() ?? 1
        let minY = projected.map(\.y).min() ?? 0
        let maxY = projected.map(\.y).max() ?? 1

       
        let scale = max(maxX - minX, maxY - minY, 0.000001)

        return projected.map { point in
            CGPoint(
                x: (point.x - minX) / scale,
                y: 1 - (point.y - minY) / scale
            )
        }
    }
}

struct RoutePathShape: Shape {
    let points: [CGPoint]

    func path(in rect: CGRect) -> Path {
        var path = Path()
        guard let first = points.first else { return path }
        path.move(to: CGPoint(x: rect.minX + first.x * rect.width, y: rect.minY + first.y * rect.height))
        for point in points.dropFirst() {
            path.addLine(to: CGPoint(x: rect.minX + point.x * rect.width, y: rect.minY + point.y * rect.height))
        }
        return path
    }
}
