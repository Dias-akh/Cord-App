import SwiftUI
import MapKit
import CoreLocation

// Вспомогательный модификатор для создания неонового свечения (Glow) вокруг поиска
struct NeonGlowModifier: ViewModifier {
    func body(content: Content) -> some View {
        content
            .shadow(color: Color(red: 0.2, green: 0.8, blue: 0.5).opacity(0.5), radius: 8, x: 0, y: 0)
            .shadow(color: Color(red: 0.2, green: 0.8, blue: 0.5).opacity(0.3), radius: 2, x: 0, y: 0)
    }
}

extension View {
    func neonGlowStyle() -> some View {
        self.modifier(NeonGlowModifier())
    }
}

// Легковесный менеджер для жесткого вызова окна запроса геопозиции на реальном iPhone
class SimpleLocationDelegate: NSObject, CLLocationManagerDelegate {
    static let shared = SimpleLocationDelegate()
    private let manager = CLLocationManager()
    
    func requestPermission() {
        manager.delegate = self
        manager.requestWhenInUseAuthorization()
    }
}

struct MainMapView: View {
    // Текущий регион карты (по умолчанию Алматы). Сюда будут сохраняться сдвиги пальцами
    @State private var region = MKCoordinateRegion(
        center: CLLocationCoordinate2D(latitude: 43.2389, longitude: 76.8897),
        span: MKCoordinateSpan(latitudeDelta: 0.05, longitudeDelta: 0.05)
    )
    
    // Позиция камеры, связанная с регионом карты
    @State private var position: MapCameraPosition = .userLocation(
        fallback: .region(
            MKCoordinateRegion(
                center: CLLocationCoordinate2D(latitude: 43.2389, longitude: 76.8897),
                span: MKCoordinateSpan(latitudeDelta: 0.05, longitudeDelta: 0.05)
            )
        )
    )
    
    @State private var searchText = ""
    
    var body: some View {
        ZStack {
            
            // СЛОЙ 1: Интерактивная карта (УБРАНЫ ВСЕ СИСТЕМНЫЕ ЭЛЕМЕНТЫ APPLE)
            Map(position: $position, bounds: nil, interactionModes: .all, scope: nil) {
                UserAnnotation() // Рисует синюю точку GPS
            }
            .mapControls {
                // Оставляем пустым, чтобы полностью отключить системные иконки, кнопки и крутилки Apple сверху справа
            }
            .onMapCameraChange { context in
                // Запоминаем, куда пользователь сдвинул карту пальцами
                self.region = context.region
            }
            .ignoresSafeArea()
            .onAppear {
                // Принудительно заставляем iOS запросить геопозицию при открытии экрана
                SimpleLocationDelegate.shared.requestPermission()
            }
            
            // СЛОЙ 2: Поисковая строка "Liquid Glass" сверху
            VStack {
                HStack(spacing: 12) {
                    Image(systemName: "magnifyingglass")
                        .foregroundColor(Color.white.opacity(0.7))
                        .font(.system(size: 18, weight: .medium))
                    
                    TextField("Куда вы хотите пойти в этот раз?", text: $searchText)
                        .foregroundColor(.white)
                        .font(.system(size: 16))
                        .accentColor(Color(red: 0.2, green: 0.8, blue: 0.5))
                }
                .padding(.vertical, 14)
                .padding(.horizontal, 16)
                .background {
                    RoundedRectangle(cornerRadius: 14)
                        .fill(Color.black.opacity(0.65))
                }
                .background {
                    RoundedRectangle(cornerRadius: 14)
                        .stroke(
                            LinearGradient(
                                colors: [
                                    Color(red: 0.2, green: 0.8, blue: 0.5).opacity(0.8),
                                    Color.white.opacity(0.15)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 1.2
                        )
                }
                .neonGlowStyle()
                .padding(.horizontal, 16)
                .padding(.top, 12)
                
                Spacer()
            }
            
            // СЛОЙ 3: Блок ПЛЮС и МИНУС (Справа по центру)
            HStack {
                Spacer()
                VStack(spacing: 10) {
                    // Кнопка Приблизить (+)
                    Button(action: { zoomMap(by: 0.5) }) {
                        Image(systemName: "plus")
                            .font(.system(size: 20, weight: .bold))
                            .foregroundColor(.white)
                            .frame(width: 50, height: 50)
                            .background(Color(red: 0.15, green: 0.15, blue: 0.15).opacity(0.9))
                            .clipShape(Circle())
                            .overlay(Circle().stroke(Color.white.opacity(0.1), lineWidth: 1))
                    }
                    
                    // Кнопка Отдалить (-)
                    Button(action: { zoomMap(by: 2.0) }) {
                        Image(systemName: "minus")
                            .font(.system(size: 20, weight: .bold))
                            .foregroundColor(.white)
                            .frame(width: 50, height: 50)
                            .background(Color(red: 0.15, green: 0.15, blue: 0.15).opacity(0.9))
                            .clipShape(Circle())
                            .overlay(Circle().stroke(Color.white.opacity(0.1), lineWidth: 1))
                    }
                }
                .padding(.trailing, 16)
                .padding(.top, 60)
            }
            
            // СЛОЙ 4: Нижние кнопки (Слева и Справа над таб-баром)
            VStack {
                Spacer()
                
                HStack {
                    // КНОПКА СЛЕВА СНИЗУ: Возврат камеры на дефолтную панораму Алматы
                    Button(action: {
                        let defaultRegion = MKCoordinateRegion(
                            center: CLLocationCoordinate2D(latitude: 43.2389, longitude: 76.8897),
                            span: MKCoordinateSpan(latitudeDelta: 0.05, longitudeDelta: 0.05)
                        )
                        withAnimation {
                            position = .region(defaultRegion)
                        }
                    }) {
                        Image(systemName: "target")
                            .font(.system(size: 20, weight: .medium))
                            .foregroundColor(.white)
                            .frame(width: 50, height: 50)
                            .background(Color(red: 0.15, green: 0.15, blue: 0.15).opacity(0.9))
                            .clipShape(Circle())
                            .overlay(Circle().stroke(Color.white.opacity(0.1), lineWidth: 1))
                    }
                    .padding(.leading, 16)
                    
                    Spacer()
                    
                    // КНОПКА СПРАВА СНИЗУ: Центрирование на текущей геопозиции пользователя
                    Button(action: {
                        withAnimation {
                            position = .userLocation(fallback: .automatic)
                        }
                    }) {
                        Image(systemName: "location.fill")
                            .font(.system(size: 18))
                            .foregroundColor(Color(red: 0.2, green: 0.8, blue: 0.5))
                            .frame(width: 50, height: 50)
                            .background(Color(red: 0.15, green: 0.15, blue: 0.15).opacity(0.9))
                            .clipShape(Circle())
                            .overlay(Circle().stroke(Color.white.opacity(0.1), lineWidth: 1))
                    }
                    .padding(.trailing, 16)
                }
                .padding(.bottom, 20)
            }
        }
    }
    
    // Функция плавного зума
    private func zoomMap(by factor: Double) {
        let newLatitudeDelta = max(0.002, min(region.span.latitudeDelta * factor, 10.0))
        let newLongitudeDelta = max(0.002, min(region.span.longitudeDelta * factor, 10.0))
        
        let newRegion = MKCoordinateRegion(
            center: region.center,
            span: MKCoordinateSpan(latitudeDelta: newLatitudeDelta, longitudeDelta: newLongitudeDelta)
        )
        
        withAnimation {
            position = .region(newRegion)
        }
    }
}

#Preview {
    MainMapView()
}
