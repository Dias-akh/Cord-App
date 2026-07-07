import SwiftUI

struct ContentView: View {
    var body: some View {
        // Таб-бар
        TabView {
            // Вкладка 1: Карта
            MainMapView()
                .tabItem {
                    Label("Карта", systemImage: "map.fill")
                }
            
            // Вкладка 2: Магазин (Туры + Оборудование)
            StoreView()
                .tabItem {
                    Label("Магазин", systemImage: "cart.fill")
                }
            
            // Вкладка 3: SOS (Кнопка спасения)
            CheckListView()
                .tabItem {
                    Label("SOS", systemImage: "bolt.shield.fill")
                }
            
            // Вкладка 4: Профиль
            ProfileView()
                .tabItem {
                    Label("Профиль", systemImage: "person.fill")
                }
        }
        // Устанавливаем темную тему.
        .preferredColorScheme(.dark)
        // Задаем фирменный неоново-зеленый цвет для всех активных иконок
        .accentColor(Color(red: 0.2, green: 0.8, blue: 0.5))
    }
}
    
#Preview {
    ContentView()
}
