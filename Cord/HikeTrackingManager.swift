
import Foundation
import CoreLocation
import Combine

@MainActor
final class HikeTrackingManager: NSObject, ObservableObject {
    static let shared = HikeTrackingManager()

    @Published private(set) var isTracking: Bool = false
    @Published private(set) var distanceMeters: Double = 0
    @Published private(set) var elevationGainMeters: Double = 0
    @Published private(set) var duration: TimeInterval = 0
    
    
    @Published private(set) var currentAltitude: Double?

    private let locationManager = CLLocationManager()
    private var lastLocation: CLLocation?
    private var startDate: Date?
    private var durationTimer: Timer?

    private(set) var recordedPath: [CLLocationCoordinate2D] = []

    private override init() {
        super.init()
        locationManager.delegate = self
        locationManager.desiredAccuracy = kCLLocationAccuracyBest
        locationManager.activityType = .fitness
        locationManager.pausesLocationUpdatesAutomatically = false

       
        if let modes = Bundle.main.object(forInfoDictionaryKey: "UIBackgroundModes") as? [String],
           modes.contains("location") {
            locationManager.allowsBackgroundLocationUpdates = true
        }
    }

    // MARK: - Управление треком

    func startTracking() {
        requestAuthorizationIfNeeded()
        guard !isTracking else { return }

        reset()
        isTracking = true
        startDate = Date()
        locationManager.startUpdatingLocation()
        startDurationTimer()
    }

    func pauseTracking() {
        isTracking = false
        locationManager.stopUpdatingLocation()
        durationTimer?.invalidate()
    }

    
    func resumeTracking() {
        guard startDate != nil else {
            startTracking()
            return
        }
        isTracking = true
        locationManager.startUpdatingLocation()
        startDurationTimer()
    }

    func stopAndReset() {
        isTracking = false
        locationManager.stopUpdatingLocation()
        durationTimer?.invalidate()
        reset()
    }

    private func reset() {
        distanceMeters = 0
        elevationGainMeters = 0
        duration = 0
        lastLocation = nil
        startDate = nil
        currentAltitude = nil
        recordedPath = []
    }

    // MARK: - Авторизация

    private func requestAuthorizationIfNeeded() {
        switch locationManager.authorizationStatus {
        case .notDetermined:
            locationManager.requestWhenInUseAuthorization()
        default:
            break
        }
    }

    // MARK: - Таймер продолжительности

    private func startDurationTimer() {
        durationTimer?.invalidate()
        durationTimer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] _ in
            guard let self, let start = self.startDate else { return }
            Task { @MainActor in
                self.duration = Date().timeIntervalSince(start)
            }
        }
    }

    // MARK: - Обработка новых точек

    private func processNewLocation(_ location: CLLocation) {
        
        guard location.horizontalAccuracy >= 0, location.horizontalAccuracy < 50 else { return }

        currentAltitude = location.altitude
        recordedPath.append(location.coordinate)

        if let last = lastLocation {
            let delta = location.distance(from: last)
            
            if delta > 3 {
                distanceMeters += delta
            }

            let altitudeDelta = location.altitude - last.altitude
            if altitudeDelta > 0.5 {
                elevationGainMeters += altitudeDelta
            }
        }

        lastLocation = location
    }
}

// MARK: - CLLocationManagerDelegate

extension HikeTrackingManager: CLLocationManagerDelegate {
    nonisolated func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        Task { @MainActor in
            for location in locations {
                self.processNewLocation(location)
            }
        }
    }

    nonisolated func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        print("HikeTrackingManager: ошибка получения локации — \(error)")
    }
}
