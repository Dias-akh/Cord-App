import Foundation
import CoreLocation

/// Однократное определение местоположения для поля «Старт».
///
/// Свежую (до 2 минут) последнюю точку системы берёт сразу, иначе запрашивает новую и ждёт не дольше
/// `timeout`. Если доступа к геопозиции нет или определить не удалось — `nil`.
@MainActor
final class RoutingLocationProvider: NSObject, CLLocationManagerDelegate {
    private let manager = CLLocationManager()
    private var waiters: [CheckedContinuation<CLLocation?, Never>] = []
    private var timeoutTask: Task<Void, Never>?

    static let timeout: Duration = .seconds(12)
    private static let maxCachedAge: TimeInterval = 120

    override init() {
        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyNearestTenMeters
    }

    func currentLocation() async -> CLLocation? {
        if let cached = manager.location, -cached.timestamp.timeIntervalSinceNow < Self.maxCachedAge {
            return cached
        }
        switch manager.authorizationStatus {
        case .denied, .restricted:
            return nil
        default:
            break
        }
        return await withCheckedContinuation { continuation in
            waiters.append(continuation)
            guard waiters.count == 1 else { return } // запрос уже идёт — ждём его же результата
            if manager.authorizationStatus == .notDetermined {
                manager.requestWhenInUseAuthorization() // ответ придёт в locationManagerDidChangeAuthorization
            } else {
                manager.requestLocation()
            }
            timeoutTask = Task { [weak self] in
                try? await Task.sleep(for: Self.timeout)
                guard !Task.isCancelled else { return }
                self?.finish(nil)
            }
        }
    }

    private func finish(_ location: CLLocation?) {
        timeoutTask?.cancel()
        timeoutTask = nil
        let pending = waiters
        waiters = []
        pending.forEach { $0.resume(returning: location) }
    }

    // Делегат вызывается в потоке, где создан менеджер, — это главный поток.

    nonisolated func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        let location = locations.last
        MainActor.assumeIsolated { finish(location) }
    }

    nonisolated func locationManager(_ manager: CLLocationManager, didFailWithError error: any Error) {
        // kCLErrorLocationUnknown — временная ошибка, система продолжит попытки до таймаута.
        if (error as? CLError)?.code == .locationUnknown { return }
        MainActor.assumeIsolated { finish(nil) }
    }

    nonisolated func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        let status = manager.authorizationStatus
        MainActor.assumeIsolated {
            guard !waiters.isEmpty else { return }
            switch status {
            case .authorizedWhenInUse, .authorizedAlways: self.manager.requestLocation()
            case .denied, .restricted: finish(nil)
            default: break
            }
        }
    }
}
