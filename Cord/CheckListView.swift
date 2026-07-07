import SwiftUI

struct SOSInstruction: Identifiable {
    let id = UUID()
    let title: String
    let content: String
}

struct CheckListView: View {
    // Данные для инструкций
    let instructions = [
        SOSInstruction(title: "Вывих или растяжение", content: "Обеспечьте полный покой пострадавшей конечности. Приложите холод на 15-20 минут. Наложите фиксирующую повязку, но не перетягивайте слишком сильно."),
        SOSInstruction(title: "Сильное кровотечение", content: "Наложите давящую повязку. Если кровотечение артериальное (алая кровь бьет фонтаном), наложите жгут выше раны и запишите время наложения."),
        SOSInstruction(title: "Укус змеи", content: "Обеспечьте полную неподвижность. Пейте как можно больше воды. Не пытайтесь отсасывать яд или прижигать рану. Срочно вызывайте спасателей."),
        SOSInstruction(title: "Тепловой удар", content: "Перенесите человека в тень или прохладное место. Расстегните одежду, смачивайте кожу прохладной водой. Дайте попить подсоленной воды.")
    ]
    
    @State private var isAnimating = false
    
    var body: some View {
        ZStack {
            // Глубокий темный фон
            Color(red: 0.07, green: 0.07, blue: 0.07)
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // ВЕРХНЯЯ ПАНЕЛЬ (Хедер)
                HStack {
                    Button(action: { /* Настройки */ }) {
                        Image(systemName: "gearshape.fill")
                            .font(.system(size: 22))
                            .foregroundColor(.white.opacity(0.4))
                    }
                    
                    Spacer()
                    
                    Button(action: { /* Уведомления */ }) {
                        Image(systemName: "bell.fill")
                            .font(.system(size: 22))
                            .foregroundColor(.white.opacity(0.4))
                    }
                }
                .padding(.horizontal, 25)
                .padding(.top, 20)
                
                Spacer()
                
                // ЦЕНТРАЛЬНАЯ КНОПКА SOS
                ZStack {
                    // Внешние пульсирующие круги
                    Circle()
                        .stroke(Color(red: 0.2, green: 0.8, blue: 0.5).opacity(0.2), lineWidth: 2)
                        .scaleEffect(isAnimating ? 1.4 : 1.1)
                        .opacity(isAnimating ? 0 : 0.5)
                    
                    Circle()
                        .stroke(Color(red: 0.2, green: 0.8, blue: 0.5).opacity(0.3), lineWidth: 1)
                        .scaleEffect(isAnimating ? 1.2 : 1.0)
                    
                    // Основной контур кнопки
                    Circle()
                        .stroke(Color(red: 0.2, green: 0.8, blue: 0.5), lineWidth: 2)
                        .frame(width: 200, height: 200)
                    
                    Button(action: {
                        print("SOS Activated")
                    }) {
                        Text("SOS")
                            .font(.system(size: 54, weight: .bold, design: .rounded))
                            .foregroundColor(Color(red: 0.2, green: 0.8, blue: 0.5))
                            .shadow(color: Color(red: 0.2, green: 0.8, blue: 0.5).opacity(0.5), radius: 15)
                    }
                }
                .frame(width: 260, height: 260)
                .onAppear {
                    withAnimation(Animation.easeInOut(duration: 2).repeatForever(autoreverses: false)) {
                        isAnimating = true
                    }
                }
                
                Spacer()
                
                // БЛОК ИНСТРУКЦИЙ (Выровненный и ровный)
                VStack(alignment: .leading, spacing: 12) {
                    Text("Инструкции по выживанию")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(.white.opacity(0.3))
                        .padding(.leading, 5)
                        .padding(.bottom, 5)
                    
                    ScrollView(showsIndicators: false) {
                        VStack(spacing: 12) {
                            ForEach(instructions) { item in
                                DisclosureGroup {
                                    VStack(alignment: .leading) {
                                        Divider()
                                            .background(Color.white.opacity(0.1))
                                            .padding(.vertical, 8)
                                        
                                        Text(item.content)
                                            .font(.system(size: 15))
                                            .lineSpacing(4) // Делает текст «ровным» и читаемым
                                            .foregroundColor(.white.opacity(0.7))
                                            .multilineTextAlignment(.leading)
                                            .fixedSize(horizontal: false, vertical: true)
                                    }
                                } label: {
                                    Text(item.title)
                                        .font(.system(size: 16, weight: .medium))
                                        .foregroundColor(.white)
                                }
                                .padding()
                                .background(RoundedRectangle(cornerRadius: 18).fill(Color.white.opacity(0.04)))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 18)
                                        .stroke(Color.white.opacity(0.06), lineWidth: 1)
                                )
                            }
                        }
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 100) // Отступ для таб-бара
            }
        }
    }
}

#Preview {
    CheckListView()
}
//Dauren
//dias pias
