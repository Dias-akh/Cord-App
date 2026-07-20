import SwiftUI
import MapKit
import Foundation
import Combine

// ==========================================
// 1. МОДЕЛИ ДАННЫХ
// ==========================================

// Уровень важности пика — определяет, насколько "живучим" он будет
// при отдалении камеры (кто кого перекрывает) и насколько крупной
// будет его иконка/подпись.
enum PeakTier: Int {
    case major = 2   // Топовые вершины — видны почти всегда, иконки крупнее
    case medium = 1  // Всё остальное: обычные пики, водопады, ледники, холмы
}

struct Peak: Identifiable {
    let id = UUID()
    let name: String
    let coordinate: CLLocationCoordinate2D
    let imageName: String
//    var imageName: String = "peak_logo" // Картинка по умолчанию
}

extension Peak {
    // Важность выводим из imageName, ничего в данных менять не нужно.
    // При желании можно переопределить вручную для конкретных пиков.
    var tier: PeakTier {
        switch imageName {
        case "elite_peak":
            return .major
        default: // peak_logo, wata, lednik, girly_peaks и т.п. — один уровень
            return .medium
        }
    }
}

struct WeatherResponse: Decodable {
    let daily: DailyWeatherData
}

struct DailyWeatherData: Decodable {
    let time: [String]
    let temperature2mMax: [Double]
    let temperature2mMin: [Double]
    let weathercode: [Int]
    
    enum CodingKeys: String, CodingKey {
        case time
        case temperature2mMax = "temperature_2m_max"
        case temperature2mMin = "temperature_2m_min"
        case weathercode
    }
}

struct DailyForecast: Identifiable {
    let id = UUID()
    let date: String
    let maxTemp: Int
    let minTemp: Int
    let icon: String
}

// ==========================================
// 2. ВЬЮ-МОДЕЛЬ ДЛЯ ПОГОДЫ (Обновлено для Swift 6)
// ==========================================

@MainActor
class WeatherManager: ObservableObject {
    @Published var forecasts: [DailyForecast] = []
    @Published var isLoading: Bool = false
    
    func fetchWeather(lat: Double, lon: Double) {
        isLoading = true
        forecasts = []
        
        let urlString = "https://api.open-meteo.com/v1/forecast?latitude=\(lat)&longitude=\(lon)&daily=temperature_2m_max,temperature_2m_min,weathercode&timezone=auto&forecast_days=4"
        
        guard let url = URL(string: urlString) else { return }
        
        Task {
            do {
                let (data, _) = try await URLSession.shared.data(from: url)
                let decodedData = try JSONDecoder().decode(WeatherResponse.self, from: data)
                self.parseWeatherData(decodedData)
                self.isLoading = false
                
            } catch {
                print("Ошибка загрузки или декодирования погоды: \(error)")
                self.isLoading = false
            }
        }
    }
    
    private func parseWeatherData(_ response: WeatherResponse) {
        var tempForecasts: [DailyForecast] = []
        let daily = response.daily
        
        for i in 0..<daily.time.count {
            let rawDate = daily.time[i]
            let formattedDate = formatDateString(rawDate)
            let maxT = Int(round(daily.temperature2mMax[i]))
            let minT = Int(round(daily.temperature2mMin[i]))
            let iconName = getWeatherIcon(code: daily.weathercode[i])
            
            let forecast = DailyForecast(date: formattedDate, maxTemp: maxT, minTemp: minT, icon: iconName)
            tempForecasts.append(forecast)
        }
        
        self.forecasts = tempForecasts
    }
    
    private func getWeatherIcon(code: Int) -> String {
        switch code {
        case 0: return "sun.max.fill"
        case 1, 2, 3: return "cloud.sun.fill"
        case 45, 48: return "cloud.fog.fill"
        case 51, 53, 55, 61, 63, 65: return "cloud.rain.fill"
        case 71, 73, 75, 85, 86: return "snowflake"
        case 95, 96, 99: return "cloud.bolt.rain.fill"
        default: return "cloud.fill"
        }
    }
    
    private func formatDateString(_ dateString: String) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        if let date = formatter.date(from: dateString) {
            formatter.dateFormat = "dd.MM"
            return formatter.string(from: date)
        }
        return dateString
    }
}

// ==========================================
// 3. ОСНОВНОЙ ЭКРАН КАРТЫ
// ==========================================

struct MainMapView: View {
    
    @State private var cameraPosition: MapCameraPosition = .region(
        MKCoordinateRegion(
            center: CLLocationCoordinate2D(latitude: 43.158974, longitude: 77.058559),
            span: MKCoordinateSpan(latitudeDelta: 0.3, longitudeDelta: 0.3)
        )
    )
    
    @State private var cameraDistance: Double = 40000
    @State private var searchText: String = ""
    @State private var isShowingResults: Bool = false
    
    @StateObject private var weatherManager = WeatherManager()
    @State private var selectedPeak: Peak? = nil
    @StateObject private var locationManager = LocationManager()
    
    private let peaks = [
        Peak(name: "Гора Фурманова 3053м", coordinate: CLLocationCoordinate2D(latitude: 43.149454, longitude: 77.116492), imageName: "peak_logo"),
        Peak(name: "Пик Панорама 3260 м", coordinate: CLLocationCoordinate2D(latitude: 43.142620, longitude: 77.116685), imageName: "peak_logo"),
        Peak(name: "Пик Талгар 5017 м", coordinate: CLLocationCoordinate2D(latitude: 43.120223, longitude: 77.339683),imageName: "elite_peak"),
        Peak(name: "Пик Титова 3871 м", coordinate: CLLocationCoordinate2D(latitude: 43.075026, longitude: 77.048696),imageName: "elite_peak"),
        Peak(name: "Большой Алматинский пик 3681 м", coordinate: CLLocationCoordinate2D(latitude: 43.055220, longitude: 76.934201),imageName: "peak_logo"),
        Peak(name: "Пик Чимбулачка 3450 м", coordinate: CLLocationCoordinate2D(latitude: 43.124088, longitude: 77.116084), imageName: "peak_logo"),
        Peak(name: "Вершина Комсомол 4376 м", coordinate: CLLocationCoordinate2D(latitude: 43.086364, longitude: 77.120247),imageName: "elite_peak"),
                Peak(name: "Вершина Актау 4626 м", coordinate: CLLocationCoordinate2D(latitude: 43.096627, longitude: 77.312765),imageName: "elite_peak"),
                Peak(name: "Вершина Металлург 4575 м", coordinate: CLLocationCoordinate2D(latitude: 43.141986, longitude: 77.366731),imageName: "elite_peak"),
                Peak(name: "Пик Молодая Гвардия 4400 м", coordinate: CLLocationCoordinate2D(latitude: 43.006828, longitude: 77.085314),imageName: "elite_peak"),
                Peak(name: "Вершина Школьник 3800 м", coordinate: CLLocationCoordinate2D(latitude: 43.102170, longitude: 77.102791),imageName: "elite_peak"),
                Peak(name: "Пик Эдельвейс 3605 м", coordinate: CLLocationCoordinate2D(latitude: 43.107469, longitude: 77.102137), imageName: "peak_logo"),
                Peak(name: "Пик Скалистый 3332 м", coordinate: CLLocationCoordinate2D(latitude: 43.051093, longitude: 77.006199), imageName: "peak_logo"),
                Peak(name: "Пик Погребецкого 4231 м", coordinate: CLLocationCoordinate2D(latitude: 43.033655, longitude: 77.072911),imageName: "elite_peak"),
                
                // --- ТУРИСТИЧЕСКАЯ ЗОНА 1 ---
                Peak(name: "Бутаковский водопад 2080 м", coordinate: CLLocationCoordinate2D(latitude: 43.172103, longitude: 77.113616), imageName: "wata"),
        Peak(name: "Гора Еловая 2330 м", coordinate: CLLocationCoordinate2D(latitude: 43.168261, longitude: 77.097995),imageName: "girly_peaks"),
        Peak(name: "Гора Мохнатка 2280 м", coordinate: CLLocationCoordinate2D(latitude: 43.149821, longitude: 77.050499),imageName: "girly_peaks"),
                Peak(name: "Гора Тыныштау 2150 м", coordinate: CLLocationCoordinate2D(latitude: 43.169113, longitude: 77.086730),imageName: "girly_peaks"),
                Peak(name: "Пик Башута 3355 м", coordinate: CLLocationCoordinate2D(latitude: 43.135770, longitude: 77.115955),imageName: "peak_logo"),
        Peak(name: "Пик Треугольник 3673 м", coordinate: CLLocationCoordinate2D(latitude: 43.020549, longitude: 77.016649),imageName: "peak_logo"),
                Peak(name: "Гора Смотровая 2350 м", coordinate: CLLocationCoordinate2D(latitude: 43.118188, longitude: 76.961237),imageName: "girly_peaks"),
                Peak(name: "Пик Кумбель 3180 м", coordinate: CLLocationCoordinate2D(latitude: 43.120154, longitude: 77.030732),imageName: "peak_logo"),
                Peak(name: "Пик Букреева 3010 м", coordinate: CLLocationCoordinate2D(latitude: 43.166713, longitude: 77.134642),imageName: "peak_logo"),
                Peak(name: "Вершина Маяковского 4208 м", coordinate: CLLocationCoordinate2D(latitude: 43.066317, longitude: 77.108231),imageName: "elite_peak"),
                Peak(name: "Пик Марьяшева 4000 м", coordinate: CLLocationCoordinate2D(latitude: 43.026173, longitude: 76.874771),imageName: "elite_peak"),
                Peak(name: "Пик Кантбастау 4570 м", coordinate: CLLocationCoordinate2D(latitude: 42.891372, longitude: 77.174664),imageName: "elite_peak"),
                Peak(name: "Вершина 25 лет Казахстана 4496 м", coordinate: CLLocationCoordinate2D(latitude: 43.072148, longitude: 77.477732),imageName: "elite_peak"),
                Peak(name: "Пик Искра 4179 м", coordinate: CLLocationCoordinate2D(latitude: 42.997303, longitude: 77.094326),imageName: "elite_peak"),
                Peak(name: "Пик Советских альпинистов 4379 м", coordinate: CLLocationCoordinate2D(latitude: 43.017513, longitude: 77.098789),imageName: "elite_peak"),
                Peak(name: "Пик СГУ 4464 м", coordinate: CLLocationCoordinate2D(latitude: 43.019113, longitude: 77.131577),imageName: "elite_peak"),
                Peak(name: "Пик Пушкина 4386 м", coordinate: CLLocationCoordinate2D(latitude: 43.023882, longitude: 77.192731),imageName: "elite_peak"),
                Peak(name: "Вершина Богатырь 4580 м", coordinate: CLLocationCoordinate2D(latitude: 43.051297, longitude: 77.230883),imageName: "elite_peak"),
                Peak(name: "Вершина Фрунзе 4450 м", coordinate: CLLocationCoordinate2D(latitude: 43.076380, longitude: 77.227793),imageName: "elite_peak"),
                Peak(name: "Пик Каменский 3674 м", coordinate: CLLocationCoordinate2D(latitude: 43.045982, longitude: 76.860094),imageName: "peak_logo"),
                Peak(name: "Пик Гигант 4250 м", coordinate: CLLocationCoordinate2D(latitude: 43.009198, longitude: 76.866403),imageName: "elite_peak"),
                Peak(name: "Вершина Три Брата 2860 м", coordinate: CLLocationCoordinate2D(latitude: 43.127831, longitude: 77.013216),imageName: "girly_peaks"),
        Peak(name: "Вершина Виктора Цоя 3781 м", coordinate: CLLocationCoordinate2D(latitude: 43.002500, longitude: 76.729167),imageName: "peak_logo"),
                
                Peak(name: "Большое Алматинское Озеро", coordinate: CLLocationCoordinate2D(latitude: 43.0561152, longitude: 76.979324),imageName: "wata"),
                Peak(name: "Ледник Туюк-Су 3450 м", coordinate: CLLocationCoordinate2D(latitude: 43.059880, longitude: 77.082247),imageName: "lednik"),
                Peak(name: "Ледник Богдановича (3374-4376)м", coordinate: CLLocationCoordinate2D(latitude: 43.089327, longitude: 77.103616),imageName: "lednik"),
                Peak(name: "Ледник Абая 3745 м", coordinate: CLLocationCoordinate2D(latitude: 43.090833, longitude: 77.099722),imageName: "lednik"),
                Peak(name: "Верхний Бутаковский Водопад", coordinate: CLLocationCoordinate2D(latitude: 43.156124, longitude: 77.120619),imageName: "wata"),
                Peak(name: "Водопад Весенний", coordinate: CLLocationCoordinate2D(latitude: 43.121929, longitude: 77.010361),imageName: "wata"),
                Peak(name: "Черный Водопад 2700 м", coordinate: CLLocationCoordinate2D(latitude: 43.105423, longitude: 77.069775),imageName: "wata"),
                Peak(name: "Водопад Шукур", coordinate: CLLocationCoordinate2D(latitude: 43.060433, longitude: 77.000419),imageName: "wata"),
                Peak(name: "Водопад Батарейка", coordinate: CLLocationCoordinate2D(latitude: 43.140245, longitude: 77.008588),imageName: "wata"),
                Peak(name: "Водопад Алатас 2011 м", coordinate: CLLocationCoordinate2D(latitude: 43.151599, longitude: 77.078184),imageName: "wata"),
                Peak(name: "Водопад Девичьи Слезы 1900 м", coordinate: CLLocationCoordinate2D(latitude: 43.082026, longitude: 77.908375),imageName: "wata"),
                Peak(name: "Водопад Медвежий 1520 м", coordinate: CLLocationCoordinate2D(latitude: 43.281239, longitude: 77.715315),imageName: "wata"),
                Peak(name: "Водопады Горельник", coordinate: CLLocationCoordinate2D(latitude: 43.120472, longitude: 77.053868),imageName: "wata"),
        Peak(name: "Водопад Хоббитов", coordinate: CLLocationCoordinate2D(latitude: 43.076451, longitude: 76.983309),imageName: "wata"),
        
                // ТУР ЗОНА 2
                Peak(name: "Кок Жайлау 2250 м", coordinate: CLLocationCoordinate2D(latitude: 43.137660, longitude: 77.000274),imageName: "girly_peaks")
    ]
    
    var filteredPeaks: [Peak] {
        if searchText.isEmpty { return [] }
        return peaks.filter { $0.name.localizedCaseInsensitiveContains(searchText) }
    }
    
    // ==========================================
    // ЛОГИКА ПРОРЕЖИВАНИЯ ПИКОВ ПРИ ОТДАЛЕНИИ
    // ==========================================
    
    // Расстояние камеры, начиная с которого показываем АБСОЛЮТНО все пики
    // (при приближении ближе этого порога — сливаний уже не будет).
    private let showAllPeaksDistance: Double = 15000
    
    // Расстояние, дальше которого показываем только самые важные (major) пики.
    private let showOnlyMajorDistance: Double = 90000
    
    // Пики, которые сейчас должны быть отрисованы на карте,
    // с учётом текущего расстояния камеры.
    private var visiblePeaks: [Peak] {
        // Близко — видно всех, скоплений не будет
        if cameraDistance <= showAllPeaksDistance {
            return peaks
        }
        
        // Радиус "конфликта" в градусах координат: растёт по мере отдаления камеры,
        // поэтому чем дальше камера — тем более крупные группы пиков схлопываются
        // в один видимый (самый важный в группе).
        let progress = min(1.0, (cameraDistance - showAllPeaksDistance) / (showOnlyMajorDistance - showAllPeaksDistance))
        let collisionRadius = 0.004 + progress * 0.05 // от ~450м до ~5.5км в приведении к градусам
        
        // Сортируем: важные пики (major) обрабатываем первыми, чтобы они
        // "забирали" территорию раньше и скрывали соседние менее важные пики.
        let sortedByPriority = peaks.sorted { lhs, rhs in
            if lhs.tier.rawValue != rhs.tier.rawValue {
                return lhs.tier.rawValue > rhs.tier.rawValue
            }
            return lhs.name < rhs.name // стабильный порядок для одинаковых уровней
        }
        
        var visible: [Peak] = []
        visible.reserveCapacity(sortedByPriority.count)
        
        for candidate in sortedByPriority {
            // На большом отдалении второстепенные пики (medium) вообще не показываем,
            // чтобы не заваливать карту мелкими водопадами/холмами.
            if cameraDistance > showOnlyMajorDistance && candidate.tier != .major {
                continue
            }
            
            let tooCloseToVisible = visible.contains { existing in
                let dLat = existing.coordinate.latitude - candidate.coordinate.latitude
                let dLon = existing.coordinate.longitude - candidate.coordinate.longitude
                // "Важные" пики защищают вокруг себя чуть больший радиус,
                // чтобы мелкие соседние точки прятались именно за ними.
                let radiusMultiplier: Double = existing.tier == .major ? 1.6 : 1.0
                let effectiveRadius = collisionRadius * radiusMultiplier
                return (dLat * dLat + dLon * dLon) < (effectiveRadius * effectiveRadius)
            }
            
            if !tooCloseToVisible {
                visible.append(candidate)
            }
        }
        
        return visible
    }
    
    var body: some View {
        ZStack(alignment: .bottom) {
            
            // Карта
            Map(position: $cameraPosition) {
                            ForEach(visiblePeaks) { peak in
                                Annotation(peak.name, coordinate: peak.coordinate) {
                                    PeakAnnotationView(name: peak.name, currentDistance: cameraDistance, imageName: peak.imageName, tier: peak.tier)
                                        .onTapGesture {
                                            selectAndMoveToPeak(peak)
                                        }
                                }
                                .annotationTitles(.hidden)
                            }
                UserAnnotation()
                        }
            
            .mapStyle(.hybrid(elevation: .realistic, pointsOfInterest: .excludingAll))
            .onMapCameraChange(frequency: .continuous) { context in
                cameraDistance = context.camera.distance
            }
            .mapControls {
                            MapUserLocationButton() // Кнопка "найти меня"
                            MapCompass()            // Компас (полезно для 3D карты)
                        }
                        .ignoresSafeArea()
            
            // Поиск
            VStack(spacing: 0) {
                searchBarView
                if !filteredPeaks.isEmpty && isShowingResults {
                    searchResultsView
                }
                Spacer()
            }
            .padding(.horizontal)
            .padding(.top, 16)
            
            // Погода
            if let peak = selectedPeak {
                weatherOverlayView(for: peak)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                    .padding(.horizontal)
                    .padding(.bottom, 24)
            }
        }
        .animation(.spring(response: 0.4, dampingFraction: 0.8), value: selectedPeak?.id)
    }
    
    private var searchBarView: some View {
        HStack {
            Image(systemName: "magnifyingglass")
                .foregroundColor(.white.opacity(0.7))
            
            TextField("", text: $searchText, prompt: Text("куда вы хотите пойти в этот раз").foregroundColor(.white.opacity(0.8)))
                .foregroundColor(.white)
                .accentColor(.white)
                .onChange(of: searchText) {
                    isShowingResults = true
                }
            
            if !searchText.isEmpty {
                Button(action: {
                    searchText = ""
                    isShowingResults = false
                }) {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(.white.opacity(0.7))
                }
            }
        }
        .padding(14)
        .background(Color.black.opacity(0.7))
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.3), radius: 5, x: 0, y: 5)
    }
    
    private var searchResultsView: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                ForEach(filteredPeaks) { peak in
                    Button(action: {
                        selectAndMoveToPeak(peak)
                    }) {
                        Text(peak.name)
                            .font(.subheadline)
                            .foregroundColor(.white)
                            .padding(14)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    Divider().background(Color.white.opacity(0.2))
                }
            }
            .background(Color.black.opacity(0.8))
            .cornerRadius(12)
        }
        .frame(maxHeight: 220)
        .padding(.top, 8)
    }
    
    private func weatherOverlayView(for peak: Peak) -> some View {
        VStack(alignment: .leading, spacing: 12) {
                        HStack(alignment: .top) {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(peak.name)
                                    .font(.headline)
                                    .foregroundColor(.white)
                                    .lineLimit(1)
                                Text("Прогноз погоды")
                                    .font(.caption)
                                    .foregroundColor(.white.opacity(0.6))
                            }
                            
                            Spacer()
                            
                            Button(action: {
                                selectedPeak = nil
                            }) {
                                Image(systemName: "xmark.circle.fill")
                                    .foregroundColor(.white.opacity(0.5))
                                    .font(.title3)
                            }
                        }
            
            if weatherManager.isLoading {
                HStack {
                    Spacer()
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle(tint: .white))
                    Spacer()
                }
                .frame(height: 60)
            } else {
                HStack(spacing: 16) {
                    ForEach(weatherManager.forecasts) { day in
                        VStack(spacing: 6) {
                            Text(day.date)
                                .font(.caption2)
                                .foregroundColor(.white.opacity(0.7))
                            
                            Image(systemName: day.icon)
                                .font(.system(size: 20))
                                .foregroundColor(.white)
                                .frame(height: 24)
                            
                            Text("\(day.maxTemp)°")
                                .font(.footnote)
                                .fontWeight(.semibold)
                                .foregroundColor(.white)
                            
                            Text("\(day.minTemp)°")
                                .font(.caption2)
                                .foregroundColor(.white.opacity(0.5))
                        }
                        .frame(maxWidth: .infinity)
                    }
                }
            }
        }
        .padding(16)
        .background(Color.black.opacity(0.75))
        .cornerRadius(16)
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(Color.white.opacity(0.1), lineWidth: 1)
        )
        .shadow(color: .black.opacity(0.4), radius: 10, x: 0, y: -5)
    }
    
    private func selectAndMoveToPeak(_ peak: Peak) {
        searchText = ""
        isShowingResults = false
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
        
        selectedPeak = peak
        weatherManager.fetchWeather(lat: peak.coordinate.latitude, lon: peak.coordinate.longitude)
        
        withAnimation(.easeInOut(duration: 1.5)) {
            cameraPosition = .region(
                MKCoordinateRegion(
                    center: peak.coordinate,
                    span: MKCoordinateSpan(latitudeDelta: 0.05, longitudeDelta: 0.05)
                )
            )
        }
    }
}

// ==========================================
// 4. АННОТАЦИЯ ПИКА НА КАРТЕ
// ==========================================

struct PeakAnnotationView: View {
    let name: String
    let currentDistance: Double
    let imageName: String
    let tier: PeakTier
    
    // Пороги видимости текста зависят от важности пика:
    // у "важных" пиков подпись держится дольше при отдалении.
    private var textFullVisibleDistance: Double {
        switch tier {
        case .major: return 60000
        case .medium: return 30000
        }
    }
    
    private var textHiddenDistance: Double {
        switch tier {
        case .major: return 110000
        case .medium: return 46000
        }
    }
    
    private var textOpacity: Double {
        if currentDistance <= textFullVisibleDistance { return 1.0 }
        if currentDistance >= textHiddenDistance { return 0.0 }
        
        let delta = textHiddenDistance - textFullVisibleDistance
        let currentPosition = currentDistance - textFullVisibleDistance
        return 1.0 - (currentPosition / delta)
    }
    
    // Размер иконки: у важных пиков он не просто не уменьшается при отдалении,
    // а даже подрастает, чтобы они хорошо читались издалека и "перекрывали" соседей.
    private var iconSize: CGFloat {
        switch tier {
        case .major:
                return 42
        case .medium:
            return 40
        }
    }
    
    private var fontSize: CGFloat {
        switch tier {
        case .major: return 13
        case .medium: return 11
        }
    }
    
    var body: some View {
        VStack(spacing: 4) {
            Image(imageName)
                .resizable()
                .scaledToFit()
                .frame(width: iconSize, height: iconSize)
                .shadow(color: .white, radius: 5, x: 0, y: 0)
            
            Text(name)
                .font(.system(size: fontSize, weight: .bold))
                .padding(4)
                .background(Color.black.opacity(0.7))
                .foregroundColor(.white)
                .cornerRadius(5)
                .opacity(textOpacity)
                .animation(.easeOut(duration: 0.15), value: textOpacity)
        }
        .animation(.easeOut(duration: 0.2), value: iconSize)
    }
}

#Preview {
    MainMapView()
}
