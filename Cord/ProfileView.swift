import SwiftUI

struct ProfileView: View {
    // Подключаем модель для получения живых данных из Firestore
    @EnvironmentObject var viewModel: AuthViewModel
    
    // Состояния для управления экранами
    @State private var showNotifications = false
    @State private var showFriendsScreen = false // Состояние для открытия экрана друзей
    
    @State private var showSettings = false
    
    var body: some View {
        ZStack {
            // ФОН
            Color(red: 0.07, green: 0.07, blue: 0.07).ignoresSafeArea()
            
            VStack(spacing: 0) {
                // 1. ВЕРХНЯЯ ПАНЕЛЬ (Полностью идентична панели на экране SOS)
                HStack {
                    Button(action: {
                        showSettings = true
                    }) {
                        Image(systemName: "gearshape.fill")
                            .font(.system(size: 22))
                            .foregroundColor(.white.opacity(0.4))
                    }
                    
                    Spacer()
                    
                    Button(action: {
                        showNotifications = true
                    }) {
                        Image(systemName: "bell.fill")
                            .font(.system(size: 22))
                            .foregroundColor(viewModel.incomingRequests.isEmpty ? .white.opacity(0.4) : Color(red: 0.2, green: 0.8, blue: 0.5))
                    }
                }
                .padding(.horizontal, 25)
                .padding(.top, 20)
                
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 25) {
                        
                        // 2. АВАТАР И ИМЯ
                        VStack(spacing: 15) {
                            Circle()
                                .fill(Color.white.opacity(0.1))
                                .frame(width: 120, height: 120)
                                .overlay(
                                    Image(systemName: "person.fill")
                                        .font(.system(size: 50))
                                        .foregroundColor(.white.opacity(0.2))
                                )
                            
                            // Динамический никнейм из базы данных Firestore
                            Text(viewModel.currentUserData?["username"] as? String ?? "Загрузка...")
                                .font(.system(size: 24, weight: .bold))
                                .foregroundColor(.white)
                        }
                        .padding(.top, 10)
                        
                        // Извлекаем массивы из Firestore
                        let peaksArray = viewModel.currentUserData?["conqueredPeaks"] as? [String] ?? []
                        let reviewsArray = viewModel.currentUserData?["reviews"] as? [String] ?? []
                        let friendsArray = viewModel.currentUserData?["friends"] as? [String] ?? []
                        let achievementsArray = viewModel.currentUserData?["achievements"] as? [String] ?? []
                        
                        // 3. СЕТКА ПОКАЗАТЕЛЕЙ (2x2)
                        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 15) {
                            ProfileStatTile(icon: "mountain.2.fill", title: "Мои вершины", value: "\(peaksArray.count)")
                            ProfileStatTile(icon: "text.bubble.fill", title: "Отзывы", value: "\(reviewsArray.count)")
                            
                            // КЛИКАБЕЛЬНАЯ ПЛИТКА ДРУЗЕЙ
                            Button(action: {
                                showFriendsScreen = true
                            }) {
                                ProfileStatTile(icon: "person.2.fill", title: "Друзья", value: "\(friendsArray.count)")
                            }
                            .buttonStyle(PlainButtonStyle())
                            
                            ProfileStatTile(icon: "medal.fill", title: "Достижения", value: "\(achievementsArray.count) / 150")
                        }
                        .padding(.horizontal, 20)
                        
                        Divider()
                            .background(Color.white.opacity(0.1))
                            .padding(.horizontal, 40)
                            .padding(.vertical, 10)
                        
                        // 4. СЕКЦИЯ СТАТИСТИКИ
                        VStack(alignment: .leading, spacing: 20) {
                            HStack {
                                Image(systemName: "chart.bar.xaxis")
                                    .foregroundColor(Color(red: 0.2, green: 0.8, blue: 0.5))
                                Text("Статистика")
                                    .font(.system(size: 18, weight: .bold))
                                    .foregroundColor(.white)
                            }
                            
                            // Вычисляем высоту точек Y на основе количества покорённых вершин
                            let count = CGFloat(peaksArray.count)
                            let y1 = max(30, 140 - (count * 10))  // 1000м
                            let y2 = max(25, 140 - (count * 18))  // 2000м
                            let y3 = max(20, 140 - (count * 25))  // 3000м
                            let y4 = max(15, 140 - (count * 32))  // 4000м
                            
                            ZStack {
                                RoundedRectangle(cornerRadius: 20)
                                    .fill(Color.white.opacity(0.03))
                                    .frame(height: 180)
                                
                                // Автоматический расчет X под любые экраны
                                GeometryReader { geometry in
                                    let totalWidth = geometry.size.width
                                    
                                    // Делим контейнер на 4 равные колонки для идеального выравнивания по тексту
                                    let paddingOffset: CGFloat = 30
                                    let usableWidth = totalWidth - (paddingOffset * 2)
                                    let step = usableWidth / 3
                                    
                                    let x1 = paddingOffset
                                    let x2 = paddingOffset + step
                                    let x3 = paddingOffset + step * 2
                                    let x4 = paddingOffset + step * 3
                                    
                                    // Динамическая линия, идущая ровно от первой до четвертой точки
                                    Path { path in
                                        path.move(to: CGPoint(x: x1, y: y1))
                                        path.addLine(to: CGPoint(x: x2, y: y2))
                                        path.addLine(to: CGPoint(x: x3, y: y3))
                                        path.addLine(to: CGPoint(x: x4, y: y4))
                                    }
                                    .stroke(Color(red: 0.2, green: 0.8, blue: 0.5), lineWidth: 2)
                                    
                                    // Зеленые светящиеся точки строго на перекрестках
                                    ChartDot(x: x1, y: y1)
                                    ChartDot(x: x2, y: y2)
                                    ChartDot(x: x3, y: y3)
                                    ChartDot(x: x4, y: y4)
                                }
                                .frame(height: 180)
                                
                                // Текстовые подписи высот по оси X
                                VStack {
                                    Spacer()
                                    HStack {
                                        Text("1000м").frame(maxWidth: .infinity)
                                        Text("2000м").frame(maxWidth: .infinity)
                                        Text("3000м").frame(maxWidth: .infinity)
                                        Text("4000м").frame(maxWidth: .infinity)
                                    }
                                    .font(.system(size: 10))
                                    .foregroundColor(.white.opacity(0.3))
                                    .padding(.horizontal, 12)
                                    .padding(.bottom, 12)
                                }
                            }
                            .animation(.easeInOut(duration: 0.5), value: peaksArray.count)
                        }
                        .padding(.horizontal, 20)
                        
                    }
                    .padding(.bottom, 110)
                }
            }
        }
        .sheet(isPresented: $showNotifications) {
            NotificationsView()
                .environmentObject(viewModel)
        }
        .sheet(isPresented: $showFriendsScreen) {
            FriendsView()
                .environmentObject(viewModel)
        }
        .sheet(isPresented: $showSettings) { 
                    AccountSettingsView()
                        .environmentObject(viewModel)
                }
    }
}

// MARK: - Вспомогательные компоненты

struct ProfileStatTile: View {
    let icon: String
    let title: String
    let value: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 10)
                    .fill(Color.white.opacity(0.05))
                    .frame(width: 40, height: 40)
                Image(systemName: icon)
                    .foregroundColor(Color(red: 0.2, green: 0.8, blue: 0.5))
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.system(size: 14))
                    .foregroundColor(.white.opacity(0.6))
                Text(value)
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(.white)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(15)
        .background(Color.white.opacity(0.03))
        .cornerRadius(20)
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .stroke(Color.white.opacity(0.05), lineWidth: 1)
        )
    }
}

struct ChartDot: View {
    let x: CGFloat
    let y: CGFloat
    var body: some View {
        Circle()
            .fill(Color(red: 0.2, green: 0.8, blue: 0.5))
            .frame(width: 8, height: 8)
            .position(x: x, y: y)
            .shadow(color: Color(red: 0.2, green: 0.8, blue: 0.5).opacity(0.5), radius: 4)
    }
}

// MARK: - Превью
#Preview {
    let mockViewModel = AuthViewModel()
    mockViewModel.currentUserData = [
        "username": "Dias",
        "email": "dias@example.com",
        "conqueredPeaks": ["Peak1", "Peak2", "Peak3"],
        "reviews": ["Review1", "Review2", "Review3"],
        "friends": ["Chingis"],
        "achievements": ["Medal1", "Medal2"]
    ]
    mockViewModel.incomingRequests = [
        ["fromUsername": "Chingis", "fromID": "123", "id": "req1"]
    ]
    
    return ProfileView()
        .environmentObject(mockViewModel)
}
