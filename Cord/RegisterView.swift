import SwiftUI

struct RegisterView: View {
    @EnvironmentObject var viewModel: AuthViewModel
    @Binding var showRegistration: Bool
    
    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            
            VStack(spacing: 24) {
                Spacer()
                
                // Логотип с горами
                VStack(spacing: 12) {
                    Image("logo")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 120, height: 120)
                    
                    Text("CORD")
                        .font(.system(size: 32, weight: .bold, design: .monospaced))
                        .foregroundColor(.white)
                        .tracking(4)
                }
                .padding(.bottom, 10)
                
                // Поля ввода (Имя, Пароль, Подтверждение)
                VStack(spacing: 16) {
                    // 1. Имя пользователя
                    HStack(spacing: 12) {
                        Image(systemName: "person")
                            .foregroundColor(.white.opacity(0.7))
                        TextField("Имя пользователя", text: $viewModel.username)
                            .foregroundColor(.white)
                            .autocapitalization(.none)
                    }
                    .padding()
                    .background(Color(white: 0.15))
                    .cornerRadius(15)
                    
                    // 2. Пароль (привязываем к email/логину для Firebase)
                    HStack(spacing: 12) {
                        Image(systemName: "envelope")
                            .foregroundColor(.white.opacity(0.7))
                        TextField("Email", text: $viewModel.email)
                            .foregroundColor(.white)
                            .autocapitalization(.none)
                            .keyboardType(.emailAddress)
                    }
                    .padding()
                    .background(Color(white: 0.15))
                    .cornerRadius(15)
                    
                    // 3. Пароль
                    HStack(spacing: 12) {
                        Image(systemName: "lock")
                            .foregroundColor(.white.opacity(0.7))
                        SecureField("Пароль", text: $viewModel.password)
                            .foregroundColor(.white)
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
                
                // Кнопка Создать Аккаунт (Контурная)
                Button(action: {
                    viewModel.register()
                }) {
                    Text("Создать Аккаунт")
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
                .padding(.top, 10)
                
                Spacer()
                
                // Переход обратно на Вход
                Button(action: {
                    showRegistration = false
                }) {
                    VStack(spacing: 6) {
                        Text("У вас уже есть аккаунт?")
                            .font(.system(size: 13))
                            .foregroundColor(.gray)
                        Text("Войти")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundColor(.green)
                            .underline()
                    }
                }
                .padding(.bottom, 20)
            }
        }
    }
}
