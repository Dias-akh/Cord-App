import SwiftUI
import LocalAuthentication

struct BiometricLockOverlay: View {
    @Binding var isLocked: Bool
    @State private var showTryAgainButton = false
    @Environment(\.scenePhase) private var scenePhase // Следим за состоянием здесь
    
    var body: some View {
        ZStack {
            Color(red: 0.07, green: 0.07, blue: 0.07)
                .ignoresSafeArea()
            
            VStack(spacing: 24) {
                Spacer()
                
                Image(systemName: "faceid")
                    .font(.system(size: 72))
                    .foregroundColor(.white.opacity(0.8))
                
                VStack(spacing: 8) {
                    Text("Приложение заблокировано")
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundColor(.white)
                    
                    Text("Используйте Face ID для продолжения")
                        .font(.system(size: 14))
                        .foregroundColor(.white.opacity(0.5))
                        .multilineTextAlignment(.center)
                }
                .padding(.horizontal, 40)
                
                Spacer()
                
                if showTryAgainButton {
                    Button(action: {
                        authenticate()
                    }) {
                        Text("Попробовать снова")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(Color(red: 0.2, green: 0.8, blue: 0.5))
                            .padding(.horizontal, 24)
                            .padding(.vertical, 14)
                            .background(Color.white.opacity(0.05))
                            .cornerRadius(12)
                    }
                    .transition(.opacity.combined(with: .scale))
                }
                
                Spacer()
                    .frame(height: 50)
            }
        }
        .onAppear {
            // Срабатывает при первом появлении (например, при холодном старте)
            authenticate()
        }
        .onChange(of: scenePhase) { oldPhase, newPhase in
            // Если приложение вернулось из фонового режима и этот замок всё еще висит на экране
            if newPhase == .active {
                authenticate()
            }
        }
    }
    
    private func authenticate() {
        let context = LAContext()
        var error: NSError?
        
        if context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error) {
            let reason = "Разблокируйте приложение для продолжения"
            
            context.evaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, localizedReason: reason) { success, _ in
                DispatchQueue.main.async {
                    if success {
                        withAnimation(.easeInOut(duration: 0.3)) {
                            isLocked = false // Убираем блокировку
                        }
                        showTryAgainButton = false
                    } else {
                        withAnimation {
                            showTryAgainButton = true // Показываем кнопку ручного запуска, если отмена
                        }
                    }
                }
            }
        } else {
            // Если Face ID не настроен на самом устройстве
            DispatchQueue.main.async {
                isLocked = false
            }
        }
    }
}
