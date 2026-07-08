import SwiftUI

struct ContentView: View {
    @EnvironmentObject var viewModel: AuthViewModel
    // Состояние для переключения между Входом и Регистрацией внутри гостевой зоны
    @State private var showRegistration = false

    var body: some View {
        Group {
            if viewModel.isFullyRegistered {
                // Твой главный Таб-бар приложения CORD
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
                
            } else {
                // Если пользователь не авторизован, переключаем экраны через binding
                if showRegistration {
                    RegisterView(showRegistration: $showRegistration)
                } else {
                    LoginView(showRegistration: $showRegistration)
                }
            }
        }
    }
}

#Preview {
    ContentView()
        .environmentObject(AuthViewModel())
}
