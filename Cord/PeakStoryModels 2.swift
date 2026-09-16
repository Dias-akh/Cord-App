

import Foundation
import CoreLocation

// MARK: - ConqueredPeak

struct ConqueredPeak: Identifiable, Codable, Equatable {
    var id: String = UUID().uuidString
    let name: String
    let elevation: Int
    let latitude: Double
    let longitude: Double
    let reachedTimestamp: Date

    var coordinate: CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }
}

// MARK: - HikeSession

struct HikeSession: Codable, Equatable {
    var peaks: [ConqueredPeak]
    var totalDistance: Double
    var totalElevationGain: Int
    var totalDuration: TimeInterval

    var isMultiPeak: Bool { peaks.count > 1 }

    static func build(from peaks: [ConqueredPeak], distance: Double, elevationGain: Int, duration: TimeInterval) -> HikeSession {
        HikeSession(
            peaks: peaks.sorted { $0.reachedTimestamp < $1.reachedTimestamp },
            totalDistance: distance,
            totalElevationGain: elevationGain,
            totalDuration: duration
        )
    }
}

// MARK: - PeakStoryDataStore

/// Лёгкое локальное хранилище покорённых пиков (UserDefaults + Codable).
/// В продакшене замените на CoreData/SwiftData, если у вас уже есть модель восхождений —
/// тогда просто адаптируйте `peaksInLast24Hours(from:)` под ваш существующий источник данных
/// (например, `viewModel.currentUserData?["conqueredPeaks"]` из ProfileView.swift).
final class PeakStoryDataStore {
    static let shared = PeakStoryDataStore()
    private let defaultsKey = "conqueredPeaksLog"

    private init() {}

    private var allPeaks: [ConqueredPeak] {
        get {
            guard let data = UserDefaults.standard.data(forKey: defaultsKey),
                  let peaks = try? JSONDecoder().decode([ConqueredPeak].self, from: data) else { return [] }
            return peaks
        }
        set {
            if let data = try? JSONEncoder().encode(newValue) {
                UserDefaults.standard.set(data, forKey: defaultsKey)
            }
        }
    }

    
    func recordPeak(_ peak: ConqueredPeak) {
        var peaks = allPeaks
        peaks.append(peak)
        allPeaks = peaks
    }
    
    func mostRecentPeak(named name: String) -> ConqueredPeak? {
        allPeaks
            .filter { $0.name == name }
            .max(by: { $0.reachedTimestamp < $1.reachedTimestamp })
    }

    
    func peaksInLast24Hours(from referenceDate: Date = Date()) -> [ConqueredPeak] {
        let cutoff = referenceDate.addingTimeInterval(-24 * 60 * 60)
        return allPeaks
            .filter { $0.reachedTimestamp >= cutoff && $0.reachedTimestamp <= referenceDate }
            .sorted { $0.reachedTimestamp < $1.reachedTimestamp }
    }
}

// MARK: - Разбор высоты из названия пика

/// Твои пики на карте (`MainMapView.swift`) не хранят высоту отдельным полем —
/// она "зашита" в название: "Пик Талгар 5017 м", "Гора Фурманова 3053м".
/// Эта утилита достаёт число из названия, если оно там есть.
enum PeakElevationParser {
    /// Возвращает высоту в метрах, найденную в названии, или nil, если чисел нет
    /// (например, "Поляна Терра" или "Большое Алматинское Озеро").
    static func parse(from name: String) -> Int? {
        let digits = name.unicodeScalars.reduce(into: "") { partial, scalar in
            if CharacterSet.decimalDigits.contains(scalar) {
                partial.unicodeScalars.append(scalar)
            } else if !partial.isEmpty {
                partial.append(" ") // разделяем группы цифр пробелом
            }
        }
        let candidates = digits
            .split(separator: " ")
            .compactMap { Int($0) }
            .filter { $0 >= 500 && $0 <= 9000 } // отсекаем случайные короткие числа

        return candidates.max()
    }
}
