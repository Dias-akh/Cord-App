import SwiftUI

struct ProfileView: View {
    var body: some View {
        ZStack {
            // ФОН
            Color(red: 0.07, green: 0.07, blue: 0.07).ignoresSafeArea()
            
            VStack(spacing: 0) {
                // 1. ВЕРХНЯЯ ПАНЕЛЬ (Кнопки как в SOS)
                HStack {
                    Image(systemName: "gearshape.fill")
                        .font(.system(size: 20))
                        .foregroundColor(.white.opacity(0.3))
                    Spacer()
                    Image(systemName: "bell.fill")
                        .font(.system(size: 20))
                        .foregroundColor(.white.opacity(0.3))
                }
                .padding(.horizontal, 25).padding(.top, 10)
                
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
                            
                            Text("username")
                                .font(.system(size: 24, weight: .bold))
                                .foregroundColor(.white)
                        }
                        .padding(.top, 10)
                        
                        // 3. СЕТКА ПОКАЗАТЕЛЕЙ (2x2)
                        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 15) {
                            ProfileStatTile(icon: "mountain.2.fill", title: "Мои вершины", value: "12")
                            ProfileStatTile(icon: "text.bubble.fill", title: "Отзывы", value: "150")
                            ProfileStatTile(icon: "person.2.fill", title: "Друзья", value: "85")
                            ProfileStatTile(icon: "medal.fill", title: "Достижения", value: "36 / 150")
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
                            
                            // График (Упрощенная визуализация)
                            ZStack {
                                RoundedRectangle(cornerRadius: 20)
                                    .fill(Color.white.opacity(0.03))
                                    .frame(height: 180)
                                
                                // Линии и точки графика
                                Path { path in
                                    path.move(to: CGPoint(x: 40, y: 140))
                                    path.addLine(to: CGPoint(x: 100, y: 80))
                                    path.addLine(to: CGPoint(x: 180, y: 110))
                                    path.addLine(to: CGPoint(x: 260, y: 40))
                                    path.addLine(to: CGPoint(x: 320, y: 130))
                                }
                                .stroke(Color(red: 0.2, green: 0.8, blue: 0.5), lineWidth: 2)
                                
                                // Точки пиков
                                ChartDot(x: 100, y: 80)
                                ChartDot(x: 180, y: 110)
                                ChartDot(x: 260, y: 40)
                                
                                // Подписи осей (высота)
                                VStack {
                                    Spacer()
                                    HStack(spacing: 40) {
                                        Text("1000").font(.system(size: 10))
                                        Text("2000").font(.system(size: 10))
                                        Text("3000").font(.system(size: 10))
                                        Text("4000").font(.system(size: 10))
                                    }
                                    .foregroundColor(.white.opacity(0.3))
                                    .padding(.bottom, 10)
                                }
                            }
                        }
                        .padding(.horizontal, 20)
                        
                    }
                    .padding(.bottom, 110) // Отступ для таб-бара
                }
            }
        }
    }
}

// Вспомогательный компонент плитки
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

// Точка на графике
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

#Preview {
    ProfileView()
}
