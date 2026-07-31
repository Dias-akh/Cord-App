import SwiftUI

struct LoginView: View {
    @EnvironmentObject var viewModel: AuthViewModel
    @Binding var showRegistration: Bool
    
    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            
            // Добавляем ScrollView, чтобы экран можно было листать при открытой клаве
            ScrollView(.vertical, showsIndicators: false) {
                VStack(spacing: 16) {
                    
                    // Крупный объемный логотип
                    VStack(spacing: 8) {
                        Image("logo")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 200, height: 200)
                        
                        Text(L10n.t("auth.welcomeBack"))
                            .font(.subheadline)
                            .foregroundColor(.gray)
                    }
                    .padding(.top, 40) // Отступ сверху внутри скролла
                    .padding(.bottom, 10)
                    
                    // Поля ввода
                    VStack(spacing: 14) {
                        HStack(spacing: 12) {
                            Image(systemName: "person").foregroundColor(.white.opacity(0.7))
                            TextField(L10n.t("auth.username"), text: $viewModel.email)
                                .foregroundColor(.white)
                                .autocapitalization(.none)
                                .disableAutocorrection(true)
                                .submitLabel(.next) // Кнопка "Далее" на клавиатуре
                        }
                        .padding()
                        .background(Color(white: 0.15))
                        .cornerRadius(15)
                        
                        HStack(spacing: 12) {
                            Image(systemName: "lock").foregroundColor(.white.opacity(0.7))
                            SecureField(L10n.t("auth.password"), text: $viewModel.password)
                                .foregroundColor(.white)
                                .submitLabel(.done) // Кнопка "Готово" на клавиатуре
                        }
                        .padding()
                        .background(Color(white: 0.15))
                        .cornerRadius(15)
                    }
                    .padding(.horizontal, 24)
                    
                    if !viewModel.errorMessage.isEmpty {
                        Text(viewModel.errorMessage)
                            .font(.system(size: 14))
                            .foregroundColor(.red)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 24)
                    }
                    
                    // Контурная кнопка Войти
                    Button(action: {
                        hideKeyboard() // Прячем клаву при нажатии
                        viewModel.login()
                    }) {
                        Text(L10n.t("auth.login"))
                            .font(.system(size: 16, weight: .bold))
                            .foregroundColor(.green)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .background(
                                RoundedRectangle(cornerRadius: 30)
                                    .stroke(Color.green, lineWidth: 2)
                            )
                    }
                    .padding(.horizontal, 24)
                    .padding(.top, 5)
                    
                    // Кнопка перехода на регистрацию
                    Button(action: { showRegistration = true }) {
                        VStack(spacing: 4) {
                            Text(L10n.t("auth.notWithUs")).font(.system(size: 13)).foregroundColor(.gray)
                            Text(L10n.t("auth.createAccount")).font(.system(size: 14, weight: .bold)).foregroundColor(.green).underline()
                        }
                    }
                    .padding(.top, 20)
                    .padding(.bottom, 30)
                }
            }
        }
        // Закрывать клавиатуру, если пользователь просто потянул экран (листает)
        .scrollDismissesKeyboard(.interactively)
        // Закрывать клавиатуру при тапе на любое пустое место (решает баг с залипанием курсора)
        .onTapGesture {
            hideKeyboard()
        }
    }
}

// Глобальный помощник для закрытия клавиатуры
#if canImport(UIKit)
extension View {
    func hideKeyboard() {
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
    }
}
#endif

#Preview {
    LoginView(showRegistration: .constant(false))
        .environmentObject(AuthViewModel())
}
