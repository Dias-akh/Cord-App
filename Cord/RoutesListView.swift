import SwiftUI



enum ItemType { case tour, gear }

struct StoreView: View {
    @ObservedObject var viewModel: AuthViewModel
    @State private var selectedTab: ItemType = .tour
    @State private var searchText = ""
    
    // Для плавной анимации перетекания
    @Namespace private var activeTabNamespace
    
    let items = [
            // ТУРЫ (Услуги) - category: "tour"
            MarketplaceItem(id: "1", name: "Б. Алматинский Пик", category: "tour", price: 9500, rating: 4.8, imageURL: "mountain.2.fill"),
            MarketplaceItem(id: "2", name: "Пик Советов (4317м)", category: "tour", price: 12000, rating: 4.9, imageURL: "map.fill"),
            MarketplaceItem(id: "3", name: "Көк Жайлау", category: "tour", price: 5000, rating: 4.7, imageURL: "leaf.fill"),
            
            // ОБОРУДОВАНИЕ - category: "gear"
            MarketplaceItem(id: "4", name: "Штурмовой рюкзак 45L", category: "gear", price: 45000, rating: 4.8, imageURL: "backpack.fill"),
            MarketplaceItem(id: "5", name: "Спутниковый трекер", category: "gear", price: 120000, rating: 5.0, imageURL: "antenna.radiowaves.left.and.right"),
            MarketplaceItem(id: "6", name: "Мембранная куртка Pro", category: "gear", price: 85000, rating: 4.9, imageURL: "tshirt.fill")
        ]
    
    var filteredItems: [MarketplaceItem] {
        // Теперь фильтруем данные, которые пришли из Firebase (через viewModel)
        viewModel.marketplaceItems.filter { item in
            item.category == (selectedTab == .tour ? "tour" : "gear")
        }
    }
    
    var body: some View {
        ZStack {
            // ФОН приложения
            Color(red: 0.05, green: 0.05, blue: 0.05).ignoresSafeArea()
            
            VStack(spacing: 0) {
                // ЗАГОЛОВОК
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Маркетплейс")
                            .font(.system(size: 28, weight: .bold))
                            .foregroundColor(.white)
                        Text(selectedTab == .tour ? "Найди свой идеальный тур" : "Профессиональное снаряжение")
                            .font(.system(size: 14))
                            .foregroundColor(.white.opacity(0.5))
                    }
                    Spacer()
                }
                .padding(.horizontal, 20).padding(.top, 20)
                
                // КРУТОЙ LIQUID ПЕРЕКЛЮЧАТЕЛЬ (Вместо серого пикера)
                HStack(spacing: 0) {
                    TabButton(title: "Услуги", active: selectedTab == .tour, namespace: activeTabNamespace) {
                        hideKeyboard() // Скрываем клаву при смене табов
                        withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) { selectedTab = .tour }
                    }
                    
                    TabButton(title: "Оборудование", active: selectedTab == .gear, namespace: activeTabNamespace) {
                        hideKeyboard() // Скрываем клаву при смене табов
                        withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) { selectedTab = .gear }
                    }
                }
                .padding(4)
                .background(Color.white.opacity(0.05)) // Тонкая стеклянная подложка
                .clipShape(Capsule())
                .padding(.horizontal, 20)
                .padding(.top, 25)
                
                // ПОИСК (Liquid Glass стиль)
                HStack {
                    Image(systemName: "magnifyingglass").foregroundColor(.white.opacity(0.4))
                    TextField("Поиск по названию...", text: $searchText)
                        .foregroundColor(.white)
                        .accentColor(Color(red: 0.2, green: 0.8, blue: 0.5))
                }
                .padding(12)
                .background(RoundedRectangle(cornerRadius: 15).fill(Color.white.opacity(0.05)))
                .padding(.horizontal, 20)
                .padding(.top, 20)
                
                // СПИСОК КАРТОЧЕК
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 16) {
                        ForEach(filteredItems) { item in
                            MarketCard(item: item)
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 20)
                    .padding(.bottom, 100)
                }
                .scrollDismissesKeyboard(.interactively) // ИСПРАВЛЕНИЕ: Плавное скрытие клавиатуры при скролле списка
            }
        }
        .onAppear {
                viewModel.fetchMarketplaceItems() // Вызываем загрузку из БД
        }
        // ИСПРАВЛЕНИЕ: Скрытие клавиатуры при тапе на свободную область
        .contentShape(Rectangle())
        .onTapGesture {
            hideKeyboard()
        }
    }
    
    // Вспомогательная функция для скрытия клавиатуры
    private func hideKeyboard() {
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
    }
}

// Кнопка переключателя с эффектом скольжения
struct TabButton: View {
    let title: String
    let active: Bool
    let namespace: Namespace.ID
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 15, weight: active ? .bold : .medium))
                .foregroundColor(active ? .black : .white.opacity(0.6))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 10)
                .background {
                    if active {
                        Capsule()
                            .fill(Color(red: 0.2, green: 0.8, blue: 0.5))
                            .matchedGeometryEffect(id: "tab_shine", in: namespace)
                    }
                }
        }
    }
}

// Красивая карточка
struct MarketCard: View {
    let item: MarketplaceItem
    
    var body: some View {
        HStack(spacing: 16) {
            // Иконка в неоновом боксе
            ZStack {
                RoundedRectangle(cornerRadius: 15)
                    .fill(Color.black.opacity(0.5))
                    .frame(width: 70, height: 70)
                    .overlay(
                        RoundedRectangle(cornerRadius: 15)
                            .stroke(Color(red: 0.2, green: 0.8, blue: 0.5).opacity(0.3), lineWidth: 1)
                    )
                
                Image(systemName: item.imageURL)
                    .font(.system(size: 24))
                    .foregroundColor(Color(red: 0.2, green: 0.8, blue: 0.5))
            }
            
            VStack(alignment: .leading, spacing: 5) {
                Text(item.name)
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(.white)
                
                HStack {
                    Text("\(item.price) ₸")
                        .font(.system(size: 16))
                        .foregroundColor(Color(red: 0.2, green: 0.8, blue: 0.5))
                    
                    Spacer()
                    
                    // Рейтинг
                    HStack(spacing: 3) {
                        Image(systemName: "star.fill").foregroundColor(.orange).font(.system(size: 10))
                        Text("\(String(format: "%.1f", item.rating))").foregroundColor(.white.opacity(0.6)).font(.system(size: 12))
                    }
                }
            }
            
            Image(systemName: "chevron.right")
                .font(.system(size: 14, weight: .bold))
                .foregroundColor(.white.opacity(0.2))
        }
        .padding(15)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color.white.opacity(0.03))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .stroke(Color.white.opacity(0.05), lineWidth: 1)
        )
    }
}

#Preview {
    // Передаем экземпляр модели в конструктор
    StoreView(viewModel: AuthViewModel())
}
