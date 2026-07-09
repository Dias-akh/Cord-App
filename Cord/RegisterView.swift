import SwiftUI

struct RegisterView: View {
    @EnvironmentObject var viewModel: AuthViewModel
    @Binding var showRegistration: Bool
    
    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            
            VStack(spacing: 14) { // Компактный шаг, чтобы всё поместилось
                Spacer()
                
                // Логотип
                VStack(spacing: 6) {
                    Image("logo")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 180, height: 180) // Оптимальный объемный размер для 3 полей
                    
                    Text("Создать новый аккаунт")
                        .font(.subheadline)
                        .foregroundColor(.gray)
                }
                .padding(.bottom, 5)
                
                // Поля ввода
                VStack(spacing: 12) {
                    HStack(spacing: 12) {
                        Image(systemName: "person").foregroundColor(.white.opacity(0.7))
                        TextField("Имя пользователя", text: $viewModel.username)
                            .foregroundColor(.white)
                            .autocapitalization(.none)
                    }
                    .padding()
                    .background(Color(white: 0.15))
                    .cornerRadius(15)
                    
                    HStack(spacing: 12) {
                        Image(systemName: "envelope").foregroundColor(.white.opacity(0.7))
                        TextField("Email", text: $viewModel.email)
                            .foregroundColor(.white)
                            .autocapitalization(.none)
                            .keyboardType(.emailAddress)
                    }
                    .padding()
                    .background(Color(white: 0.15))
                    .cornerRadius(15)
                    
                    HStack(spacing: 12) {
                        Image(systemName: "lock").foregroundColor(.white.opacity(0.7))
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
                
                // Кнопка
                Button(action: { viewModel.register() }) {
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
                .padding(.top, 5)
                
                Spacer()
                
                Button(action: { showRegistration = false }) {
                    VStack(spacing: 4) {
                        Text("У вас уже есть аккаунт?").font(.system(size: 13)).foregroundColor(.gray)
                        Text("Войти").font(.system(size: 14, weight: .bold)).foregroundColor(.green).underline()
                    }
                }
                .padding(.bottom, 15)
            }
        }
    }
}

#Preview {
    RegisterView(showRegistration: .constant(true))
        .environmentObject(AuthViewModel())
}
