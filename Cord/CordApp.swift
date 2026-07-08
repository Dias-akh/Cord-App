import SwiftUI
import FirebaseCore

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
    
    // Создаем экземпляр модели авторизации для всего приложения
    @StateObject private var authViewModel = AuthViewModel()
    
    var body: some Scene {
        WindowGroup {
            // Главным экраном ВСЕГДА должен быть ContentView
            ContentView()
                .environmentObject(authViewModel) // Пробрасываем модель во все дочерние View
        }
    }
}
