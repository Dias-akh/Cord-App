import SwiftUI

struct ContentView: View {
    @EnvironmentObject var viewModel: AuthViewModel
    @EnvironmentObject var sosManager: AutoSOSManager // <- новое: подписываемся на менеджер
    @Environment(\.scenePhase) private var scenePhase // Отслеживаем состояние приложения
    @AppStorage("appLanguage") private var appLanguage: String = AppLanguage.russian.rawValue
    
    @State private var showRegistration = false
    
    // Считываем настройку Face ID из памяти устройства
    @AppStorage("isFaceIDEnabled") private var isFaceIDEnabled: Bool = false
    
    // Состояние блокировки экрана
    @State private var isLocked: Bool = false

    var body: some View {
        ZStack {
            // ОСНОВНОЙ КОНТЕНТ ПРИЛОЖЕНИЯ
            Group {
                switch viewModel.authState {
                case .checking:
                    // ЭКРАН ЗАГРУЗКИ
                    ZStack {
                        Color.black.ignoresSafeArea()
                        
                        Image("logo")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 220, height: 220)
                    }
                    
                case .authenticated:
                    TabView {
                        MainMapView()
                            .tabItem { Label(L10n.t("tab.map"), systemImage: "map.fill") }
                        
                        StoreView(viewModel: viewModel)
                            .tabItem { Label(L10n.t("tab.store"), systemImage: "cart.fill") }
                        
                        CheckListView()
                            .tabItem { Label("SOS", systemImage: "bolt.shield.fill") }
                        
                        ProfileView()
                            .tabItem { Label(L10n.t("tab.profile"), systemImage: "person.fill") }
                    }
                    .preferredColorScheme(.dark)
                    .accentColor(Color(red: 0.2, green: 0.8, blue: 0.5))
                    
                case .unauthenticated:
                    if showRegistration {
                        RegisterView(showRegistration: $showRegistration)
                    } else {
                        LoginView(showRegistration: $showRegistration)
                    }
                }
            }
            .animation(.easeInOut(duration: 0.3), value: viewModel.authState)
            
            // ЭКРАН БЛОКИРОВКИ (ОВЕРЛЕЙ)
            if isFaceIDEnabled && isLocked && viewModel.authState == .authenticated {
                BiometricLockOverlay(isLocked: $isLocked)
                    .transition(.opacity)
                    .zIndex(1) // Экран строго поверх TabView
            }
        }
        .onAppear {
            // При холодном запуске сразу блокируем экран, если Face ID включен
            if isFaceIDEnabled {
                isLocked = true
            }
        }
        .onChange(of: scenePhase) { oldPhase, newPhase in
            guard isFaceIDEnabled && viewModel.authState == .authenticated else { return }
            
            // Блокируем ТОЛЬКО при уходе в фоновый режим
            if newPhase == .background {
                isLocked = true
            }
        }
        // ПОЛНОЭКРАННОЕ ПОДТВЕРЖДЕНИЕ ПОДХВАТА SOS-СИГНАЛА
        .fullScreenCover(isPresented: $sosManager.rescueSignalReceived) {
            RescueConfirmationView {
                sosManager.rescueSignalReceived = false
            }
        }
    }
}

#Preview {
    ContentView()
        .environmentObject(AuthViewModel())
        .environmentObject(AutoSOSManager.shared)
}
