import CoreLocation
import Foundation
import SwiftUI


// ==========================================
// 5. МЕНЕДЖЕР ГЕОПОЗИЦИИ
// ==========================================
class LocationManager: NSObject, ObservableObject, CLLocationManagerDelegate{
    private let manager = CLLocationManager()
    
    override init() {
        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyBest
        // Запрашиваем разрешение при использовании приложения
        manager.requestWhenInUseAuthorization()
        manager.startUpdatingLocation()
    }
}
