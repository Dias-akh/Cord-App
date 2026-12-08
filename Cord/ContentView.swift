import SwiftUI

struct ContentView: View {
    @EnvironmentObject var viewModel: AuthViewModel
    @EnvironmentObject var sosManager: AutoSOSManager
    @Environment(\.scenePhase) private var scenePhase
    @AppStorage("appLanguage") private var appLanguage: String = AppLanguage.russian.rawValue
    
    @State private var showRegistration = false
    @AppStorage("isFaceIDEnabled") private var isFaceIDEnabled: Bool = false
    @State private var isLocked: Bool = false

    var body: some View {
        ZStack {
            
            Group {
                switch viewModel.authState {
                case .checking:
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

                        RoutePlannerScreen()
                            .tabItem { Label(L10n.t("routing.tab"), systemImage: "point.topleft.down.to.point.bottomright.curvepath") }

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
            if isFaceIDEnabled && isLocked && viewModel.authState == .authenticated {
                BiometricLockOverlay(isLocked: $isLocked)
                    .transition(.opacity)
                    .zIndex(1)
            }
        }
        .onAppear {
            if isFaceIDEnabled {
                isLocked = true
            }
        }
        .onChange(of: scenePhase) { oldPhase, newPhase in
            guard isFaceIDEnabled && viewModel.authState == .authenticated else { return }
            
            if newPhase == .background {
                isLocked = true
            }
        }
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
