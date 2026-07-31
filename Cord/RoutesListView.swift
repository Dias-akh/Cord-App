import SwiftUI

enum ItemType {
    case tour
    case gear
}

struct StoreView: View {
    @ObservedObject var viewModel: AuthViewModel
    @AppStorage("appLanguage") private var appLanguage: String = AppLanguage.russian.rawValue
    @State private var selectedTab: ItemType = .tour
    @State private var searchText = ""
    
    // Состояние для хранения выбранного товара (для модального окна)
    @State private var selectedItem: MarketplaceItem? = nil
    
    // Для плавной анимации перетекания табов
    @Namespace private var activeTabNamespace
    
    // Фильтрация из Firebase по категории и по поисковому запросу
    var filteredItems: [MarketplaceItem] {
        viewModel.marketplaceItems.filter { item in
            let matchesCategory = item.category == (selectedTab == .tour ? "tour" : "gear")
            let matchesSearch = searchText.isEmpty || item.name.localizedCaseInsensitiveContains(searchText)
            return matchesCategory && matchesSearch
        }
    }
    
    var body: some View {
        ZStack {
            // ФОН приложения
            Color(red: 0.05, green: 0.05, blue: 0.05)
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
            
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(L10n.t("store.title"))
                            .font(.system(size: 28, weight: .bold))
                            .foregroundColor(.white)
                        Text(selectedTab == .tour ? L10n.t("store.toursSubtitle") : L10n.t("store.gearSubtitle"))
                            .font(.system(size: 14))
                            .foregroundColor(.white.opacity(0.5))
                    }
                    Spacer()
                }
                .padding(.horizontal, 20)
                .padding(.top, 20)
                
            
                HStack(spacing: 0) {
                    TabButton(title: L10n.t("store.services"), active: selectedTab == .tour, namespace: activeTabNamespace) {
                        hideKeyboard()
                        withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                            selectedTab = .tour
                        }
                    }
                    
                    TabButton(title: L10n.t("store.gear"), active: selectedTab == .gear, namespace: activeTabNamespace) {
                        hideKeyboard()
                        withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                            selectedTab = .gear
                        }
                    }
                }
                .padding(4)
                .background(Color.white.opacity(0.05))
                .clipShape(Capsule())
                .padding(.horizontal, 20)
                .padding(.top, 25)
                
                // ПОИСК (Liquid Glass)
                HStack {
                    Image(systemName: "magnifyingglass")
                        .foregroundColor(.white.opacity(0.4))
                    
                    TextField(L10n.t("store.search"), text: $searchText)
                        .foregroundColor(.white)
                        .accentColor(Color(red: 0.2, green: 0.8, blue: 0.5))
                    
                    if !searchText.isEmpty {
                        Button(action: { searchText = "" }) {
                            Image(systemName: "xmark.circle.fill")
                                .foregroundColor(.white.opacity(0.4))
                        }
                    }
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
                                .contentShape(Rectangle()) // Делает всю область карточки кликабельной
                                .onTapGesture {
                                    hideKeyboard()
                                    selectedItem = item // Открывает модальное окно
                                }
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 20)
                    .padding(.bottom, 100)
                }
                .scrollDismissesKeyboard(.interactively)
            }
        }
        .onAppear {
            viewModel.fetchMarketplaceItems()
        }
        .contentShape(Rectangle())
        .onTapGesture {
            hideKeyboard()
        }
        // МОДАЛЬНОЕ ОКНО ДЕТАЛЕЙ
        .sheet(item: $selectedItem) { item in
            MarketplaceDetailSheet(item: item)
        }
    }
    
    private func hideKeyboard() {
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
    }
}

// Кнопка переключателя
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

// Карточка товара
struct MarketCard: View {
    let item: MarketplaceItem
    
    var body: some View {
        HStack(spacing: 16) {
            // Иконка / Изображение
            ZStack {
                RoundedRectangle(cornerRadius: 15)
                    .fill(Color.black.opacity(0.5))
                    .frame(width: 70, height: 70)
                    .overlay(
                        RoundedRectangle(cornerRadius: 15)
                            .stroke(Color(red: 0.2, green: 0.8, blue: 0.5).opacity(0.3), lineWidth: 1)
                    )
                
                // Проверка: если URL начинается с http — грузим AsyncImage, иначе системную иконку
                if item.imageURL.hasPrefix("http") {
                    AsyncImage(url: URL(string: item.imageURL)) { image in
                        image
                            .resizable()
                            .scaledToFill()
                    } placeholder: {
                        ProgressView()
                    }
                    .frame(width: 70, height: 70)
                    .cornerRadius(15)
                } else {
                    Image(systemName: item.imageURL.isEmpty ? "mountain.2.fill" : item.imageURL)
                        .font(.system(size: 24))
                        .foregroundColor(Color(red: 0.2, green: 0.8, blue: 0.5))
                }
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
                    
                    HStack(spacing: 3) {
                        Image(systemName: "star.fill")
                            .foregroundColor(.orange)
                            .font(.system(size: 10))
                        
                        Text(String(format: "%.1f", item.rating))
                            .foregroundColor(.white.opacity(0.6))
                            .font(.system(size: 12))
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
    StoreView(viewModel: AuthViewModel())
}
