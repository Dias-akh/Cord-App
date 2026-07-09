import SwiftUI

struct ContentView: View {
    @EnvironmentObject var viewModel: AuthViewModel
    @State private var showRegistration = false

    var body: some View {
        Group {
            switch viewModel.authState {
            case .checking:
                // ЭКРАН ЗАГРУЗКИ
                ZStack {
                    Color.black.ignoresSafeArea()
                    
                    Image("logo")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 220, height: 220) // Увеличили логотип для объема
                }
                
            case .authenticated:
                TabView {
                    MainMapView()
                        .tabItem { Label("Карта", systemImage: "map.fill") }
                    
                    StoreView()
                        .tabItem { Label("Магазин", systemImage: "cart.fill") }
                    
                    CheckListView()
                        .tabItem { Label("SOS", systemImage: "bolt.shield.fill") }
                    
                    ProfileView()
                        .tabItem { Label("Профиль", systemImage: "person.fill") }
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
    }
}
#Preview {
    ContentView()
        .environmentObject(AuthViewModel())
}
