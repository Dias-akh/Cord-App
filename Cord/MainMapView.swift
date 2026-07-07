import SwiftUI
import CoreLocation

struct MainMapView: View {
    // Твой массив гор (модульный, сюда добавляешь новые пики)
    let myPeaks = [
        MountainPeak(name: "Эверест", elevation: 8848, coordinate: CLLocationCoordinate2D(latitude: 27.9881, longitude: 86.9250)),
        MountainPeak(name: "Монблан", elevation: 4809, coordinate: CLLocationCoordinate2D(latitude: 45.8326, longitude: 6.8652))
    ]
    
    var body: some View {
        // Вызываем нашу кастомную карту Mapbox и передаем ей горы
        MapboxMapView(peaks: myPeaks, minZoomForMarkers: 10.0)
            // Игнорируем только верх (edges: .top), чтобы карта красиво заходила под статус-бар,
            // но снизу оставалось место для твоего таб-бара.
            .ignoresSafeArea(edges: .top)
    }
}

#Preview {
    MainMapView()
}
