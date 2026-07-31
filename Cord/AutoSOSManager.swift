import Foundation
import CoreBluetooth
import UserNotifications
import Combine
import CoreLocation
import FirebaseFirestore
import Network

// MARK: - Модель для офлайн-очереди
struct PendingSOSSignal: Codable {
    let id: String
    let senderId: String
    let latitude: Double
    let longitude: Double
    let timestamp: Date
}

class AutoSOSManager: NSObject, ObservableObject {
    
    static let shared = AutoSOSManager()
    @Published var isBroadcasting = false
    @Published var rescueSignalReceived = false   // триггер полноэкранного попапа
    @Published var pendingSignalsCount = 0        // сколько сигналов ждут отправки
    
    // Менеджеры
    private var centralManager: CBCentralManager!
    private var peripheralManager: CBPeripheralManager!
    private let locationManager = CLLocationManager()
    
    // Сеть (для офлайн-очереди)
    private let networkMonitor = NWPathMonitor()
    private let networkQueue = DispatchQueue(label: "SOSNetworkMonitor")
    private var isOnline = false
    
    // Уникальные ключи для Bluetooth Mesh
    private let sosServiceUUID = CBUUID(string: "A1B2C3D4-E5F6-7890-1234-567890ABCDEF")
    private let locationCharUUID = CBUUID(string: "11112222-3333-4444-5555-666677778888")
    
    // Переменные состояния
    private var activePeripherals: [UUID: CBPeripheral] = [:]
    private var recentlyDiscovered: Set<String> = []
    
    private var myLastLocation: CLLocation?
    private var locationCharacteristic: CBMutableCharacteristic!
    
    // Путь к файлу офлайн-очереди на диске
    private var queueFileURL: URL {
        let dir = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        return dir.appendingPathComponent("pending_sos_signals.json")
    }
    
    private override init() {
        super.init()
        requestNotificationPermission()
        setupLocationManager()
        
        centralManager = CBCentralManager(delegate: self, queue: nil)
        peripheralManager = CBPeripheralManager(delegate: self, queue: nil)
        
        setupNetworkMonitor()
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
    
    // MARK: - Реакция на реальную передачу координат ретранслятору
    private func handleSignalRelayed() {
        guard isBroadcasting else { return } // не дублируем, если уже остановили
        rescueSignalReceived = true
        stopSOS()
    }
    
    // MARK: - Настройка GPS
    private func setupLocationManager() {
        locationManager.delegate = self
        locationManager.desiredAccuracy = kCLLocationAccuracyBest
        locationManager.requestWhenInUseAuthorization()
    }
    
    // MARK: - Сеть (офлайн-очередь)
    private func setupNetworkMonitor() {
        networkMonitor.pathUpdateHandler = { [weak self] path in
            guard let self = self else { return }
            let nowOnline = path.status == .satisfied
            DispatchQueue.main.async {
                let wasOffline = !self.isOnline
                self.isOnline = nowOnline
                if nowOnline && wasOffline {
                    print("📶 Появилась сеть — пробуем отправить накопленные сигналы")
                    self.flushPendingSignals()
                }
            }
        }
        networkMonitor.start(queue: networkQueue)
    }
    
    private func loadPendingQueue() -> [PendingSOSSignal] {
        guard let data = try? Data(contentsOf: queueFileURL),
              let queue = try? JSONDecoder().decode([PendingSOSSignal].self, from: data) else {
            return []
        }
        return queue
    }
    
    private func savePendingQueue(_ queue: [PendingSOSSignal]) {
        guard let data = try? JSONEncoder().encode(queue) else { return }
        try? data.write(to: queueFileURL, options: .atomic)
        DispatchQueue.main.async {
            self.pendingSignalsCount = queue.count
        }
    }
    
    private func saveToPendingQueue(senderId: String, latitude: Double, longitude: Double) {
        var queue = loadPendingQueue()
        let signal = PendingSOSSignal(
            id: UUID().uuidString,
            senderId: senderId,
            latitude: latitude,
            longitude: longitude,
            timestamp: Date()
        )
        queue.append(signal)
        savePendingQueue(queue)
    }
    
    private func removeFromPendingQueue(id: String) {
        var queue = loadPendingQueue()
        queue.removeAll { $0.id == id }
        savePendingQueue(queue)
    }
    
    // Можно вызывать вручную из applicationDidBecomeActive, на случай
    // если приложение было выгружено из памяти пока сеть появлялась
    func flushPendingSignals() {
        let queue = loadPendingQueue()
        guard !queue.isEmpty else { return }
        
        let db = Firestore.firestore()
        
        for signal in queue {
            let geoPoint = GeoPoint(latitude: signal.latitude, longitude: signal.longitude)
            let sosData: [String: Any] = [
                "senderId": signal.senderId,
                "rescuerId": UIDevice.current.identifierForVendor?.uuidString ?? "Unknown",
                "location": geoPoint,
                "timestamp": FieldValue.serverTimestamp(),
                "originalTimestamp": signal.timestamp,
                "status": "active"
            ]
            
            db.collection("sos_signals").addDocument(data: sosData) { [weak self] error in
                if let error = error {
                    print("Ошибка отправки \(signal.id): \(error.localizedDescription)")
                    // остаётся в очереди — попробуем при следующем flush
                } else {
                    print(" Сигнал \(signal.id) успешно отправлен")
                    self?.removeFromPendingQueue(id: signal.id)
                }
            }
        }
    }
    
    // MARK: - Уведомления
    private func requestNotificationPermission() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { granted, _ in
            if granted { print("Разрешение на уведомления получено.") }
        }
    }
    
    private func sendSOSNotification(from deviceId: String) {
        let content = UNMutableNotificationContent()
        content.title = L10n.t("sos.notificationTitle")
        content.body = L10n.t("sos.notificationBody")
        content.sound = UNNotificationSound.defaultCritical
        
        let request = UNNotificationRequest(identifier: UUID().uuidString, content: content, trigger: nil)
        UNUserNotificationCenter.current().add(request)
    }
   
    // MARK: - Firebase (Отправка данных)
    private func uploadToInternet(coordinates: String, senderId: String) {
        print(" Пытаюсь отправить в сеть данные от \(senderId). Координаты: \(coordinates)")
        
        // Разделяем строку на широту и долготу
        let coordsArray = coordinates.split(separator: ",")
        guard coordsArray.count == 2,
              let lat = Double(coordsArray[0]),
              let lon = Double(coordsArray[1]) else {
            print(" Ошибка парсинга координат")
            return
        }
        
        // 1. Всегда сначала сохраняем на диск — не теряем сигнал, даже если сети нет
        saveToPendingQueue(senderId: senderId, latitude: lat, longitude: lon)
        
        // 2. Если есть сеть прямо сейчас — сразу пробуем разослать всю очередь
        if isOnline {
            flushPendingSignals()
        } else {
            print("📴 Сети нет, координаты сохранены на диске, отправим позже")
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
                
                // Координаты реально ушли на другое устройство — фиксируем и глушим поиск
                DispatchQueue.main.async {
                    self.handleSignalRelayed()
                }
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
