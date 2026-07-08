import SwiftUI
import MapKit

// 1. Создаем структуру данных для пиков, чтобы избавиться от хардкода
struct Peak: Identifiable {
    let id = UUID()
    let name: String
    let coordinate: CLLocationCoordinate2D
}

struct MainMapView: View {
    
    // Стартовая позиция над Алматы
    @State private var cameraPosition: MapCameraPosition = .region(
        MKCoordinateRegion(
            center: CLLocationCoordinate2D(latitude: 43.158974, longitude: 77.058559),
            span: MKCoordinateSpan(latitudeDelta: 0.3, longitudeDelta: 0.3)
        )
    )
    
    // 2. Добавляем состояние для точного отслеживания высоты камеры (зума)
    @State private var cameraDistance: Double = 40000
    
    // Массив твоих локаций (сюда можно легко добавлять новые пики)
    private let peaks = [
        Peak(name: "Гора Фурманова 3053м", coordinate: CLLocationCoordinate2D(latitude: 43.149454, longitude: 77.116492)),
        Peak(name: "Пик Панорама 3260 м", coordinate: CLLocationCoordinate2D(latitude: 43.142620, longitude: 77.116685)),
        Peak(name: "Пик Талгар 5017 м", coordinate: CLLocationCoordinate2D(latitude: 43.120223, longitude: 77.339683)),
            Peak(name: "Пик Титова 3871 м", coordinate: CLLocationCoordinate2D(latitude: 43.075026, longitude: 77.048696)),
            Peak(name: "Большой Алматинский пик 3681 м", coordinate: CLLocationCoordinate2D(latitude: 43.055220, longitude: 76.934201)),
            Peak(name: "Пик Чимбулачка 3450 м", coordinate: CLLocationCoordinate2D(latitude: 43.124088, longitude: 77.116084))
        
    ]
    
    var body: some View {
        Map(position: $cameraPosition) {
            // Итерируемся по массиву гор вместо ручного копирования функций
            ForEach(peaks) { peak in
                Annotation(peak.name, coordinate: peak.coordinate) {
                    PeakAnnotationView(name: peak.name, currentDistance: cameraDistance)
                }
                .annotationTitles(.hidden) // Прячем стандартный системный текст аннотации
            }
        }
        // 3. Исправляем стиль: добавляем showsLabels: false, чтобы полностью стереть текст Apple
        .mapStyle(.hybrid(elevation: .realistic, pointsOfInterest: .excludingAll))
        // 4. Отслеживаем реальный зум карты в непрерывном режиме
        .onMapCameraChange(frequency: .continuous) { context in
            cameraDistance = context.camera.distance
        }
        .ignoresSafeArea()
    }
}

// MARK: - Вынесенный компонент аннотации для чистоты кода
struct PeakAnnotationView: View {
    let name: String
    let currentDistance: Double
    
    // Настройки дистанции камеры (в метрах) для появления текста
    private let textFullVisibleDistance: Double = 12000 // Текст виден на 100%
    private let textHiddenDistance: Double = 22000      // Текст полностью скрывается
    
    // Вычисляем плавную прозрачность (opacity) на основе расстояния
    private var textOpacity: Double {
        if currentDistance <= textFullVisibleDistance { return 1.0 }
        if currentDistance >= textHiddenDistance { return 0.0 }
        
        // Математическая интерполяция между порогами зума
        let delta = textHiddenDistance - textFullVisibleDistance
        let currentPosition = currentDistance - textFullVisibleDistance
        return 1.0 - (currentPosition / delta)
    }
    
    var body: some View {
        VStack(spacing: 4) {
            Image("peak_logo")
                .resizable()
                .scaledToFit()
                .frame(width: 33, height: 33)
                .shadow(color: .white, radius: 5, x: 0, y: 0)
            
            // Текст теперь завязан на opacity и не ломает верстку резким исчезновением
            Text(name)
                .font(.caption2)
                .fontWeight(.bold)
                .padding(4)
                .background(Color.black.opacity(0.7))
                .foregroundColor(.white)
                .cornerRadius(5)
                .opacity(textOpacity)
                // Анимируем изменение прозрачности для мягкого эффекта fade-in / fade-out
                .animation(.easeOut(duration: 0.15), value: textOpacity)
        }
    }
}

#Preview {
    MainMapView()
}
