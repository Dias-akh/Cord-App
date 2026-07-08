import SwiftUI
import FirebaseCore // Импортируем модуль ядра Firebase

// Создаем делегат, который инициализирует Firebase при запуске на устройстве
class AppDelegate: NSObject, UIApplicationDelegate {
    func application(_ application: UIApplication,
                     didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey : Any]? = nil) -> Bool {
        FirebaseApp.configure()
        return true
    }
}

@main
struct CordApp: App {
    // Подключаем наш делегат к жизненному циклу SwiftUI приложения
    @UIApplicationDelegateAdaptor(AppDelegate.self) var delegate
    
    var body: some Scene {
        WindowGroup {
            // Здесь должно стоять твое стартовое вью (например, ContentView или StoreView)
            ContentView()
        }
    }
}
