import SwiftUI

struct ProfileView: View {
    @EnvironmentObject var viewModel: AuthViewModel
    @AppStorage("appLanguage") private var appLanguage: String = AppLanguage.russian.rawValue
    
    // Состояния для управления экранами
    @State private var showNotifications = false
    @State private var showSettings = false
    
    // Состояния для открытия экранов статистики
    @State private var showFriendsScreen = false
    @State private var showPeaksScreen = false
    @State private var showReviewsScreen = false
    @State private var showAchievementsScreen = false
    @State private var showFavoritesScreen = false
    
    var body: some View {
        ZStack {
            Color(red: 0.07, green: 0.07, blue: 0.07).ignoresSafeArea()
            
            VStack(spacing: 0) {
                HStack {
                    Button(action: { showSettings = true }) {
                        Image(systemName: "gearshape.fill")
                            .font(.system(size: 22))
                            .foregroundColor(.white.opacity(0.4))
                    }
                    
                    Spacer()
                    
                    Button(action: { showNotifications = true }) {
                        let hasNotifications = !viewModel.incomingRequests.isEmpty
                        
                        ZStack(alignment: .topTrailing) {
                            Image(systemName: "bell.fill")
                                .font(.system(size: 22))
                                .foregroundColor(hasNotifications ? Color(red: 0.2, green: 0.8, blue: 0.5) : .white.opacity(0.4))
                            
                            if hasNotifications {
                                Circle()
                                    .fill(Color(red: 0.2, green: 0.8, blue: 0.5))
                                    .frame(width: 8, height: 8)
                                    .offset(x: 2, y: -2)
                            }
                        }
                    }
                }
                .padding(.horizontal, 25)
                .padding(.top, 20)
                
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 25) {
                        
                        // АВАТАР И ИМЯ
                        VStack(spacing: 15) {
                            Circle()
                                .fill(Color.white.opacity(0.1))
                                .frame(width: 120, height: 120)
                                .overlay(
                                    Image(systemName: "person.fill")
                                        .font(.system(size: 50))
                                        .foregroundColor(.white.opacity(0.2))
                                )
                            
                            Text(viewModel.currentUserData?["username"] as? String ?? L10n.t("common.loading"))
                                .font(.system(size: 24, weight: .bold))
                                .foregroundColor(.white)
                        }
                        .padding(.top, 10)
                        
                        let peaksArray = viewModel.currentUserData?["conqueredPeaks"] as? [String] ?? []
                        let reviewsArray = viewModel.currentUserData?["reviews"] as? [String] ?? []
                        let friendsArray = viewModel.currentUserData?["friends"] as? [String] ?? []
                        let achievementsArray = viewModel.currentUserData?["achievements"] as? [String] ?? []
                        let favoritesArray = viewModel.currentUserData?["favoritePeaks"] as? [String] ?? []
                        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 15) {
                            
                            Button(action: { showPeaksScreen = true }) {
                                ProfileStatCard(icon: "mountain.2.fill", title: L10n.t("profile.myPeaks"), value: "\(peaksArray.count)")
                            }
                            .buttonStyle(PlainButtonStyle())
                            
                            Button(action: { showReviewsScreen = true }) {
                                ProfileStatCard(icon: "text.bubble.fill", title: L10n.t("profile.reviews"), value: "\(reviewsArray.count)")
                            }
                            .buttonStyle(PlainButtonStyle())
                            
                            Button(action: { showFriendsScreen = true }) {
                                ProfileStatCard(icon: "person.2.fill", title: L10n.t("profile.friends"), value: "\(friendsArray.count)")
                            }
                            .buttonStyle(PlainButtonStyle())
                            
                            Button(action: { showAchievementsScreen = true }) {
                                ProfileStatCard(icon: "medal.fill", title: L10n.t("profile.achievements"), value: "\(achievementsArray.count) / 150")
                            }
                            .buttonStyle(PlainButtonStyle())
                            Button(action: { showFavoritesScreen = true }) {
                                ProfileStatCard(icon: "star.fill", title: L10n.t("profile.wishlist"), value: "\(favoritesArray.count)")
                            }
                            .buttonStyle(PlainButtonStyle())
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
                                Text(L10n.t("profile.statistics"))
                                    .font(.system(size: 18, weight: .bold))
                                    .foregroundColor(.white)
                            }
                            
                            let count = CGFloat(peaksArray.count)
                            let y1 = max(30, 140 - (count * 10))
                            let y2 = max(25, 140 - (count * 18))
                            let y3 = max(20, 140 - (count * 25))
                            let y4 = max(15, 140 - (count * 32))
                            
                            ZStack {
                                RoundedRectangle(cornerRadius: 20)
                                    .fill(Color.white.opacity(0.03))
                                    .frame(height: 180)
                                
                                GeometryReader { geometry in
                                    let totalWidth = geometry.size.width
                                    let paddingOffset: CGFloat = 30
                                    let usableWidth = totalWidth - (paddingOffset * 2)
                                    let step = usableWidth / 3
                                    
                                    let x1 = paddingOffset
                                    let x2 = paddingOffset + step
                                    let x3 = paddingOffset + step * 2
                                    let x4 = paddingOffset + step * 3
                                    
                                    Path { path in
                                        path.move(to: CGPoint(x: x1, y: y1))
                                        path.addLine(to: CGPoint(x: x2, y: y2))
                                        path.addLine(to: CGPoint(x: x3, y: y3))
                                        path.addLine(to: CGPoint(x: x4, y: y4))
                                    }
                                    .stroke(Color(red: 0.2, green: 0.8, blue: 0.5), lineWidth: 2)
                                    
                                    ChartDot(x: x1, y: y1)
                                    ChartDot(x: x2, y: y2)
                                    ChartDot(x: x3, y: y3)
                                    ChartDot(x: x4, y: y4)
                                }
                                .frame(height: 180)
                                
                                VStack {
                                    Spacer()
                                    HStack {
                                        Text(AppLanguage.current == .english ? "1000 m" : "1000м").frame(maxWidth: .infinity)
                                        Text(AppLanguage.current == .english ? "2000 m" : "2000м").frame(maxWidth: .infinity)
                                        Text(AppLanguage.current == .english ? "3000 m" : "3000м").frame(maxWidth: .infinity)
                                        Text(AppLanguage.current == .english ? "4000 m" : "4000м").frame(maxWidth: .infinity)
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
        .sheet(isPresented: $showSettings) {
            AccountSettingsView()
                .environmentObject(viewModel)
        }
        .sheet(isPresented: $showFriendsScreen) {
            FriendsView()
                .environmentObject(viewModel)
        }
        .sheet(isPresented: $showPeaksScreen) {
            PeaksView()
                .environmentObject(viewModel)
        }
        .sheet(isPresented: $showReviewsScreen) {
            ReviewsView()
                .environmentObject(viewModel)
        }
        .sheet(isPresented: $showAchievementsScreen) {
            AchievementsView()
                .environmentObject(viewModel)
        }
        .sheet(isPresented: $showFavoritesScreen) {
            FavoritesView()
                .environmentObject(viewModel)
        }
    }
}


// MARK: ВСПОРЕЗАТЕЛЬНЫЕ КОМПОНЕНТЫ И ЭКРАНЫ

/// Компонент для отображения точки на графике
struct ChartDot: View {
    var x: CGFloat
    var y: CGFloat
    
    var body: some View {
        Circle()
            .fill(Color(red: 0.2, green: 0.8, blue: 0.5))
            .frame(width: 8, height: 8)
            .position(x: x, y: y)
    }
}

// MARK: - ЭКРАНЫ С КНОПКОЙ НАЗАД СВЕРХУ СЛЕВА

/// Экран "Мои открытия"
struct PeaksView: View {
    @EnvironmentObject var viewModel: AuthViewModel
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        ZStack {
            Color(red: 0.07, green: 0.07, blue: 0.07).ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Верхняя панель с кнопкой «Назад»
                HStack {
                    Button(action: { dismiss() }) {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(.white)
                            .frame(width: 38, height: 38)
                            .background(Color.white.opacity(0.08))
                            .clipShape(Circle())
                    }
                    Spacer()
                }
                .padding(.horizontal, 20)
                .padding(.top, 20)
                
                let conqueredPeaks = viewModel.conqueredPeakNames
                
                if conqueredPeaks.isEmpty {
                    Spacer()
                    
                    VStack(spacing: 14) {
                        Image(systemName: "mountain.2.fill")
                            .font(.system(size: 46))
                            .foregroundColor(Color(red: 0.2, green: 0.8, blue: 0.5))
                        
                        Text(L10n.t("profile.noPeaks"))
                            .font(.headline)
                            .foregroundColor(.white)
                        
                        Text(L10n.t("profile.noPeaksMessage"))
                            .font(.subheadline)
                            .multilineTextAlignment(.center)
                            .foregroundColor(.white.opacity(0.55))
                            .padding(.horizontal, 32)
                    }
                    
                    Spacer()
                } else {
                    ScrollView(showsIndicators: false) {
                        VStack(spacing: 12) {
                            ForEach(conqueredPeaks, id: \.self) { peakName in
                                HStack(spacing: 12) {
                                    ZStack {
                                        RoundedRectangle(cornerRadius: 10)
                                            .fill(Color(red: 0.2, green: 0.8, blue: 0.5).opacity(0.16))
                                            .frame(width: 42, height: 42)
                                        
                                        Image(systemName: "mountain.2.fill")
                                            .font(.system(size: 18))
                                            .foregroundColor(Color(red: 0.2, green: 0.8, blue: 0.5))
                                    }
                                    
                                    Text(peakName.localizedPlaceName)
                                        .font(.system(size: 16, weight: .semibold))
                                        .foregroundColor(.white)
                                        .frame(maxWidth: .infinity, alignment: .leading)
                                        .lineLimit(2)
                                    
                                    Image(systemName: "checkmark.seal.fill")
                                        .foregroundColor(Color(red: 0.2, green: 0.8, blue: 0.5))
                                }
                                .padding(14)
                                .background(Color.white.opacity(0.04))
                                .cornerRadius(16)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 16)
                                        .stroke(Color.white.opacity(0.06), lineWidth: 1)
                                )
                            }
                        }
                        .padding(.horizontal, 20)
                        .padding(.top, 24)
                        .padding(.bottom, 40)
                    }
                }
            }
        }
    }
}

/// Экран "Список желаний"
struct FavoritesView: View {
    @EnvironmentObject var viewModel: AuthViewModel
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        ZStack {
            Color(red: 0.07, green: 0.07, blue: 0.07).ignoresSafeArea()
            
            VStack(spacing: 0) {
                HStack {
                                    Button(action: { dismiss() }) {
                                        Image(systemName: "chevron.left")
                                            .font(.system(size: 18, weight: .semibold))
                                            .foregroundColor(.white)
                                            .frame(width: 38, height: 38)
                                            .background(Color.white.opacity(0.08))
                                            .clipShape(Circle())
                                    }
                                    
                                    Spacer()
                                    
                                    Text(L10n.t("profile.wishlist"))
                                        .font(.system(size: 18, weight: .bold))
                                        .foregroundColor(.white)
                                    
                                    Spacer()
                                    Color.clear
                                        .frame(width: 38, height: 38)
                                }
                                .padding(.horizontal, 20)
                                .padding(.top, 20)
                
                let favoritePeaks = viewModel.favoritePeakNames
                
                if favoritePeaks.isEmpty {
                    Spacer()
                    VStack(spacing: 14) {
                        Image(systemName: "star.fill")
                            .font(.system(size: 46))
                            .foregroundColor(Color(red: 1.0, green: 0.8, blue: 0.2))
                        Text(L10n.t("profile.noWishlist"))
                            .font(.headline)
                            .foregroundColor(.white)
                        Text(L10n.t("profile.noWishlistMessage"))
                            .font(.subheadline)
                            .multilineTextAlignment(.center)
                            .foregroundColor(.white.opacity(0.55))
                            .padding(.horizontal, 32)
                    }
                    Spacer()
                } else {
                    ScrollView(showsIndicators: false) {
                        VStack(spacing: 12) {
                            ForEach(favoritePeaks, id: \.self) { peakName in
                                HStack(spacing: 12) {
                                    ZStack {
                                        RoundedRectangle(cornerRadius: 10)
                                            .fill(Color(red: 1.0, green: 0.8, blue: 0.2).opacity(0.16))
                                            .frame(width: 42, height: 42)
                                        Image(systemName: "star.fill")
                                            .font(.system(size: 18))
                                            .foregroundColor(Color(red: 1.0, green: 0.8, blue: 0.2))
                                    }
                                    
                                    Text(peakName.localizedPlaceName)
                                        .font(.system(size: 16, weight: .semibold))
                                        .foregroundColor(.white)
                                        .frame(maxWidth: .infinity, alignment: .leading)
                                        .lineLimit(2)
                                    
                                    Button(action: {
                                        viewModel.toggleFavorite(peakName) { _, _ in }
                                    }) {
                                        Image(systemName: "xmark.circle.fill")
                                            .foregroundColor(.white.opacity(0.4))
                                    }
                                }
                                .padding(14)
                                .background(Color.white.opacity(0.04))
                                .cornerRadius(16)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 16)
                                        .stroke(Color.white.opacity(0.06), lineWidth: 1)
                                )
                            }
                        }
                        .padding(.horizontal, 20)
                        .padding(.top, 24)
                        .padding(.bottom, 40)
                    }
                }
            }
        }
    }
}

/// Экран "Отзывы"
struct ReviewsView: View {
    @EnvironmentObject var viewModel: AuthViewModel
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        ZStack {
            Color(red: 0.07, green: 0.07, blue: 0.07).ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Верхняя панель с кнопкой «Назад»
                HStack {
                    Button(action: { dismiss() }) {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(.white)
                            .frame(width: 38, height: 38)
                            .background(Color.white.opacity(0.08))
                            .clipShape(Circle())
                    }
                    Spacer()
                }
                .padding(.horizontal, 20)
                .padding(.top, 20)
                
                Spacer()
                
                Text(L10n.t("profile.reviewsScreen"))
                    .foregroundColor(.white)
                    .font(.title2)
                
                Spacer()
            }
        }
    }
}

/// Экран "Достижения"
struct AchievementsView: View {
    @EnvironmentObject var viewModel: AuthViewModel
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        ZStack {
            Color(red: 0.07, green: 0.07, blue: 0.07).ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Верхняя панель с кнопкой «Назад»
                HStack {
                    Button(action: { dismiss() }) {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(.white)
                            .frame(width: 38, height: 38)
                            .background(Color.white.opacity(0.08))
                            .clipShape(Circle())
                    }
                    Spacer()
                }
                .padding(.horizontal, 20)
                .padding(.top, 20)
                
                Spacer()
                
                Text(L10n.t("profile.achievementsScreen"))
                    .foregroundColor(.white)
                    .font(.title2)
                
                Spacer()
            }
        }
    }
}
