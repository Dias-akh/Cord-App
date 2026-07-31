import SwiftUI

struct RegisterView: View {
    @EnvironmentObject var viewModel: AuthViewModel
    @Binding var showRegistration: Bool
    
    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            
            // Добавляем ScrollView для прокрутки 3-х полей
            ScrollView(.vertical, showsIndicators: false) {
                VStack(spacing: 14) {
                    
                    // Логотип
                    VStack(spacing: 6) {
                        Image("logo")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 180, height: 180)
                        
                        Text(L10n.t("auth.createNewAccount"))
                            .font(.subheadline)
                            .foregroundColor(.gray)
                    }
                    .padding(.top, 30)
                    .padding(.bottom, 5)
                    
                    // Поля ввода
                    VStack(spacing: 12) {
                        HStack(spacing: 12) {
                            Image(systemName: "person").foregroundColor(.white.opacity(0.7))
                            TextField(L10n.t("auth.username"), text: $viewModel.username)
                                .foregroundColor(.white)
                                .autocapitalization(.none)
                                .disableAutocorrection(true)
                                .submitLabel(.next)
                        }
                        .padding()
                        .background(Color(white: 0.15))
                        .cornerRadius(15)
                        
                        HStack(spacing: 12) {
                            Image(systemName: "envelope").foregroundColor(.white.opacity(0.7))
                            TextField(L10n.t("auth.email"), text: $viewModel.email)
                                .foregroundColor(.white)
                                .autocapitalization(.none)
                                .keyboardType(.emailAddress)
                                .disableAutocorrection(true)
                                .submitLabel(.next)
                        }
                        .padding()
                        .background(Color(white: 0.15))
                        .cornerRadius(15)
                        
                        HStack(spacing: 12) {
                            Image(systemName: "lock").foregroundColor(.white.opacity(0.7))
                            SecureField(L10n.t("auth.password"), text: $viewModel.password)
                                .foregroundColor(.white)
                                .submitLabel(.done)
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
                    
                    // Кнопка Создать аккаунт
                    Button(action: {
                        hideKeyboard()
                        viewModel.register()
                    }) {
                        Text(L10n.t("auth.createAccount"))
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
                    
                    // Кнопка Вернуться к Входу
                    Button(action: { showRegistration = false }) {
                        VStack(spacing: 4) {
                            Text(L10n.t("auth.alreadyHaveAccount")).font(.system(size: 13)).foregroundColor(.gray)
                            Text(L10n.t("auth.login")).font(.system(size: 14, weight: .bold)).foregroundColor(.green).underline()
                        }
                    }
                    .padding(.top, 15)
                    .padding(.bottom, 30)
                }
            }
        }
        // Закрывать клаву интерактивно при скролле вниз
        .scrollDismissesKeyboard(.interactively)
        // Скрывать клаву при тапе по фону
        .onTapGesture {
            hideKeyboard()
        }
    }
}

#Preview {
    RegisterView(showRegistration: .constant(true))
        .environmentObject(AuthViewModel())
}
