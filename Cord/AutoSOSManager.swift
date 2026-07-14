import Foundation
import CoreBluetooth
import UserNotifications
import Combine
import CoreLocation
import FirebaseFirestore

class AutoSOSManager: NSObject, ObservableObject {
    
    static let shared = AutoSOSManager()
    @Published var isBroadcasting = false
    
    // Менеджеры
    private var centralManager: CBCentralManager!
    private var peripheralManager: CBPeripheralManager!
    private let locationManager = CLLocationManager()
    
    // Уникальные ключи для Bluetooth Mesh
    private let sosServiceUUID = CBUUID(string: "A1B2C3D4-E5F6-7890-1234-567890ABCDEF")
    private let locationCharUUID = CBUUID(string: "11112222-3333-4444-5555-666677778888")
    
    // Переменные состояния
    private var activePeripherals: [UUID: CBPeripheral] = [:]
    private var recentlyDiscovered: Set<String> = []
    
    private var myLastLocation: CLLocation?
    private var locationCharacteristic: CBMutableCharacteristic!
    
    private override init() {
        super.init()
        requestNotificationPermission()
        setupLocationManager()
        
        centralManager = CBCentralManager(delegate: self, queue: nil)
        peripheralManager = CBPeripheralManager(delegate: self, queue: nil)
    }
    
    
    // MARK: - Управление сигналом SOS типо Раздачи
    func triggerSOS() {
        guard peripheralManager.state == .poweredOn else {
            print("Bluetooth peripheral не готов, состояние: \(peripheralManager.state.rawValue)")
            return
        }
        
        locationManager.startUpdatingLocation() // Начинаем искать свои координаты
        
        let advertisementData: [String: Any] = [
            CBAdvertisementDataServiceUUIDsKey: [sosServiceUUID],
            CBAdvertisementDataLocalNameKey: "CordSOS"
        ]
        peripheralManager.startAdvertising(advertisementData)
        
        isBroadcasting = true
        print("Трансляция сигнала SOS и координат начата")
    }
    
    func stopSOS() {
        peripheralManager.stopAdvertising()
        locationManager.stopUpdatingLocation()
        
        isBroadcasting = false
        print(" Трансляция SOS остановлена")
    }
    
    // MARK: - Настройка GPS
    private func setupLocationManager() {
        locationManager.delegate = self
        locationManager.desiredAccuracy = kCLLocationAccuracyBest
        locationManager.requestWhenInUseAuthorization()
    }
    
    // MARK: - Уведомления
    private func requestNotificationPermission() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { granted, _ in
            if granted { print("Разрешение на уведомления получено.") }
        }
    }
    
    private func sendSOSNotification(from deviceId: String) {
        let content = UNMutableNotificationContent()
        content.title = "ВНИМАНИЕ! Сигнал SOS!"
        content.body = "Рядом с вами кому-то нужна помощь."
        content.sound = UNNotificationSound.defaultCritical
        
        let request = UNNotificationRequest(identifier: UUID().uuidString, content: content, trigger: nil)
        UNUserNotificationCenter.current().add(request)
    }
   
    // MARK: - Firebase (Отправка данных)
    private func uploadToInternet(coordinates: String, senderId: String) {
        print(" Пытаюсь отправить в сеть данные от \(senderId). Координаты: \(coordinates)")
        
        let db = Firestore.firestore()
        
        // Разделяем строку на широту и долготу
        let coordsArray = coordinates.split(separator: ",")
        guard coordsArray.count == 2,
              let lat = Double(coordsArray[0]),
              let lon = Double(coordsArray[1]) else {
            print(" Ошибка парсинга координат")
            return
        }
        
        let geoPoint = GeoPoint(latitude: lat, longitude: lon)
        
        let sosData: [String: Any] = [
            "senderId": senderId,
            "rescuerId": UIDevice.current.identifierForVendor?.uuidString ?? "Unknown",
            "location": geoPoint,
            "timestamp": FieldValue.serverTimestamp(),
            "status": "active"
        ]
        
        // Отправка в Firestore
        db.collection("sos_signals").addDocument(data: sosData) { error in
            if let error = error {
                print("Ошибка отправки в Firebase: \(error.localizedDescription)")
            } else {
                print(" ДАННЫЕ УСПЕШНО ДОСТАВЛЕНЫ В FIREBASE!")
            }
        }
    }
}

// MARK: - CoreLocation (Обновление GPS)
extension AutoSOSManager: CLLocationManagerDelegate {
    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        myLastLocation = locations.last
    }
}

// MARK: - Маячок (Отдаем координаты)
extension AutoSOSManager: CBPeripheralManagerDelegate {
    func peripheralManagerDidUpdateState(_ peripheral: CBPeripheralManager) {
        if peripheral.state == .poweredOn {
            locationCharacteristic = CBMutableCharacteristic(
                type: locationCharUUID,
                properties: [.read],
                value: nil,
                permissions: [.readable]
            )
            let service = CBMutableService(type: sosServiceUUID, primary: true)
            service.characteristics = [locationCharacteristic]
            peripheralManager.add(service)
        }
    }
    func peripheralManager(_ peripheral: CBPeripheralManager, didAdd service: CBService, error: Error?) {
            if let error = error {
                print(" Не удалось добавить сервис: \(error.localizedDescription)")
            } else {
                print(" Сервис успешно зарегистрирован")
            }
        }
    
    func peripheralManager(_ peripheral: CBPeripheralManager, didReceiveRead request: CBATTRequest) {
        if request.characteristic.uuid == locationCharUUID {
            if let loc = myLastLocation {
                let coords = "\(loc.coordinate.latitude),\(loc.coordinate.longitude)"
                request.value = coords.data(using: .utf8)
                peripheralManager.respond(to: request, withResult: .success)
            } else {
                peripheralManager.respond(to: request, withResult: .unlikelyError)
            }
        }
    }
}

// MARK: - Локатор (Ищем, подключаемся, качаем, отправляем)
extension AutoSOSManager: CBCentralManagerDelegate, CBPeripheralDelegate {
    func centralManagerDidUpdateState(_ central: CBCentralManager) {
        if central.state == .poweredOn {
            centralManager.scanForPeripherals(withServices: [sosServiceUUID], options: [CBCentralManagerScanOptionAllowDuplicatesKey: true])
        }
    }
    
    func centralManager(_ central: CBCentralManager, didDiscover peripheral: CBPeripheral, advertisementData: [String : Any], rssi RSSI: NSNumber) {
        let deviceId = peripheral.identifier.uuidString
        
        if !recentlyDiscovered.contains(deviceId) {
            recentlyDiscovered.insert(deviceId)
            sendSOSNotification(from: deviceId)
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 120) {
                self.recentlyDiscovered.remove(deviceId)
            }
        }
        guard peripheral.state == .disconnected else { return }
        
        // Подключаемся, чтобы забрать координаты
        activePeripherals[peripheral.identifier] = peripheral
        centralManager.connect(peripheral, options: nil)
    }
    
    func centralManager(_ central: CBCentralManager, didConnect peripheral: CBPeripheral) {
        peripheral.delegate = self
        peripheral.discoverServices([sosServiceUUID])
    }
    func centralManager(_ central: CBCentralManager, didFailToConnect peripheral: CBPeripheral, error: Error?) {
        print("Не удалось подключиться к \(peripheral.identifier): \(error?.localizedDescription ?? "неизвестная ошибка")")
        activePeripherals.removeValue(forKey: peripheral.identifier)
    }
    func peripheral(_ peripheral: CBPeripheral, didDiscoverServices error: Error?) {
        if let service = peripheral.services?.first(where: { $0.uuid == sosServiceUUID }) {
            peripheral.discoverCharacteristics([locationCharUUID], for: service)
        }
    }
    
    func peripheral(_ peripheral: CBPeripheral, didDiscoverCharacteristicsFor service: CBService, error: Error?) {
        if let char = service.characteristics?.first(where: { $0.uuid == locationCharUUID }) {
            peripheral.readValue(for: char) // Скачиваем координаты
        }
    }
    
    func peripheral(_ peripheral: CBPeripheral, didUpdateValueFor characteristic: CBCharacteristic, error: Error?) {
        if characteristic.uuid == locationCharUUID,
           let data = characteristic.value,
           let coords = String(data: data, encoding: .utf8) {
            
            let senderId = peripheral.identifier.uuidString
            print("📍 Скачаны координаты: \(coords) от \(senderId)")
            
            // Запускаем ту самую функцию отправки в базу!
            uploadToInternet(coordinates: coords, senderId: senderId)
            
            // Отключаемся
            centralManager.cancelPeripheralConnection(peripheral)
        }
    }
    
    func centralManager(_ central: CBCentralManager, didDisconnectPeripheral peripheral: CBPeripheral, error: Error?) {
        activePeripherals.removeValue(forKey: peripheral.identifier)
    }
}
extension AutoSOSManager: UNUserNotificationCenterDelegate {
    func userNotificationCenter(_ center: UNUserNotificationCenter,
                                 willPresent notification: UNNotification,
                                 withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
        completionHandler([.banner, .sound, .badge])
    }
}
