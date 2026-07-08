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
    
    @State private var isAnimating1 = false
    @State private var isAnimating2 = false
    @State private var isAnimating3 = false
    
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
                
                // ЦЕНТРАЛЬНАЯ КНОПКА SOS
                ZStack {
                    // Расходящиеся лучи — стартуют ТОЧНО от размера
                    // неподвижного круга (200px), поэтому визуально
                    // исходят именно из него, а не "ниоткуда".
                    // Плавно расширяются и одновременно плавно гаснут
                    // на всём пути (easeOut — быстрый старт, медленное
                    // затухание в конце, как настоящая волна).
                    // Три луча запускаются друг за другом с равным
                    // интервалом и идут по кругу бесконечно.
                    Circle()
                        .stroke(Color(red: 0.2, green: 0.8, blue: 0.5).opacity(0.6), lineWidth: 2)
                        .frame(width: 200, height: 200)
                        .scaleEffect(isAnimating1 ? 1.6 : 1.0)
                        .opacity(isAnimating1 ? 0 : 0.6)
                    
                    Circle()
                        .stroke(Color(red: 0.2, green: 0.8, blue: 0.5).opacity(0.6), lineWidth: 2)
                        .frame(width: 200, height: 200)
                        .scaleEffect(isAnimating2 ? 1.6 : 1.0)
                        .opacity(isAnimating2 ? 0 : 0.6)
                    
                    Circle()
                        .stroke(Color(red: 0.2, green: 0.8, blue: 0.5).opacity(0.6), lineWidth: 2)
                        .frame(width: 200, height: 200)
                        .scaleEffect(isAnimating3 ? 1.6 : 1.0)
                        .opacity(isAnimating3 ? 0 : 0.6)
                    
                    // Основной контур кнопки — неподвижный, служит "источником" лучей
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
                .padding(.top, 30)
                .padding(.bottom, 30)
                .onAppear {
                    let cycleDuration = 5.0
                    let interval = cycleDuration / 3 // равный интервал между тремя лучами
                    
                    withAnimation(Animation.easeOut(duration: cycleDuration).repeatForever(autoreverses: false)) {
                        isAnimating1 = true
                    }
                    DispatchQueue.main.asyncAfter(deadline: .now() + interval) {
                        withAnimation(Animation.easeOut(duration: cycleDuration).repeatForever(autoreverses: false)) {
                            isAnimating2 = true
                        }
                    }
                    DispatchQueue.main.asyncAfter(deadline: .now() + interval * 2) {
                        withAnimation(Animation.easeOut(duration: cycleDuration).repeatForever(autoreverses: false)) {
                            isAnimating3 = true
                        }
                    }
                }
                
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
                        .padding(.bottom, 12)
                    }
                }
                .padding(.horizontal, 20)
                // ФИКС: этот блок теперь ЕДИНСТВЕННЫЙ гибкий элемент во
                // всём VStack, поэтому получает ВСЁ оставшееся
                // пространство целиком, вплоть до системного таб-бара
                // (который TabView сам учитывает через safe area)
                .frame(maxHeight: .infinity)
            }
        }
    }
}

#Preview {
    CheckListView()
}
