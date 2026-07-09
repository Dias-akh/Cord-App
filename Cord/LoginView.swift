import SwiftUI

struct LoginView: View {
    @EnvironmentObject var viewModel: AuthViewModel
    @Binding var showRegistration: Bool
    
    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            
            VStack(spacing: 16) { // Уменьшили общий шаг элементов для экономии места
                Spacer()
                
                // Крупный объемный логотип
                VStack(spacing: 8) {
                    Image("logo")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 200, height: 200) // Увеличенный размер
                    
                    Text("Добро пожаловать обратно")
                        .font(.subheadline)
                        .foregroundColor(.gray)
                }
                .padding(.bottom, 10)
                
                // Поля ввода
                VStack(spacing: 14) {
                    HStack(spacing: 12) {
                        Image(systemName: "person").foregroundColor(.white.opacity(0.7))
                        TextField("Имя пользователя", text: $viewModel.email)
                            .foregroundColor(.white)
                            .autocapitalization(.none)
                            .disableAutocorrection(true)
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
                
                // Контурная кнопка
                Button(action: { viewModel.login() }) {
                    Text("Войти")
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
                
                Button(action: { showRegistration = true }) {
                    VStack(spacing: 4) {
                        Text("Еще не с нами?").font(.system(size: 13)).foregroundColor(.gray)
                        Text("Создать Аккаунт").font(.system(size: 14, weight: .bold)).foregroundColor(.green).underline()
                    }
                }
                .padding(.bottom, 15)
            }
        }
    }
}

#Preview {
    LoginView(showRegistration: .constant(false))
        .environmentObject(AuthViewModel())
}
