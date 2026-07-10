import Foundation
import CoreBluetooth
import UserNotifications
import Combine

class AutoSOSManager: NSObject, ObservableObject {
    
    static let shared = AutoSOSManager()
    @Published var isBroadcasting = false
    
    private var centralManager: CBCentralManager!
    private var peripheralManager: CBPeripheralManager!
    private let sosServiceUUID = CBUUID(string: "A1B2C3D4-E5F6-7890-1234-567890ABCDEF")
    private var recentlyDiscovered: Set<String> = []
    
    private override init() {
        super.init()
        requestNotificationPermission()
        centralManager = CBCentralManager(delegate: self, queue: nil)
        peripheralManager = CBPeripheralManager(delegate: self, queue: nil)
    }
    
    func triggerSOS() {
        guard peripheralManager.state == .poweredOn else { return }
        let advertisementData: [String: Any] = [
            CBAdvertisementDataServiceUUIDsKey: [sosServiceUUID],
            CBAdvertisementDataLocalNameKey: "CordSOS"
        ]
        peripheralManager.startAdvertising(advertisementData)
        
        isBroadcasting = true
        print("Трансляция сигнала SOS начата")
    }
    
    func stopSOS() {
        peripheralManager.stopAdvertising()
        isBroadcasting = false
        print("Трансляция SOS остановлена")
    }
    
    private func requestNotificationPermission() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { granted, error in
            if granted { print("Разрешение на уведомления получено.") }
        }
    }
    
    private func sendSOSNotification(from deviceId: String) {
        let content = UNMutableNotificationContent()
        content.title = "ВНИМАНИЕ! Сигнал SOS!"
        content.body = "Рядом с вами кому-то нужна помощь."
        content.sound = UNNotificationSound.defaultCritical
        
        let request = UNNotificationRequest(identifier: UUID().uuidString, content: content, trigger: nil)
        UNUserNotificationCenter.current().add(request) { error in
            if let error = error { print("Ошибка отправки уведомления: \(error.localizedDescription)") }
        }
    }
}

extension AutoSOSManager: CBCentralManagerDelegate {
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
    }
}

extension AutoSOSManager: CBPeripheralManagerDelegate {
    func peripheralManagerDidUpdateState(_ peripheral: CBPeripheralManager) {}
}
