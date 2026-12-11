import SwiftUI
import MapKit
import CoreLocation
import UIKit
import Foundation
import Combine
import CordRouting

private let useRealisticElevation = true

enum PeakTier: Int {
    case major = 2
    case medium = 1
}

struct Peak: Identifiable {
  
    var id: String { name }
    let name: String
    let coordinate: CLLocationCoordinate2D
    let imageName: String
}

extension Peak {
    var tier: PeakTier {
        switch imageName {
        case "elite_peak":
            return .major
        default:
            return .medium
        }
    }
}

// Данные пиков вынесены из View: массив создаётся один раз, а не при каждой инициализации MainMapView.
enum PeaksData {
    static let all: [Peak] = [
        Peak(name: "Гора Фурманова 3053м", coordinate: CLLocationCoordinate2D(latitude: 43.149454, longitude: 77.116492), imageName: "peak_logo"),
        Peak(name: "Гора Туран 3970 м", coordinate: CLLocationCoordinate2D(latitude: 43.019708, longitude: 76.958905), imageName: "elite_peak"),
        Peak(name: "Гора Турист 3954 м", coordinate: CLLocationCoordinate2D(latitude: 43.028767, longitude: 76.952073), imageName: "elite_peak"),
        Peak(name: "Пик Панорама 3260 м", coordinate: CLLocationCoordinate2D(latitude: 43.142620, longitude: 77.116685), imageName: "peak_logo"),
        Peak(name: "Пик Талгар 5017 м", coordinate: CLLocationCoordinate2D(latitude: 43.120223, longitude: 77.339683),imageName: "elite_peak"),
        Peak(name: "Пик Титова 3871 м", coordinate: CLLocationCoordinate2D(latitude: 43.075026, longitude: 77.048696),imageName: "elite_peak"),
        Peak(name: "Большой Алматинский пик 3681 м", coordinate: CLLocationCoordinate2D(latitude: 43.055220, longitude: 76.934201),imageName: "peak_logo"),
        Peak(name: "Пик Чимбулачка 3450 м", coordinate: CLLocationCoordinate2D(latitude: 43.124088, longitude: 77.116084), imageName: "peak_logo"),
        Peak(name: "Пик Алматы 4376 м", coordinate: CLLocationCoordinate2D(latitude: 43.086364, longitude: 77.120247),imageName: "elite_peak"),
        Peak(name: "Вершина Актау 4626 м", coordinate: CLLocationCoordinate2D(latitude: 43.096627, longitude: 77.312765),imageName: "elite_peak"),
        Peak(name: "Вершина Металлург 4575 м", coordinate: CLLocationCoordinate2D(latitude: 43.141986, longitude: 77.366731),imageName: "elite_peak"),
        Peak(name: "Пик Молодая Гвардия 4400 м", coordinate: CLLocationCoordinate2D(latitude: 43.006828, longitude: 77.085314),imageName: "elite_peak"),
        Peak(name: "Вершина Школьник 3800 м", coordinate: CLLocationCoordinate2D(latitude: 43.102170, longitude: 77.102791),imageName: "elite_peak"),
        Peak(name: "Пик Эдельвейс 3605 м", coordinate: CLLocationCoordinate2D(latitude: 43.107469, longitude: 77.102137), imageName: "peak_logo"),
        Peak(name: "Пик Скалистый 3332 м", coordinate: CLLocationCoordinate2D(latitude: 43.051093, longitude: 77.006199), imageName: "peak_logo"),
        Peak(name: "Пик Погребецкого 4231 м", coordinate: CLLocationCoordinate2D(latitude: 43.033655, longitude: 77.072911),imageName: "elite_peak"),
        Peak(name: "Бутаковский водопад 2080 м", coordinate: CLLocationCoordinate2D(latitude: 43.172103, longitude: 77.113616), imageName: "wata"),
        Peak(name: "Пик Карнизный 4075 м", coordinate: CLLocationCoordinate2D(latitude: 43.011832, longitude: 76.945988), imageName: "elite_peaks"),
        Peak(name: "Поляна Терра", coordinate: CLLocationCoordinate2D(latitude: 43.046532, longitude: 76.912692), imageName: "girly_peaks"),
        Peak(name: "Гора Еловая 2330 м", coordinate: CLLocationCoordinate2D(latitude: 43.168261, longitude: 77.097995),imageName: "girly_peaks"),
        Peak(name: "Гора Мохнатка 2280 м", coordinate: CLLocationCoordinate2D(latitude: 43.149821, longitude: 77.050499),imageName: "girly_peaks"),
        Peak(name: "Гора Тыныштау 2150 м", coordinate: CLLocationCoordinate2D(latitude: 43.169113, longitude: 77.086730),imageName: "girly_peaks"),
        Peak(name: "Пик Башута 3355 м", coordinate: CLLocationCoordinate2D(latitude: 43.135770, longitude: 77.115955),imageName: "peak_logo"),
        Peak(name: "Пик Треугольник 3673 м", coordinate: CLLocationCoordinate2D(latitude: 43.020549, longitude: 77.016649),imageName: "peak_logo"),
        Peak(name: "Гора Смотровая 2350 м", coordinate: CLLocationCoordinate2D(latitude: 43.118188, longitude: 76.961237),imageName: "girly_peaks"),
        Peak(name: "Пик Кумбель 3180 м", coordinate: CLLocationCoordinate2D(latitude: 43.120154, longitude: 77.030732),imageName: "peak_logo"),
        Peak(name: "Пик Букреева 3010 м", coordinate: CLLocationCoordinate2D(latitude: 43.166713, longitude: 77.134642),imageName: "peak_logo"),
        Peak(name: "Вершина Маяковского 4208 м", coordinate: CLLocationCoordinate2D(latitude: 43.066317, longitude: 77.108231),imageName: "elite_peak"),


        Peak(name: "Пик им. Валерия Хрищатого 3950", coordinate: CLLocationCoordinate2D(latitude: 43.087617, longitude: 77.095892),imageName: "elite_peak"),
        Peak(name: "Пик Память 3652 м", coordinate: CLLocationCoordinate2D(latitude: 43.087793, longitude: 77.057346),imageName: "peak_logo"),
        Peak(name: "Пик Памяти 4000 м", coordinate: CLLocationCoordinate2D(latitude: 43.030267, longitude: 77.049737),imageName: "elite_peak"),
        Peak(name: "Пик Треугольник 3637 м", coordinate: CLLocationCoordinate2D(latitude: 43.020549, longitude: 77.016665),imageName: "peak_logo"),
        Peak(name: "Пик Локомотив 4209 м", coordinate: CLLocationCoordinate2D(latitude: 43.040062, longitude: 77.064049),imageName: "elite_peak"),



        Peak(name: "Пик Приборная 3330 м", coordinate: CLLocationCoordinate2D(latitude: 43.100316, longitude: 77.051909), imageName: "peak_logo"),
        Peak(name: "Пик Медик 3492 м", coordinate: CLLocationCoordinate2D(latitude: 43.095374, longitude: 77.055509), imageName: "peak_logo"),
        Peak(name: "Пик Мынжылкы 3670 м", coordinate: CLLocationCoordinate2D(latitude: 43.090564, longitude: 77.058233), imageName: "peak_logo"),
        Peak(name: "Пик Молодежный 4147 м", coordinate: CLLocationCoordinate2D(latitude: 43.053176, longitude: 77.061359), imageName: "elite_peak"),
        Peak(name: "Пик 50 лет ВЛКСМ 4020 м", coordinate: CLLocationCoordinate2D(latitude: 43.054019, longitude: 77.050033), imageName: "elite_peak"),



        Peak(name: "Пик Марьяшева 4000 м", coordinate: CLLocationCoordinate2D(latitude: 43.026173, longitude: 76.874771),imageName: "elite_peak"),
        Peak(name: "Пик Кантбастау 4570 м", coordinate: CLLocationCoordinate2D(latitude: 42.891372, longitude: 77.174664),imageName: "elite_peak"),
        Peak(name: "Вершина 25 лет Казахстана 4496 м", coordinate: CLLocationCoordinate2D(latitude: 43.072148, longitude: 77.477732),imageName: "elite_peak"),
        Peak(name: "Пик Искра 4179 м", coordinate: CLLocationCoordinate2D(latitude: 42.997303, longitude: 77.094326),imageName: "elite_peak"),
        Peak(name: "Пик им. Сатпаева 4317 м", coordinate: CLLocationCoordinate2D(latitude: 43.025160, longitude: 77.036820),imageName: "elite_peak"),
        Peak(name: "Пик СГУ 4464 м", coordinate: CLLocationCoordinate2D(latitude: 43.019113, longitude: 77.131577),imageName: "elite_peak"),
        Peak(name: "Пик Пушкина 4386 м", coordinate: CLLocationCoordinate2D(latitude: 43.023882, longitude: 77.192731),imageName: "elite_peak"),
        Peak(name: "Вершина Богатырь 4580 м", coordinate: CLLocationCoordinate2D(latitude: 43.051297, longitude: 77.230883),imageName: "elite_peak"),
        Peak(name: "Вершина Фрунзе 4450 м", coordinate: CLLocationCoordinate2D(latitude: 43.076380, longitude: 77.227793),imageName: "elite_peak"),
        Peak(name: "Пик Каменский 3674 м", coordinate: CLLocationCoordinate2D(latitude: 43.045982, longitude: 76.860094),imageName: "peak_logo"),
        Peak(name: "Пик Гигант 4250 м", coordinate: CLLocationCoordinate2D(latitude: 43.009198, longitude: 76.866403),imageName: "elite_peak"),
        Peak(name: "Скалы Три Брата 2860 м", coordinate: CLLocationCoordinate2D(latitude: 43.127831, longitude: 77.013216),imageName: "girly_peaks"),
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
        Peak(name: "Кок Жайлау 2250 м", coordinate: CLLocationCoordinate2D(latitude: 43.137660, longitude: 77.000274),imageName: "girly_peaks"),

        
        Peak(name: "5 этаж нархоза хj", coordinate: CLLocationCoordinate2D(latitude: 43.214486, longitude: 76.871342),imageName: "girly_peaks"),
    ]

    
    static let sortedByPriority: [Peak] = all.sorted { lhs, rhs in
        if lhs.tier.rawValue != rhs.tier.rawValue {
            return lhs.tier.rawValue > rhs.tier.rawValue
        }
        return lhs.name < rhs.name
    }
}

struct PeakDisplayItem: Identifiable {
    let peak: Peak
    var hiddenCount: Int = 0
    var id: Peak.ID { peak.id }
}

struct WeatherResponse: Decodable {
    let daily: DailyWeatherData
    let hourly: HourlyWeatherData?
    let utcOffsetSeconds: Int?
    let elevation: Double?

    enum CodingKeys: String, CodingKey {
        case daily, hourly, elevation
        case utcOffsetSeconds = "utc_offset_seconds"
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        daily = try c.decode(DailyWeatherData.self, forKey: .daily)
        hourly = try? c.decodeIfPresent(HourlyWeatherData.self, forKey: .hourly)
        utcOffsetSeconds = try? c.decodeIfPresent(Int.self, forKey: .utcOffsetSeconds)
        elevation = try? c.decodeIfPresent(Double.self, forKey: .elevation)
    }
}

struct DailyWeatherData: Decodable {
    let time: [String]
    let temperature2mMax: [Double]
    let temperature2mMin: [Double]
    let weathercode: [Int]
    let sunrise: [String]?
    let sunset: [String]?
    let uvIndexMax: [Double?]?

    enum CodingKeys: String, CodingKey {
        case time
        case temperature2mMax = "temperature_2m_max"
        case temperature2mMin = "temperature_2m_min"
        case weathercode
        case sunrise, sunset
        case uvIndexMax = "uv_index_max"
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        time = try c.decode([String].self, forKey: .time)
        temperature2mMax = try c.decode([Double].self, forKey: .temperature2mMax)
        temperature2mMin = try c.decode([Double].self, forKey: .temperature2mMin)
        weathercode = try c.decode([Int].self, forKey: .weathercode)
        sunrise = try? c.decodeIfPresent([String].self, forKey: .sunrise)
        sunset = try? c.decodeIfPresent([String].self, forKey: .sunset)
        uvIndexMax = try? c.decodeIfPresent([Double?].self, forKey: .uvIndexMax)
    }
}

struct HourlyWeatherData: Decodable {
    let time: [String]
    let temperature2m: [Double?]
    let apparentTemperature: [Double?]
    let relativeHumidity2m: [Double?]
    let uvIndex: [Double?]
    let visibility: [Double?]
    let windSpeed10m: [Double?]
    let windDirection10m: [Double?]
    let windGusts10m: [Double?]
    let weathercode: [Int?]?

    enum CodingKeys: String, CodingKey {
        case time
        case temperature2m = "temperature_2m"
        case apparentTemperature = "apparent_temperature"
        case relativeHumidity2m = "relative_humidity_2m"
        case uvIndex = "uv_index"
        case visibility
        case windSpeed10m = "wind_speed_10m"
        case windDirection10m = "wind_direction_10m"
        case windGusts10m = "wind_gusts_10m"
        case weathercode = "weather_code"
    }
}

struct HourlyPoint: Identifiable {
    let hour: Date
    let label: String          // "14:00", чтобы не создавать DateFormatter во View
    let temp: Double?
    let feelsLike: Double?
    let humidity: Double?
    let uv: Double?
    let visibilityKm: Double?
    let windSpeed: Double?     // м/с
    let windDir: Double?       // градусы
    let windGust: Double?
    let weatherCode: Int?      // WMO-код состояния погоды
    var id: Date { hour }
}

/// Перевод WMO-кода погоды в SF Symbol и локализованное описание.
enum WeatherCode {
    static func icon(_ code: Int?) -> String {
        switch code {
        case 0:                              return "sun.max.fill"
        case 1, 2, 3:                        return "cloud.sun.fill"
        case 45, 48:                         return "cloud.fog.fill"
        case 51, 53, 55:                     return "cloud.drizzle.fill"
        case 61, 63, 65, 80, 81, 82:         return "cloud.rain.fill"
        case 71, 73, 75, 77, 85, 86:         return "snowflake"
        case 95, 96, 99:                     return "cloud.bolt.rain.fill"
        default:                             return "cloud.fill"
        }
    }

    static func condition(_ code: Int?) -> String {
        let key: String
        switch code {
        case 0:                              key = "weather.cond.clear"
        case 1:                              key = "weather.cond.mainlyClear"
        case 2:                              key = "weather.cond.partlyCloudy"
        case 3:                              key = "weather.cond.overcast"
        case 45, 48:                         key = "weather.cond.fog"
        case 51, 53, 55:                     key = "weather.cond.drizzle"
        case 61, 63, 65:                     key = "weather.cond.rain"
        case 80, 81, 82:                     key = "weather.cond.showers"
        case 71, 73, 75, 77, 85, 86:         key = "weather.cond.snow"
        case 95, 96, 99:                     key = "weather.cond.thunderstorm"
        default:                             key = "weather.cond.cloudy"
        }
        return L10n.t(key)
    }
}

struct DayDetails: Identifiable {
    let id: String             // "yyyy-MM-dd"
    let label: String          // "dd.MM"
    let sunrise: String?       // "HH:mm"
    let sunset: String?        // "HH:mm"
    let daylightMinutes: Int?
    let uvMax: Double?
    let hours: [HourlyPoint]
}
struct DailyForecast: Identifiable {
    let id = UUID()
    let date: String
    let maxTemp: Int
    let minTemp: Int
    let icon: String
}

// ВЬЮ МОДЕЛЬ ДЛЯ ПОГОДЫ

@MainActor
class WeatherManager: ObservableObject {
    @Published var forecasts: [DailyForecast] = []
    @Published var dayDetails: [DayDetails] = []
    @Published var uvBoostPercent: Int = 0          // ← новое
    private var requestedElevation: Double?
    @Published var isLoading: Bool = false
    private var fetchTask: Task<Void, Never>?
    
    func fetchWeather(lat: Double, lon: Double, elevation: Double? = nil) {
        fetchTask?.cancel()
        isLoading = true
        forecasts = []
        dayDetails = []
        uvBoostPercent = 0
        requestedElevation = elevation

        let hourly = "temperature_2m,apparent_temperature,relative_humidity_2m,uv_index,visibility,wind_speed_10m,wind_direction_10m,wind_gusts_10m,weather_code"
        let daily = "temperature_2m_max,temperature_2m_min,weathercode,sunrise,sunset,uv_index_max"
        let urlString = "https://api.open-meteo.com/v1/forecast?latitude=\(lat)&longitude=\(lon)&hourly=\(hourly)&daily=\(daily)&wind_speed_unit=ms&timezone=auto&forecast_days=4"

        guard let url = URL(string: urlString) else {
            isLoading = false
            return
        }

        fetchTask = Task {
            do {
                let (data, _) = try await URLSession.shared.data(from: url)
                try Task.checkCancellation()
                let decodedData = try JSONDecoder().decode(WeatherResponse.self, from: data)
                try Task.checkCancellation()
                self.parseWeatherData(decodedData)
                self.isLoading = false
            } catch {
                // Отменённый запрос не трогает состояние: им уже владеет новый fetchWeather
                if Task.isCancelled { return }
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
        var uvFactor = 1.0
        if let peakElev = requestedElevation {
            let baselineElev = 1500.0
            uvFactor = 1 + 0.10 * max(0, peakElev - baselineElev) / 1000
        }
        self.uvBoostPercent = Int(((uvFactor - 1) * 100).rounded())
        self.dayDetails = buildDayDetails(response, uvFactor: uvFactor)
    }

    private func buildDayDetails(_ response: WeatherResponse, uvFactor: Double) -> [DayDetails] {
        guard let h = response.hourly else { return [] }
        let daily = response.daily

        
        let parser = DateFormatter()
        parser.locale = Locale(identifier: "en_US_POSIX")
        parser.timeZone = TimeZone(secondsFromGMT: response.utcOffsetSeconds ?? 0) ?? .current
        parser.dateFormat = "yyyy-MM-dd'T'HH:mm"

        func value(_ a: [Double?], _ i: Int) -> Double? {
            a.indices.contains(i) ? a[i] : nil
        }

        var byDay: [String: [HourlyPoint]] = [:]
        for (i, t) in h.time.enumerated() {
            guard let date = parser.date(from: t) else { continue }
            let point = HourlyPoint(
                hour: date,
                label: String(t.suffix(5)),
                temp: value(h.temperature2m, i),
                feelsLike: value(h.apparentTemperature, i),
                humidity: value(h.relativeHumidity2m, i),
                uv: value(h.uvIndex, i).map { $0 * uvFactor },
                visibilityKm: value(h.visibility, i).map { $0 / 1000 },
                windSpeed: value(h.windSpeed10m, i),
                windDir: value(h.windDirection10m, i),
                windGust: value(h.windGusts10m, i),
                weatherCode: h.weathercode.flatMap { $0.indices.contains(i) ? $0[i] : nil }
            )
            byDay[String(t.prefix(10)), default: []].append(point)
        }

        var result: [DayDetails] = []
        for (i, dayKey) in daily.time.enumerated() {
            guard let hours = byDay[dayKey], !hours.isEmpty else { continue }

            let sunriseStr = daily.sunrise.flatMap { $0.indices.contains(i) ? $0[i] : nil }
            let sunsetStr = daily.sunset.flatMap { $0.indices.contains(i) ? $0[i] : nil }
            let uvMax = daily.uvIndexMax.flatMap { $0.indices.contains(i) ? $0[i] : nil }.map { $0 * uvFactor }

            var daylight: Int? = nil
            if let rs = sunriseStr.flatMap({ parser.date(from: $0) }),
               let ss = sunsetStr.flatMap({ parser.date(from: $0) }),
               ss > rs {
                daylight = Int(ss.timeIntervalSince(rs) / 60)
            }

            result.append(DayDetails(
                id: dayKey,
                label: formatDateString(dayKey),
                sunrise: sunriseStr.map { String($0.suffix(5)) },
                sunset: sunsetStr.map { String($0.suffix(5)) },
                daylightMinutes: daylight,
                uvMax: uvMax,
                hours: hours
            ))
        }
        return result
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

final class PeakConquestLocationManager: NSObject, ObservableObject, CLLocationManagerDelegate {
    private let locationManager = CLLocationManager()
    private var pendingCompletion: ((Result<CLLocation, Error>) -> Void)?
    
    enum LocationError: LocalizedError {
        case permissionDenied
        case unavailable
        
        var errorDescription: String? {
            switch self {
            case .permissionDenied:
                return L10n.t("map.locationDenied")
            case .unavailable:
                return L10n.t("map.locationUnavailable")
            }
        }
    }
    
    override init() {
        super.init()
        locationManager.delegate = self
        locationManager.desiredAccuracy = kCLLocationAccuracyBest
    }
    
    func requestCurrentLocation(completion: @escaping (Result<CLLocation, Error>) -> Void) {
        switch locationManager.authorizationStatus {
        case .notDetermined:
            pendingCompletion = completion
            locationManager.requestWhenInUseAuthorization()
        case .authorizedAlways, .authorizedWhenInUse:
            pendingCompletion = completion
            locationManager.requestLocation()
        case .denied, .restricted:
            completion(.failure(LocationError.permissionDenied))
        @unknown default:
            completion(.failure(LocationError.unavailable))
        }
    }
    
    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        guard let completion = pendingCompletion else { return }
        
        switch manager.authorizationStatus {
        case .authorizedAlways, .authorizedWhenInUse:
            manager.requestLocation()
        case .denied, .restricted:
            pendingCompletion = nil
            completion(.failure(LocationError.permissionDenied))
        case .notDetermined:
            break
        @unknown default:
            pendingCompletion = nil
            completion(.failure(LocationError.unavailable))
        }
    }
    
    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let completion = pendingCompletion else { return }
        pendingCompletion = nil
        
        if let location = locations.last {
            completion(.success(location))
        } else {
            completion(.failure(LocationError.unavailable))
        }
    }
    
    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        guard let completion = pendingCompletion else { return }
        pendingCompletion = nil
        completion(.failure(error))
    }
}


// ОСНОВНОЙ ЭКРАН КАРТЫ

struct MainMapView: View {
    @EnvironmentObject var viewModel: AuthViewModel
    @AppStorage("appLanguage") private var appLanguage: String = AppLanguage.russian.rawValue
    
    @State private var cameraPosition: MapCameraPosition = .region(
        MKCoordinateRegion(
            center: CLLocationCoordinate2D(latitude: 43.158974, longitude: 77.058559),
            span: MKCoordinateSpan(latitudeDelta: 0.3, longitudeDelta: 0.3)
        )
    )
    
    @State private var cameraDistance: Double = 40000
    @State private var searchText: String = ""
    @State private var isShowingResults: Bool = false
    @State private var isShowingSafetyConfirmation: Bool = false
    
    @StateObject private var weatherManager = WeatherManager()
    @StateObject private var conquestLocationManager = PeakConquestLocationManager()
    @State private var selectedPeak: Peak? = nil
    @State private var trailChoicesForPeak: [Trail] = []
    @State private var isShowingTrailChoiceSheet: Bool = false
    @State private var isTrailDescriptionExpanded: Bool = false
    @State private var renderedPeakItems: [PeakDisplayItem] = []
    @State private var visiblePeakIDs: Set<Peak.ID> = []
    @State private var lastClusteredDistance: Double = -1
    @State private var conquestMessage = ""
    @State private var isShowingWeatherDetails: Bool = false
    @State private var isShowingGear: Bool = false
    @State private var isShowingConquestAlert = false
    /// Пик, для которого сейчас строится автомаршрут (нет готового GPX).
    @State private var autoRoutingPeak: Peak? = nil
    /// Текст ошибки, если автомаршрут построить не удалось.
    @State private var autoRouteError: String? = nil
    @State private var autoRouteTask: Task<Void, Never>? = nil
    @State private var topOverlayMaxY: CGFloat = 0
    @State private var bottomOverlaytrailOverlayViewMinY: CGFloat = .infinity
    @State private var mapAreaSize: CGSize = .zero
    @State private var isTrailInProgress: Bool = false
    @State private var isShowingTimingsSheet: Bool = false
    @State private var focusedTimingPointID: String? = nil
    @Namespace private var mapScope
    @State private var isTopPanelExpanded: Bool = true
    @State private var selectedTrail: Trail? = nil
    @State private var peakToConfirm: ConqueredPeak? = nil
    @State private var isShowingPeakConfirmation: Bool = false
    
    @State private var mapHeading: Double = 0
    @State private var mapCenterCoordinate: CLLocationCoordinate2D = CLLocationCoordinate2D(latitude: 43.158974, longitude: 77.058559)
    
    // Кэши для Map-билдера (пункт 6): считаются один раз, а не на каждый кадр.
    @State private var trailMidpointCache: [String: CLLocationCoordinate2D] = [:]
    @State private var timingDirectionCache: [String: CalloutLeaderDirection] = [:]
    
    private struct TopOverlayMaxYKey: PreferenceKey {
        static var defaultValue: CGFloat = 0
        static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) { value = nextValue() }
    }
    private struct BottomOverlayMinYKey: PreferenceKey {
        static var defaultValue: CGFloat = .infinity
        static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) { value = nextValue() }
    }
    
    private let peaks = PeaksData.all
    
    private let trails: [Trail] = TrailsData.all
    
    private func trails(for peak: Peak) -> [Trail] {
        trails.filter { $0.targetPeakName == peak.name }
    }
    private var displayedTrailChoices: [Trail] {
        if isTrailInProgress, let selectedTrail {
            return [selectedTrail]
        }
        return trailChoicesForPeak
    }
    
    // Квантованное расстояние для аннотаций: они перерисовываются только при смене "корзины" в 2000 м.
    private var distanceBucket: Double {
        (cameraDistance / 2000).rounded() * 2000
    }
    
    private func rebuildMidpointCache() {
        var result: [String: CLLocationCoordinate2D] = [:]
        for t in trails {
            result["\(t.id)"] = midpointCoordinate(of: t.lineCoordinates)
        }
        trailMidpointCache = result
    }
    
    private func rebuildDirectionCache() {
        guard let route = selectedTrail else {
            timingDirectionCache = [:]
            return
        }
        var result: [String: CalloutLeaderDirection] = [:]
        for p in route.timingPoints {
            result["\(route.id)|\(p.id)"] = leaderDirection(for: p, in: route)
        }
        timingDirectionCache = result
    }
    
    private func regionFitting(_ coordinates: [CLLocationCoordinate2D]) -> MKCoordinateRegion {
        guard let first = coordinates.first else {
            return MKCoordinateRegion(
                center: CLLocationCoordinate2D(latitude: 43.158974, longitude: 77.058559),
                span: MKCoordinateSpan(latitudeDelta: 0.3, longitudeDelta: 0.3)
            )
        }
        var minLat = first.latitude, maxLat = first.latitude
        var minLon = first.longitude, maxLon = first.longitude
        for c in coordinates {
            minLat = min(minLat, c.latitude)
            maxLat = max(maxLat, c.latitude)
            minLon = min(minLon, c.longitude)
            maxLon = max(maxLon, c.longitude)
        }
        
        let latDelta = maxLat - minLat
        let lonDelta = maxLon - minLon
        let span = MKCoordinateSpan(
            latitudeDelta: max(latDelta * 2.6, 0.02),
            longitudeDelta: max(lonDelta * 1.6, 0.02)
        )
        
        let center = CLLocationCoordinate2D(
            latitude: (minLat + maxLat) / 2 - (latDelta * 0.3),
            longitude: (minLon + maxLon) / 2
        )
        
        return MKCoordinateRegion(center: center, span: span)
    }
    
    var filteredPeaks: [Peak] {
        if searchText.isEmpty { return [] }
        return peaks.filter {
            $0.name.localizedCaseInsensitiveContains(searchText)
            || $0.localizedName.localizedCaseInsensitiveContains(searchText)
        }
    }

    var filteredLandmarks: [Landmark] {
        if searchText.isEmpty { return [] }
        return LandmarksData.all.filter {
            $0.name.localizedCaseInsensitiveContains(searchText)
            || $0.localizedName.localizedCaseInsensitiveContains(searchText)
        }
    }
    
    private let showAllPeaksDistance: Double = 20000
    private let maxCollisionGrowthDistance: Double = 90000
    private let clusterRecalcThreshold: Double = 300
    private var visiblePeaks: [PeakDisplayItem] {
        if cameraDistance <= showAllPeaksDistance {
            return peaks.map { PeakDisplayItem(peak: $0) }
        }
        
        let progress = min(1.0, (cameraDistance - showAllPeaksDistance) / (maxCollisionGrowthDistance - showAllPeaksDistance))
        let collisionRadius = 0.004 + progress * 0.05
        
        let sortedByPriority = PeaksData.sortedByPriority
        
        var visibleItems: [PeakDisplayItem] = []
        visibleItems.reserveCapacity(sortedByPriority.count)
        
        for candidate in sortedByPriority {
            var matchedIndex: Int? = nil
            
            for (index, existing) in visibleItems.enumerated() {
                let dLat = existing.peak.coordinate.latitude - candidate.coordinate.latitude
                let dLon = existing.peak.coordinate.longitude - candidate.coordinate.longitude
                let radiusMultiplier: Double = existing.peak.tier == .major ? 1.6 : 1.0
                let effectiveRadius = collisionRadius * radiusMultiplier
                if (dLat * dLat + dLon * dLon) < (effectiveRadius * effectiveRadius) {
                    matchedIndex = index
                    break
                }
            }
            
            if let matchedIndex {
                visibleItems[matchedIndex].hiddenCount += 1
            } else {
                visibleItems.append(PeakDisplayItem(peak: candidate))
            }
        }
        
        return visibleItems
    }
    
    private let nearTrailDistanceMeters: Double = 600
    private func peaksNearTrail(_ route: Trail) -> [Peak] {
        let line = route.lineCoordinates
        guard line.count >= 2 else {
            return peaks.filter { $0.name == route.targetPeakName }
        }
        
        return peaks.filter { peak in
            if peak.name == route.targetPeakName { return true }
            
            var minDistance = Double.greatestFiniteMagnitude
            for i in 0..<(line.count - 1) {
                let d = distanceFromPoint(peak.coordinate, toSegmentStart: line[i], end: line[i + 1])
                minDistance = min(minDistance, d)
            }
            return minDistance <= nearTrailDistanceMeters
        }
    }
    
    
    private func leaderDirection(for point: TrailTimingPoint, in route: Trail) -> CalloutLeaderDirection {
        let line = route.lineCoordinates
        guard line.count >= 2 else { return .right }
        
        var closestIndex = 0
        var closestDistance = Double.greatestFiniteMagnitude
        for i in 0..<(line.count - 1) {
            let d = distanceFromPoint(point.coordinate, toSegmentStart: line[i], end: line[i + 1])
            if d < closestDistance {
                closestDistance = d
                closestIndex = i
            }
        }
        
        let start = line[closestIndex]
        let end = line[closestIndex + 1]
        let dLon = end.longitude - start.longitude
        return dLon >= 0 ? .left : .right
    }
    
    private func distanceFromPoint(
        _ point: CLLocationCoordinate2D,
        toSegmentStart start: CLLocationCoordinate2D,
        end: CLLocationCoordinate2D
    ) -> Double {
        let metersPerDegreeLat = 111_320.0
        let refLat = (start.latitude + end.latitude) / 2
        let metersPerDegreeLon = 111_320.0 * cos(refLat * .pi / 180)
        
        let px = point.longitude * metersPerDegreeLon
        let py = point.latitude * metersPerDegreeLat
        let ax = start.longitude * metersPerDegreeLon
        let ay = start.latitude * metersPerDegreeLat
        let bx = end.longitude * metersPerDegreeLon
        let by = end.latitude * metersPerDegreeLat
        
        let dx = bx - ax
        let dy = by - ay
        let lengthSquared = dx * dx + dy * dy
        
        if lengthSquared == 0 {
            let ddx = px - ax
            let ddy = py - ay
            return (ddx * ddx + ddy * ddy).squareRoot()
        }
        
        var t = ((px - ax) * dx + (py - ay) * dy) / lengthSquared
        t = max(0, min(1, t))
        
        let closestX = ax + t * dx
        let closestY = ay + t * dy
        
        let ddx = px - closestX
        let ddy = py - closestY
        return (ddx * ddx + ddy * ddy).squareRoot()
    }
    
    private func midpointCoordinate(of coordinates: [CLLocationCoordinate2D]) -> CLLocationCoordinate2D {
        guard !coordinates.isEmpty else {
            return CLLocationCoordinate2D(latitude: 0, longitude: 0)
        }
        return coordinates[coordinates.count / 2]
    }
    
    private var displayedPeaks: [PeakDisplayItem] {
        if let route = selectedTrail {
            return peaksNearTrail(route).map { PeakDisplayItem(peak: $0) }
        }
        return visiblePeaks
    }
    private func syncRenderedPeaks(newItems: [PeakDisplayItem]) {
        let newIDs = Set(newItems.map(\.peak.id))
        let existingIDs = Set(renderedPeakItems.map(\.peak.id))
        let itemsToAdd = newItems.filter { !existingIDs.contains($0.peak.id) }
        if !itemsToAdd.isEmpty {
            renderedPeakItems.append(contentsOf: itemsToAdd)
        }
        
        for newItem in newItems {
            if let idx = renderedPeakItems.firstIndex(where: { $0.peak.id == newItem.peak.id }),
               renderedPeakItems[idx].hiddenCount != newItem.hiddenCount {
                renderedPeakItems[idx].hiddenCount = newItem.hiddenCount
            }
        }
        
        if visiblePeakIDs != newIDs {
            withAnimation(.easeOut(duration: 0.25)) {
                visiblePeakIDs = newIDs
            }
        }
        
        let idsToRemove = existingIDs.subtracting(newIDs)
        if !idsToRemove.isEmpty {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                let stillHidden = idsToRemove.subtracting(visiblePeakIDs)
                if !stillHidden.isEmpty {
                    renderedPeakItems.removeAll { stillHidden.contains($0.peak.id) }
                }
            }
        }
    }
    
    private func zoomIntoCluster(around peak: Peak) {
        withAnimation(.easeInOut(duration: 0.6)) {
            cameraPosition = .region(
                MKCoordinateRegion(
                    center: peak.coordinate,
                    span: MKCoordinateSpan(latitudeDelta: 0.05, longitudeDelta: 0.05)
                )
            )
        }
    }
    var body: some View {
        ZStack(alignment: .bottom) {
            
            // Карта
            Map(position: $cameraPosition, scope: mapScope) {
                
                // Неактивные маршруты — приглушённо, под активным (чтобы все были видны всегда).
                ForEach(displayedTrailChoices) { route in
                    if route.id != selectedTrail?.id {
                        MapPolyline(coordinates: route.lineCoordinates)
                            .stroke(Color.white.opacity(0.35),
                                    style: StrokeStyle(lineWidth: 3.5, lineCap: .round, lineJoin: .round))
                        MapPolyline(coordinates: route.lineCoordinates)
                            .stroke(Color(red: 0.99, green: 0.29, blue: 0.0).opacity(0.5),
                                    style: StrokeStyle(lineWidth: 2, lineCap: .round, lineJoin: .round))
                    }
                }

                // Активный маршрут — поверх остальных, полным цветом.
                if let active = selectedTrail, displayedTrailChoices.contains(where: { $0.id == active.id }) {
                    MapPolyline(coordinates: active.lineCoordinates)
                        .stroke(Color.white, style: StrokeStyle(lineWidth: 4.5, lineCap: .round, lineJoin: .round))
                    MapPolyline(coordinates: active.lineCoordinates)
                        .stroke(Color(red: 0.99, green: 0.29, blue: 0.0),
                                style: StrokeStyle(lineWidth: 2.5, lineCap: .round, lineJoin: .round))
                }

                // Бейджи времени — для всех маршрутов, тап переключает активный.
                ForEach(displayedTrailChoices) { route in
                    let isActive = route.id == selectedTrail?.id
                    if !isTrailInProgress {
                        Annotation("", coordinate: trailMidpointCache["\(route.id)"] ?? midpointCoordinate(of: route.lineCoordinates)) {
                            RouteTimeBadgeView(text: route.timeBadgeDisplay, isActive: isActive)
                                .onTapGesture {
                                    selectTrail(route)
                                }
                        }
                        .annotationTitles(.hidden)
                    }
                }
                if let route = selectedTrail {
                    Annotation(route.startTitle, coordinate: route.startCoordinate) {
                        ZStack {
                            Circle()
                                .fill(Color.white)
                                .frame(width: 34, height: 34)
                                .shadow(color: .black.opacity(0.35), radius: 4, x: 0, y: 2)
                            
                            Image(systemName: "flag.fill")
                                .font(.system(size: 15, weight: .bold))
                                .foregroundColor(Color(red: 0.99, green: 0.29, blue: 0.0))
                        }
                    }
                    .annotationTitles(.hidden)
                    
                    ForEach(route.timingPoints) { point in
                        Annotation(point.title, coordinate: point.coordinate, anchor: .bottom) {
                            TimingPointAnnotationView(
                                title: point.title,
                                timeText: point.timingText,
                                direction: timingDirectionCache["\(route.id)|\(point.id)"] ?? leaderDirection(for: point, in: route),
                                isFocused: focusedTimingPointID == point.id,
                                currentDistance: distanceBucket
                            )
                            .onTapGesture {
                                focusedTimingPointID = point.id
                                isShowingTimingsSheet = true
                            }
                        }
                        .annotationTitles(.hidden)
                    }
                }
                
                
                ForEach(renderedPeakItems) { item in
                    Annotation(item.peak.name, coordinate: item.peak.coordinate) {
                        PeakMapAnnotation(
                            item: item,
                            currentDistance: distanceBucket,
                            isVisible: visiblePeakIDs.contains(item.peak.id)
                        )
                        .onTapGesture {
                            if item.hiddenCount > 0 {
                                zoomIntoCluster(around: item.peak)
                            } else {
                                selectAndMoveToPeak(item.peak)
                            }
                        }
                    }
                    .annotationTitles(.hidden)
                }
                
                ForEach(LandmarksData.all) { landmark in
                    Annotation(landmark.name, coordinate: landmark.coordinate) {
                        LandmarkAnnotationView(landmark: landmark, currentDistance: distanceBucket)
                    }
                    .annotationTitles(.hidden)
                }
                
                CableCarMapContent(lines: CableCarsData.all)

                if let camp = selectedTrail?.baseCampCoordinate {
                    Annotation(L10n.t("auto.baseCamp"), coordinate: camp) {
                        BaseCampAnnotationView(name: L10n.t("auto.baseCamp"))
                    }
                    .annotationTitles(.hidden)
                }

                UserAnnotation()
            }
            .mapStyle(.hybrid(elevation: useRealisticElevation ? .realistic : .flat, pointsOfInterest: .excludingAll))
            .onMapCameraChange(frequency: .continuous) { context in
                let newDistance = context.camera.distance
                
                // cameraDistance пишем в @State только при заметном изменении
                if abs(newDistance - cameraDistance) > 400 {
                    cameraDistance = newDistance
                }
                
                // Если стрелке компаса нужна плавность во время жеста, раскомментируй:
                // let h = context.camera.heading
                // if abs(h - mapHeading) > 2 { mapHeading = h }
                
                // При выбранном маршруте набор пиков зависит только от самого маршрута,
                // пересчитываем его в .onChange(of: selectedTrail?.id), а не на каждый кадр.
                guard selectedTrail == nil else { return }
                
                // Порог showAllPeaksDistance может быть пересечён шагом меньше clusterRecalcThreshold —
                // ловим смену режима отдельно.
                let modeChanged = (newDistance <= showAllPeaksDistance) != (lastClusteredDistance <= showAllPeaksDistance)
                
                guard modeChanged || abs(newDistance - lastClusteredDistance) >= clusterRecalcThreshold else { return }
                
                lastClusteredDistance = newDistance
                syncRenderedPeaks(newItems: visiblePeaks)
            }
            .onMapCameraChange(frequency: .onEnd) { context in
                mapHeading = context.camera.heading
                mapCenterCoordinate = context.camera.centerCoordinate
                cameraDistance = context.camera.distance // досинхронизация: в .continuous действует порог 400
            }
            .overlay(alignment: .bottomTrailing) {
                VStack(spacing: 10) {
                    if mapHeading != 0 {
                        Button(action: { resetMapHeading() }) {
                            Image(systemName: "location.north.line.fill")
                                .font(.system(size: 16, weight: .bold))
                                .foregroundColor(.white)
                                .rotationEffect(.degrees(-mapHeading))
                                .frame(width: 44, height: 44)
                                .background(Color.black.opacity(0.6))
                                .clipShape(Circle())
                        }
                        .transition(.opacity)
                    }
                    
                    Button(action: { centerOnUserLocation() }) {
                        Image(systemName: "location.fill")
                            .font(.system(size: 16, weight: .bold))
                            .foregroundColor(.white)
                            .frame(width: 44, height: 44)
                            .background(Color.black.opacity(0.6))
                            .clipShape(Circle())
                    }
                }
                .padding(.trailing, 16)
                .padding(.bottom, 140)
                .opacity(selectedPeak == nil ? 1 : 0)
                .allowsHitTesting(selectedPeak == nil)
                .animation(.easeInOut(duration: 0.2), value: selectedPeak == nil)
                .animation(.easeInOut(duration: 0.2), value: mapHeading)
            }
            .overlay(alignment: .bottomLeading) {
                if selectedPeak == nil && !isTrailInProgress {
                    MapCenterWeatherControl(center: mapCenterCoordinate)
                        .padding(.leading, 16)
                        .padding(.bottom, 140)
                        .transition(.opacity)
                }
            }

            VStack(spacing: 0) {
                if !isTrailInProgress {
                    searchBarView
                    if (!filteredPeaks.isEmpty || !filteredLandmarks.isEmpty) && isShowingResults {
                        searchResultsView
                    }
                }

                Spacer()
            }
            .padding(.horizontal)
            .padding(.top, 16)
            .animation(.spring(response: 0.4, dampingFraction: 0.8), value: selectedTrail?.id)
            .animation(.easeInOut(duration: 0.3), value: isTrailInProgress)
            
            
            VStack(spacing: 12) {
                if isTrailInProgress, let route = selectedTrail {
                    activeNavigationView(for: route)
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                } else if let route = selectedTrail {
                    trailOverlayView(for: route)
                        .id(route.id)
                        .transition(
                            .asymmetric(
                                insertion: .move(edge: .trailing).combined(with: .opacity),
                                removal: .move(edge: .leading).combined(with: .opacity)
                            )
                        )
                        .gesture(
                            DragGesture(minimumDistance: 30)
                                .onEnded { value in
                                    if value.translation.width < -40 {
                                        goToTrail(offset: 1)
                                    } else if value.translation.width > 40 {
                                        goToTrail(offset: -1)
                                    }
                                }
                        )
                } else if let peak = autoRoutingPeak {
                    autoRouteLoadingCard(for: peak)
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                } else if let peak = selectedPeak {
                    peakInfoCard(for: peak)
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                }
            }
            .padding(.horizontal)
            .padding(.bottom, 24)
            .animation(.spring(response: 0.4, dampingFraction: 0.8), value: selectedTrail?.id)
            .animation(.spring(response: 0.4, dampingFraction: 0.8), value: selectedPeak?.id)
            .animation(.spring(response: 0.4, dampingFraction: 0.8), value: autoRoutingPeak?.id)
            .animation(.easeInOut(duration: 0.3), value: isTrailInProgress)
            .sheet(isPresented: $isShowingWeatherDetails) {
                if let peak = selectedPeak {
                    WeatherDetailsSheetView(peakName: peak.localizedName, days: weatherManager.dayDetails, uvBoostPercent: weatherManager.uvBoostPercent)
                        .presentationDetents([.medium, .large])
                        .presentationDragIndicator(.visible)
                }
            }
            .sheet(isPresented: $isShowingGear) {
                if let peak = selectedPeak {
                    WhatToTakeSheetView(peak: peak, route: selectedTrail)
                        .presentationDetents([.medium, .large])
                        .presentationDragIndicator(.visible)
                }
            }
            
            
        } // закрывает ZStack
        .onAppear {
            lastClusteredDistance = cameraDistance
            syncRenderedPeaks(newItems: displayedPeaks)
            isTrailInProgress = false
            rebuildMidpointCache()
            rebuildDirectionCache()
        }
        .onChange(of: selectedTrail?.id) { _, _ in
            lastClusteredDistance = cameraDistance
            syncRenderedPeaks(newItems: displayedPeaks)
            isTrailDescriptionExpanded = false
            isTrailInProgress = false
            rebuildDirectionCache()
        }
        .sheet(isPresented: $isShowingSafetyConfirmation) {
            if let peak = selectedPeak, let route = selectedTrail {
                TrailSafetyConfirmationView(peak: peak, route: route, onConfirm: {
                    withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                        isTrailInProgress = true
                    }
                })
                .presentationDetents([.medium, .large])
                .presentationDragIndicator(.visible)
            }
        }
        .fullScreenCover(isPresented: $isShowingPeakConfirmation) {
            if let peak = peakToConfirm {
                PeakConfirmationFlow(confirmedPeak: peak) {
                    isShowingPeakConfirmation = false
                    peakToConfirm = nil
                }
            }
        }
        
        .alert(L10n.t("profile.myPeaks"), isPresented: $isShowingConquestAlert) {
            Button(L10n.t("common.ok"), role: .cancel) {}
        } message: {
            Text(conquestMessage)
        }
        .sheet(isPresented: $isShowingTimingsSheet, onDismiss: {
            focusedTimingPointID = nil
        }) {
            if let route = selectedTrail {
                TrailTimingsSheetView(route: route, focusedID: focusedTimingPointID)
                    .presentationDetents([.medium, .large])
                    .presentationDragIndicator(.visible)
            }
        }
        
        .mapScope(mapScope)
        
    } // закрывает var body
    
    private var searchBarView: some View {
        HStack {
            Image(systemName: "magnifyingglass")
                .foregroundColor(.white.opacity(0.7))
            
            TextField("", text: $searchText, prompt: Text(L10n.t("map.searchPrompt")).foregroundColor(.white.opacity(0.8)))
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
                    HStack(spacing: 0) {
                        Button(action: {
                            selectAndMoveToPeak(peak)
                        }) {
                            Text(peak.localizedName)
                                .font(.subheadline)
                                .foregroundColor(.white)
                                .padding(14)
                                .frame(maxWidth: .infinity, alignment: .leading)
                        }
                        
                        //кнопка избранного поиск
                        FavoriteButton(isFavorite: viewModel.favoritePeakNames.contains(peak.name)) {
                            viewModel.toggleFavorite(peak.name) { _, _ in }
                        }
                        .padding(.trailing, 14)
                    }
                    Divider().background(Color.white.opacity(0.2))
                }

                ForEach(filteredLandmarks) { landmark in
                    Button(action: {
                        selectAndMoveToLandmark(landmark)
                    }) {
                        HStack(spacing: 8) {
                            Image(systemName: landmark.kind.systemImage)
                                .font(.subheadline)
                                .foregroundColor(landmark.kind.accentColor)
                            Text(landmark.localizedName)
                                .font(.subheadline)
                                .foregroundColor(.white)
                        }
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
    
    //КАРТОЧКА МАРШРУТА

    /// Красная строка-предупреждение в карточке: акклиматизация (пик > 4500 м) либо серьёзный выход (≥ 12 ч).
    private func autoRouteWarningText(for route: Trail) -> String? {
        let meters = selectedPeak.flatMap { PeakElevationParser.parse(from: $0.name) } ?? 0
        if meters > 4500 { return L10n.t("safety.acclimShort") }
        if let hours = route.estimatedHours, hours >= 12 { return L10n.t("safety.alpineShort") }
        return nil
    }

    private func trailOverlayView(for route: Trail) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(route.localizedName)
                        .font(.subheadline.bold())
                        .foregroundColor(.white)
                        .lineLimit(1)
                    Text("\(route.localizedStartTitle) → \(route.localizedEndTitle)")
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.6))
                }
                
                Spacer()
                Button(action: {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        isTopPanelExpanded.toggle()
                    }
                }) {
                    Image(systemName: isTopPanelExpanded ? "chevron.up" : "chevron.down")
                        .foregroundColor(.white.opacity(0.6))
                        .font(.caption.bold())
                        .frame(width: 28, height: 28)
                }
                Button(action: { dismissPeakSelection() }) {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(.white.opacity(0.5))
                        .font(.body)
                }
            }

            if let warning = autoRouteWarningText(for: route) {
                HStack(spacing: 6) {
                    Image(systemName: "exclamationmark.triangle.fill")
                    Text(warning)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .font(.caption2.bold())
                .foregroundColor(.white)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 10)
                .padding(.vertical, 7)
                .background(Color.red.opacity(0.85), in: RoundedRectangle(cornerRadius: 8))
            }

            if trailChoicesForPeak.count > 1 {
                HStack(spacing: 6) {
                    ForEach(trailChoicesForPeak.indices, id: \.self) { idx in
                        Circle()
                            .fill(idx == currentTrailIndex ? Color.white : Color.white.opacity(0.3))
                            .frame(width: 6, height: 6)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .center)
            }
            
            if isTopPanelExpanded {
                HStack(alignment: .center, spacing: 12) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(route.localizedDurationText)
                            .font(.subheadline.bold())
                            .foregroundColor(.white)
                        Text(L10n.formatted("map.onFoot", route.distanceKm))
                            .font(.caption2)
                            .foregroundColor(.white.opacity(0.6))
                    }
                    
                    Spacer()
                    
                    FavoriteButton(isFavorite: viewModel.favoritePeakNames.contains(route.targetPeakName)) {
                        viewModel.toggleFavorite(route.targetPeakName) { _, _ in }
                    }
                    .padding(.trailing, 4)
                    
                    Button(action: {
                        isShowingSafetyConfirmation = true
                    }) {
                        Text(L10n.t("map.start"))
                            .font(.caption.bold())
                            .foregroundColor(.black)
                            .padding(.horizontal, 14)
                            .padding(.vertical, 7)
                            .background(Color.green)
                            .cornerRadius(8)
                    }
                }
                if !route.timingPoints.isEmpty {
                    Button(action: {
                        focusedTimingPointID = nil
                        isShowingTimingsSheet = true
                    }) {
                        HStack(spacing: 6) {
                            Image(systemName: "clock.fill")
                            Text(L10n.t("map.viewTimings"))
                        }
                        .font(.caption.bold())
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 8)
                        .background(Color.white.opacity(0.12))
                        .cornerRadius(8)
                    }
                }

                peakActionsRow

                if !route.routeDescription.isEmpty {
                    VStack(alignment: .leading, spacing: 6) {
                        Button(action: {
                            withAnimation(.easeInOut(duration: 0.2)) {
                                isTrailDescriptionExpanded.toggle()
                            }
                        }) {
                            HStack(spacing: 4) {
                                Text(isTrailDescriptionExpanded ? L10n.t("common.collapse") : L10n.t("common.more"))
                                    .font(.caption.bold())
                                Image(systemName: isTrailDescriptionExpanded ? "chevron.up" : "chevron.down")
                                    .font(.caption2.bold())
                            }
                            .foregroundColor(Color(red: 0.2, green: 0.8, blue: 0.5))
                        }
                        
                        if isTrailDescriptionExpanded {
                            Text(route.routeDescription)
                                .font(.caption)
                                .foregroundColor(.white.opacity(0.85))
                                .fixedSize(horizontal: false, vertical: true)
                                .transition(.opacity.combined(with: .move(edge: .top)))
                        }
                    }
                }
            }
        }
        .padding(10)
        .background(Color.black.opacity(0.85))
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.white.opacity(0.1), lineWidth: 1)
        )
        .shadow(color: .black.opacity(0.3), radius: 6, x: 0, y: -3)
    }
    
    
    private func attemptConquerPeak(for route: Trail) {
        let thresholdMeters = 70.0
        let destinationCoordinate = peaks.first { $0.name == route.targetPeakName }?.coordinate ?? route.endCoordinate
        let destinationLocation = CLLocation(
            latitude: destinationCoordinate.latitude,
            longitude: destinationCoordinate.longitude
        )
        
        conquestLocationManager.requestCurrentLocation { result in
            DispatchQueue.main.async {
                switch result {
                case .success(let currentLocation):
                    let distance = currentLocation.distance(from: destinationLocation)
                    
                    if distance <= thresholdMeters {
                        viewModel.markPeakAsConquered(route.targetPeakName) { success, message in
                            guard success else {
                                conquestMessage = message
                                isShowingConquestAlert = true
                                return
                            }
                            
                            let elevation = PeakElevationParser.parse(from: route.targetPeakName) ?? 0
                            let confirmed = ConqueredPeak(
                                name: route.targetPeakName,
                                elevation: elevation,
                                latitude: destinationCoordinate.latitude,
                                longitude: destinationCoordinate.longitude,
                                reachedTimestamp: Date()
                            )
                            
                            PeakStoryDataStore.shared.recordPeak(confirmed)
                            peakToConfirm = confirmed
                            isShowingPeakConfirmation = true
                        }
                    } else {
                        conquestMessage = L10n.formatted("map.notAtDestination", formatDistance(distance))
                        isShowingConquestAlert = true
                    }
                    
                case .failure(let error):
                    conquestMessage = error.localizedDescription
                    isShowingConquestAlert = true
                }
            }
        }
    }
    private func shareConqueredPeak(_ peakName: String) {
        guard let record = PeakStoryDataStore.shared.mostRecentPeak(named: peakName) else { return }
        peakToConfirm = record
        isShowingPeakConfirmation = true
    }
    private func formatDistance(_ meters: CLLocationDistance) -> String {
        if meters >= 1000 {
            return L10n.formatted("map.km", meters / 1000)
        }
        
        return L10n.formatted("map.meters", Int(meters.rounded()))
    }
    
    /// Кнопки «Погода» и «Что взять» — общий ряд для карточки маршрута и карточки пика без маршрута.
    private var peakActionsRow: some View {
        HStack(spacing: 8) {
            peakActionButton(icon: "cloud.sun.fill", title: L10n.t("map.weather")) {
                isShowingWeatherDetails = true
            }
            peakActionButton(icon: "backpack.fill", title: L10n.t("map.whatToTake")) {
                isShowingGear = true
            }
        }
    }

    private func peakActionButton(icon: String, title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 6) {
                Image(systemName: icon)
                Text(title)
            }
            .font(.caption.bold())
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 8)
            .background(Color.white.opacity(0.12))
            .cornerRadius(8)
        }
    }

    /// Компактная карточка для пика без маршрута: название и кнопки «Погода» / «Что взять».
    private func peakInfoCard(for peak: Peak) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(peak.localizedName)
                        .font(.subheadline.bold())
                        .foregroundColor(.white)
                        .lineLimit(1)
                    Text(L10n.t("map.weatherForecast"))
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.6))
                }

                Spacer()
                FavoriteButton(isFavorite: viewModel.favoritePeakNames.contains(peak.name)) {
                    viewModel.toggleFavorite(peak.name) { _, _ in }
                }
                .padding(.trailing, 4)

                Button(action: { dismissPeakSelection() }) {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(.white.opacity(0.5))
                        .font(.body)
                }
            }

            if let error = autoRouteError {
                HStack(alignment: .top, spacing: 6) {
                    Image(systemName: "info.circle")
                    Text(error)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .font(.caption2)
                .foregroundColor(.white.opacity(0.6))
            }

            peakActionsRow
        }
        .padding(10)
        .background(Color.black.opacity(0.85))
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.white.opacity(0.1), lineWidth: 1)
        )
        .shadow(color: .black.opacity(0.3), radius: 6, x: 0, y: -3)
    }

    /// Карточка «строим маршрут…» пока движок считает автомаршрут.
    private func autoRouteLoadingCard(for peak: Peak) -> some View {
        HStack(spacing: 12) {
            ProgressView()
                .progressViewStyle(CircularProgressViewStyle(tint: .white))
            VStack(alignment: .leading, spacing: 2) {
                Text(peak.localizedName)
                    .font(.subheadline.bold())
                    .foregroundColor(.white)
                    .lineLimit(1)
                Text(L10n.t("auto.building"))
                    .font(.caption)
                    .foregroundColor(.white.opacity(0.6))
            }
            Spacer()
            Button(action: { dismissPeakSelection() }) {
                Image(systemName: "xmark.circle.fill")
                    .foregroundColor(.white.opacity(0.5))
                    .font(.body)
            }
        }
        .padding(12)
        .background(Color.black.opacity(0.85))
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.white.opacity(0.1), lineWidth: 1)
        )
        .shadow(color: .black.opacity(0.3), radius: 6, x: 0, y: -3)
    }

    /// Снять выбор пика и остановить построение автомаршрута.
    private func dismissPeakSelection() {
        autoRouteTask?.cancel()
        autoRouteTask = nil
        autoRoutingPeak = nil
        autoRouteError = nil
        selectedPeak = nil
        selectedTrail = nil
        trailChoicesForPeak = []
    }


        private var compassOverlayUnscoped: some View {
            VStack {
                Spacer()
                HStack {
                    Spacer()
                    if selectedPeak == nil {
                        VStack(spacing: 8) {
                            MapCompass()
                            MapUserLocationButton()
                        }
                        .transition(.opacity)
                    }
                }
                .padding(.trailing, 16)
                .padding(.bottom, 100)
            }
        }

    private func activeNavigationView(for route: Trail) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(L10n.t("map.inProgress"))
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.6))
                    Text(route.localizedName)
                        .font(.headline)
                        .foregroundColor(.white)
                        .lineLimit(1)
                }
                Spacer()
                Image(systemName: "figure.hiking")
                    .font(.title2)
                    .foregroundColor(Color(red: 0.99, green: 0.29, blue: 0.0))
            }

            HStack(spacing: 20) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(route.localizedDurationText)
                        .font(.subheadline.bold())
                        .foregroundColor(.white)
                    Text(L10n.t("map.travelTime"))
                        .font(.caption2)
                        .foregroundColor(.white.opacity(0.6))
                }
                VStack(alignment: .leading, spacing: 2) {
                    Text(L10n.formatted("map.km", route.distanceKm))
                        .font(.subheadline.bold())
                        .foregroundColor(.white)
                    Text(L10n.t("map.distance"))
                        .font(.caption2)
                        .foregroundColor(.white.opacity(0.6))
                }
            }

            HStack(spacing: 8) {
                let accentGreen = Color(red: 0.2, green: 0.8, blue: 0.5)
                let isConquered = viewModel.conqueredPeakNames.contains(route.targetPeakName)

                if isConquered {
                    HStack(spacing: 6) {
                        Image(systemName: "checkmark.seal.fill")
                        Text(L10n.t("map.conquered"))
                    }
                    .font(.caption.bold())
                    .foregroundColor(accentGreen)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background(accentGreen.opacity(0.18))
                    .overlay(
                        RoundedRectangle(cornerRadius: 10)
                            .stroke(accentGreen.opacity(0.5), lineWidth: 1)
                    )
                    .cornerRadius(10)

                    Button(action: {
                        shareConqueredPeak(route.targetPeakName)
                    }) {
                        Image(systemName: "square.and.arrow.up")
                            .font(.caption.bold())
                            .foregroundColor(.black)
                            .frame(width: 44)
                            .padding(.vertical, 12)
                            .background(accentGreen)
                            .cornerRadius(10)
                    }
                } else {
                    Button(action: {
                        attemptConquerPeak(for: route)
                    }) {
                        HStack(spacing: 6) {
                            Image(systemName: "mountain.2.fill")
                            Text(L10n.t("map.conquerPeak"))
                        }
                        .font(.caption.bold())
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(accentGreen)
                        .cornerRadius(10)
                    }
                }

                Button(action: {
                    withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                        isTrailInProgress = false
                    }
                }) {
                    Image(systemName: "xmark")
                        .font(.caption.bold())
                        .foregroundColor(.white)
                        .frame(width: 44)
                        .padding(.vertical, 12)
                        .background(Color.red.opacity(0.85))
                        .cornerRadius(10)
                }
            }
        }
        .padding(16)
        .background(Color.black.opacity(0.85))
        .cornerRadius(16)
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(Color.white.opacity(0.1), lineWidth: 1)
        )
        .shadow(color: .black.opacity(0.4), radius: 10, x: 0, y: -5)
    }

    
        @ViewBuilder
    private var compassOverlayScoped: some View {
                VStack {
                    Spacer()
                    HStack {
                        Spacer()
                        VStack(spacing: 10) {
                            MapCompass(scope: mapScope)
                            MapUserLocationButton(scope: mapScope)
                        }
                        .buttonBorderShape(.circle)
                    }
                    .padding(.trailing, 16)
                    .padding(.bottom, 24)
                }
                .opacity(selectedPeak == nil ? 1 : 0)
                .allowsHitTesting(selectedPeak == nil)
                .animation(.easeInOut(duration: 0.2), value: selectedPeak == nil)
            }
    private func resetMapHeading() {
            withAnimation(.easeInOut(duration: 0.3)) {
                cameraPosition = .camera(
                    MapCamera(centerCoordinate: mapCenterCoordinate, distance: cameraDistance, heading: 0, pitch: 0)
                )
            }
        }
        
        private func centerOnUserLocation() {
            conquestLocationManager.requestCurrentLocation { result in
                DispatchQueue.main.async {
                    switch result {
                    case .success(let location):
                        withAnimation(.easeInOut(duration: 0.8)) {
                            cameraPosition = .region(
                                MKCoordinateRegion(
                                    center: location.coordinate,
                                    span: MKCoordinateSpan(latitudeDelta: 0.02, longitudeDelta: 0.02)
                                )
                            )
                        }
                    case .failure:
                        break
                    }
                }
            }
        }

    private func selectAndMoveToPeak(_ peak: Peak) {
        isTrailInProgress = false
        searchText = ""
        isShowingResults = false
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)

        autoRouteTask?.cancel()
        autoRouteError = nil
        autoRoutingPeak = nil
        selectedPeak = peak
        weatherManager.fetchWeather(
            lat: peak.coordinate.latitude,
            lon: peak.coordinate.longitude,
            elevation: PeakElevationParser.parse(from: peak.name).map { Double($0) }
        )

        let matchingTrails = trails(for: peak)
        trailChoicesForPeak = matchingTrails
        selectedTrail = matchingTrails.first

        if let route = selectedTrail {
            // У пика есть готовый GPX-маршрут — автомаршрут не строим.
            withAnimation(.easeInOut(duration: 1.5)) {
                cameraPosition = .region(regionFitting(route.lineCoordinates))
            }
        } else {
            // Готового маршрута нет — строим автоматический через CordRouting.
            withAnimation(.easeInOut(duration: 1.5)) {
                cameraPosition = .region(
                    MKCoordinateRegion(
                        center: peak.coordinate,
                        span: MKCoordinateSpan(latitudeDelta: 0.05, longitudeDelta: 0.05)
                    )
                )
            }
            buildAutoRoute(for: peak)
        }
    }

    /// Строит два автомаршрута от двух ближайших точек входа (длинные — через базовый лагерь)
    /// и показывает их в той же карточке. Маршрут строится всегда.
    private func buildAutoRoute(for peak: Peak) {
        let starts = AutoRouteBuilder.nearestEntries(to: peak, count: 2)
        guard !starts.isEmpty else {
            autoRouteError = L10n.t("auto.unavailable")
            return
        }
        autoRoutingPeak = peak
        let peakCoord = Coordinate(lon: peak.coordinate.longitude, lat: peak.coordinate.latitude)
        // Пики ниже 4599 м рисуем линией до вершины; выше (ледниковые) — до базового лагеря.
        let drawToSummit = AutoRouteBuilder.drawsToSummit(peak)

        // Точки на каждый старт: старт → пик. Базовый лагерь не навязываем — маршрут сам идёт
        // по тропам максимально близко к вершине (конец троп и есть точка выхода).
        let routePlans: [[Coordinate]] = starts.map { start in
            [Coordinate(lon: start.coordinate.longitude, lat: start.coordinate.latitude), peakCoord]
        }

        autoRouteTask = Task {
            // Считаем оба маршрута параллельно; в фоновую задачу уходят только Sendable-данные.
            let drafts = await withTaskGroup(of: (Int, AutoRouteBuilder.RouteDraft).self) { group -> [(Int, AutoRouteBuilder.RouteDraft)] in
                for (i, waypoints) in routePlans.enumerated() {
                    group.addTask { (i, await AutoRouteBuilder.routeDraft(waypoints: waypoints, drawToSummit: drawToSummit)) }
                }
                var acc: [(Int, AutoRouteBuilder.RouteDraft)] = []
                for await result in group { acc.append(result) }
                return acc
            }

            if Task.isCancelled { return }
            guard selectedPeak?.id == peak.id else { return }

            // Собираем Trail на главном акторе.
            let built: [Trail] = drafts
                .sorted { $0.0 < $1.0 }
                .compactMap { index, draft in
                    draft.points.count >= 2 ? AutoRouteBuilder.makeTrail(peak: peak, start: starts[index], draft: draft) : nil
                }
            // Быстрый — первым; заметно более долгий маршрут не показываем.
            let trails = AutoRouteBuilder.pruneByTime(built)

            autoRoutingPeak = nil
            guard !trails.isEmpty else {
                autoRouteError = L10n.t("auto.unavailable")
                return
            }
            trailChoicesForPeak = trails
            withAnimation(.spring(response: 0.4, dampingFraction: 0.85)) {
                selectedTrail = trails.first
            }
            withAnimation(.easeInOut(duration: 1.0)) {
                // Включаем вершину в кадр — линия заканчивается на базовом лагере ниже пика.
                cameraPosition = .region(regionFitting(trails[0].lineCoordinates + [peak.coordinate]))
            }
        }
    }

    private func selectAndMoveToLandmark(_ landmark: Landmark) {
        isTrailInProgress = false
        searchText = ""
        isShowingResults = false
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)

        withAnimation(.easeInOut(duration: 1.5)) {
            cameraPosition = .region(
                MKCoordinateRegion(
                    center: landmark.coordinate,
                    span: MKCoordinateSpan(latitudeDelta: 0.05, longitudeDelta: 0.05)
                )
            )
        }
    }

    private func selectTrail(_ route: Trail) {
        selectedTrail = route
        withAnimation(.easeInOut(duration: 0.8)) {
            cameraPosition = .region(regionFitting(route.lineCoordinates))
        }
    }
    private var currentTrailIndex: Int {
        guard let selectedTrail,
              let idx = trailChoicesForPeak.firstIndex(where: { $0.id == selectedTrail.id }) else { return 0 }
        return idx
    }

    private func goToTrail(offset: Int) {
        guard !trailChoicesForPeak.isEmpty else { return }
        let newIndex = currentTrailIndex + offset
        guard trailChoicesForPeak.indices.contains(newIndex) else { return }
        selectTrailAnimated(trailChoicesForPeak[newIndex])
    }

    private func selectTrailAnimated(_ route: Trail) {
        withAnimation(.spring(response: 0.35, dampingFraction: 0.85)) {
            selectedTrail = route
        }
        withAnimation(.easeInOut(duration: 0.8)) {
            cameraPosition = .region(regionFitting(route.lineCoordinates))
        }
    }
}


struct PeakAnnotationView: View {
    let name: String
    let currentDistance: Double
    let imageName: String
    let tier: PeakTier
    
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
    
    // Округление шагом 0.1 уменьшает количество перерисовок при плавном изменении distance.
    private var textOpacity: Double {
        let raw: Double
        if currentDistance <= textFullVisibleDistance {
            raw = 1.0
        } else if currentDistance >= textHiddenDistance {
            raw = 0.0
        } else {
            let delta = textHiddenDistance - textFullVisibleDistance
            let currentPosition = currentDistance - textFullVisibleDistance
            raw = 1.0 - (currentPosition / delta)
        }
        return (raw * 10).rounded() / 10
    }
    

    private var iconSize: CGFloat {
        switch tier {
        case .major:
            return 28
        case .medium:
            return 24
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
            CordPeakIcon(imageName: imageName, size: iconSize)
                .frame(width: 40, height: 40) // область касания больше самого значка
                .contentShape(Rectangle())
                // .shadow(color: .white, radius: 5, x: 0, y: 0) // отключено ради FPS (blur на каждую аннотацию дорогой)
            
            Text(name)
                .font(.system(size: fontSize, weight: .bold))
                .padding(4)
                .foregroundColor(.white)
                .background(Color.black.opacity(0.7), in: RoundedRectangle(cornerRadius: 5))
                .opacity(textOpacity)
                .animation(.easeOut(duration: 0.15), value: textOpacity)
        }
        .animation(.easeOut(duration: 0.2), value: iconSize)
        
    }
}




struct TimingPointAnnotationView: View {
    let title: String
    let timeText: String
    let direction: CalloutLeaderDirection
    let isFocused: Bool
    let currentDistance: Double

    private let accentColor = Color(red: 0.58, green: 0.2, blue: 0.92)
    
    private let canvasWidth: CGFloat = 110
    private let canvasHeight: CGFloat = 55

    private let diagonalDX: CGFloat = 19
    private let diagonalDY: CGFloat = 12
    private let horizontalLength: CGFloat = 31

    private var anchorPoint: CGPoint { CGPoint(x: canvasWidth / 2, y: canvasHeight) }

    private var bendPoint: CGPoint {
        let sign: CGFloat = direction == .right ? 1 : -1
        return CGPoint(x: anchorPoint.x + sign * diagonalDX, y: anchorPoint.y - diagonalDY)
    }

    private var endPoint: CGPoint {
        let sign: CGFloat = direction == .right ? 1 : -1
        return CGPoint(x: bendPoint.x + sign * horizontalLength, y: bendPoint.y)
    }

    
    private let fullVisibleDistance: Double = 20000
    private let hiddenDistance: Double = 38000

    private var fadeOpacity: Double {
        let raw: Double
        if currentDistance <= fullVisibleDistance {
            raw = 1.0
        } else if currentDistance >= hiddenDistance {
            raw = 0.0
        } else {
            let delta = hiddenDistance - fullVisibleDistance
            raw = 1.0 - ((currentDistance - fullVisibleDistance) / delta)
        }
        return (raw * 10).rounded() / 10
    }

    var body: some View {
        ZStack {
            Path { path in
                path.move(to: anchorPoint)
                path.addLine(to: bendPoint)
                path.addLine(to: endPoint)
            }
            .stroke(accentColor, style: StrokeStyle(lineWidth: isFocused ? 3.2 : 2.2, lineCap: .round, lineJoin: .round))

            Circle()
                            .fill(accentColor)
                            .frame(width: isFocused ? 13 : 10, height: isFocused ? 13 : 10)
                            .overlay(Circle().stroke(Color.white, lineWidth: 1.6))
                            .position(anchorPoint)

            VStack(alignment: direction == .right ? .leading : .trailing, spacing: 1) {
                Text(title)
                    .font(.system(size: 8.5, weight: .bold))
                    .foregroundColor(.white)
                    .lineLimit(1)
                if !timeText.isEmpty {
                    Text(timeText)
                        .font(.system(size: 7, weight: .semibold))
                        .foregroundColor(.white.opacity(0.85))
                }
            }
            .padding(.horizontal, 5)
            .padding(.vertical, 2.5)
            .background(accentColor.opacity(0.92))
            .cornerRadius(4)
            .fixedSize()
            .position(x: endPoint.x + (direction == .right ? 26 : -26), y: endPoint.y)
        }
        .frame(width: canvasWidth, height: canvasHeight)
        .opacity(fadeOpacity)
        .animation(.easeOut(duration: 0.2), value: isFocused)
        .animation(.easeOut(duration: 0.25), value: fadeOpacity)
    }
}

enum CalloutLeaderDirection {
    case left
    case right
}

    struct PeakClusterAnnotationView: View {
        let hiddenCount: Int

        private var totalCount: Int { hiddenCount + 1 }

        var body: some View {
            ZStack {
                Circle()
                    .fill(Color.black.opacity(0.75))
                    .frame(width: 44, height: 44)
                    .overlay(
                        Circle().stroke(Color.white.opacity(0.35), lineWidth: 1.5)
                    )
                    .shadow(color: .black.opacity(0.4), radius: 4, x: 0, y: 2)

                Text("\(totalCount)+")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundColor(.white)
            }
        }
}

struct FavoriteButton: View {
    let isFavorite: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Image(systemName: isFavorite ? "star.fill" : "star")
                .font(.system(size: 16, weight: .bold))
                .foregroundColor(isFavorite ? Color(red: 1.0, green: 0.8, blue: 0.2) : .white.opacity(0.6))
        }
    }
}

struct PeakMapAnnotation: View {
    let item: PeakDisplayItem
    let currentDistance: Double
    let isVisible: Bool

    @State private var hasAppeared = false

    private var shownOpacity: Double {
        (hasAppeared && isVisible) ? 1 : 0
    }

    var body: some View {
        Group {
            if item.hiddenCount > 0 {
                PeakClusterAnnotationView(hiddenCount: item.hiddenCount)
            } else {
                PeakAnnotationView(
                    name: item.peak.localizedName,
                    currentDistance: currentDistance,
                    imageName: item.peak.imageName,
                    tier: item.peak.tier
                )
            }
        }
        .opacity(shownOpacity)
        .animation(.easeOut(duration: 0.25), value: shownOpacity)
        .onAppear {
            withAnimation(.easeOut(duration: 0.25)) {
                hasAppeared = true
            }
        }
    }
}
struct RouteTimeBadgeView: View {
    let text: String
    let isActive: Bool

    var body: some View {
        Text(text)
            .font(.system(size: 12, weight: .bold))
            .foregroundColor(isActive ? .white : .black)
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(isActive ? Color(red: 0.99, green: 0.29, blue: 0.0) : Color.white)
            .clipShape(Capsule())
            .shadow(color: .black.opacity(0.35), radius: 4, x: 0, y: 2)
    }
}
