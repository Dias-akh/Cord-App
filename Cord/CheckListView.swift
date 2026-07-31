import SwiftUI

struct SOSInstruction: Identifiable {
    let id = UUID()
    let title: String
    let content: String
}

struct CheckListView: View {
    @EnvironmentObject var viewModel: AuthViewModel
    
    // Подключаем наш менеджер SOS
    @EnvironmentObject var sosManager: AutoSOSManager
    
    @State private var showNotifications = false
    
    @State private var showSettings = false
    
    private var instructions: [SOSInstruction] {
        [
            SOSInstruction(title: L10n.t("sos.dislocationTitle"), content: L10n.t("sos.dislocationContent")),
            SOSInstruction(title: L10n.t("sos.bleedingTitle"), content: L10n.t("sos.bleedingContent")),
            SOSInstruction(title: L10n.t("sos.snakeTitle"), content: L10n.t("sos.snakeContent")),
            SOSInstruction(title: L10n.t("sos.heatstrokeTitle"), content: L10n.t("sos.heatstrokeContent"))
        ]
    }
    
    @State private var startDate = Date()
    private let cycleDuration = 5.0
    
    // Цвет кнопки, зависящий от того, включен SOS или нет
    private var sosColor: Color {
        sosManager.isBroadcasting ? Color.red : Color(red: 0.2, green: 0.8, blue: 0.5)
    }
    
    var body: some View {
        ZStack {
            Color(red: 0.07, green: 0.07, blue: 0.07)
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // ВЕРХНЯЯ ПАНЕЛЬ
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
                
                // ЦЕНТРАЛЬНАЯ КНОПКА SOS
                TimelineView(.animation) { context in
                    let elapsed = context.date.timeIntervalSince(startDate)
                    
                    ZStack {
                        pulsingRing(elapsed: elapsed, offset: 0)
                        pulsingRing(elapsed: elapsed, offset: cycleDuration / 3)
                        pulsingRing(elapsed: elapsed, offset: cycleDuration * 2 / 3)
                        
                        Circle()
                            .stroke(sosColor, lineWidth: 2)
                            .frame(width: 200, height: 200)
                        
                        Button(action: {
                            // Включаем или выключаем Bluetooth-трансляцию
                            if sosManager.isBroadcasting {
                                sosManager.stopSOS()
                            } else {
                                sosManager.triggerSOS()
                            }
                        }) {
                            Text(sosManager.isBroadcasting ? L10n.t("sos.cancel") : "SOS")
                                .font(.system(size: sosManager.isBroadcasting ? 34 : 54, weight: .bold, design: .rounded))
                                .foregroundColor(sosColor)
                                .shadow(color: sosColor.opacity(0.5), radius: 15)
                        }
                    }
                }
                .frame(width: 260, height: 260)
                .padding(.top, 30)
                .padding(.bottom, 30)
                
                // БЛОК ИНСТРУКЦИЙ
                VStack(alignment: .leading, spacing: 12) {
                    Text(L10n.t("sos.instructions"))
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
                                            .lineSpacing(4)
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
                .frame(maxHeight: .infinity)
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
    }
}

// Вспомогательная функция для пульсации
private extension CheckListView {
    func pulsingRing(elapsed: TimeInterval, offset: TimeInterval) -> some View {
        var t = (elapsed - offset).truncatingRemainder(dividingBy: cycleDuration)
        if t < 0 { t += cycleDuration }
        let progress = t / cycleDuration
        
        let eased = 1 - pow(1 - progress, 2)
        
        let scale = 1.0 + 0.6 * eased
        let opacity = 0.6 * (1 - eased)
        
        return Circle()
            .stroke(sosColor.opacity(0.6), lineWidth: 2)
            .frame(width: 200, height: 200)
            .scaleEffect(scale)
            .opacity(opacity)
    }
}

// MARK: - Превью
#Preview {
    CheckListView()
        .environmentObject(AuthViewModel())
        .environmentObject(AutoSOSManager.shared)
}
