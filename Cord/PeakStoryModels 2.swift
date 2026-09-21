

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
    var sessionDistance: Double = 0
    var sessionElevationGain: Int = 0
    var sessionDuration: TimeInterval = 0

    var coordinate: CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }

    init(
        id: String = UUID().uuidString,
        name: String,
        elevation: Int,
        latitude: Double,
        longitude: Double,
        reachedTimestamp: Date,
        sessionDistance: Double = 0,
        sessionElevationGain: Int = 0,
        sessionDuration: TimeInterval = 0
    ) {
        self.id = id
        self.name = name
        self.elevation = elevation
        self.latitude = latitude
        self.longitude = longitude
        self.reachedTimestamp = reachedTimestamp
        self.sessionDistance = sessionDistance
        self.sessionElevationGain = sessionElevationGain
        self.sessionDuration = sessionDuration
    }
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decodeIfPresent(String.self, forKey: .id) ?? UUID().uuidString
        name = try container.decode(String.self, forKey: .name)
        elevation = try container.decode(Int.self, forKey: .elevation)
        latitude = try container.decode(Double.self, forKey: .latitude)
        longitude = try container.decode(Double.self, forKey: .longitude)
        reachedTimestamp = try container.decode(Date.self, forKey: .reachedTimestamp)
        sessionDistance = try container.decodeIfPresent(Double.self, forKey: .sessionDistance) ?? 0
        sessionElevationGain = try container.decodeIfPresent(Int.self, forKey: .sessionElevationGain) ?? 0
        sessionDuration = try container.decodeIfPresent(TimeInterval.self, forKey: .sessionDuration) ?? 0
    }

    private enum CodingKeys: String, CodingKey {
        case id, name, elevation, latitude, longitude, reachedTimestamp
        case sessionDistance, sessionElevationGain, sessionDuration
    }
}

// MARK: - HikeSession

struct HikeSession: Codable, Equatable {
    var peaks: [ConqueredPeak]
    var totalDistance: Double
    var totalElevationGain: Int
    var totalDuration: TimeInterval

    var isMultiPeak: Bool { peaks.count > 1 }

    static func build(from peaks: [ConqueredPeak]) -> HikeSession {
        let sorted = peaks.sorted { $0.reachedTimestamp < $1.reachedTimestamp }
        let last = sorted.last
        let elevationFromNames = sorted.reduce(0) { $0 + $1.elevation }

        return HikeSession(
            peaks: sorted,
            totalDistance: last?.sessionDistance ?? 0,
            totalElevationGain: max(elevationFromNames, last?.sessionElevationGain ?? 0),
            totalDuration: last?.sessionDuration ?? 0
        )
    
    }
}

// MARK: - PeakStoryDataStore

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

enum PeakElevationParser {
   
    static func parse(from name: String) -> Int? {
        let digits = name.unicodeScalars.reduce(into: "") { partial, scalar in
            if CharacterSet.decimalDigits.contains(scalar) {
                partial.unicodeScalars.append(scalar)
            } else if !partial.isEmpty {
                partial.append(" ")
            }
        }
        let candidates = digits
            .split(separator: " ")
            .compactMap { Int($0) }
            .filter { $0 >= 500 && $0 <= 9000 }

        return candidates.max()
    }
}
