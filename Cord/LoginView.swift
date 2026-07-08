import SwiftUI

struct LoginView: View {
    @EnvironmentObject var viewModel: AuthViewModel
    @Binding var showRegistration: Bool
    
    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea() // Полностью темный фон
            
            VStack(spacing: 24) {
                Spacer()
                
                // Логотип с горами из твоего дизайна
                VStack(spacing: 12) {
                    Image("logo") // Убедись, что картинка гор в Assets называется "logo"
                        .resizable()
                        .scaledToFit()
                        .frame(width: 120, height: 120)
                    
                    Text("CORD")
                        .font(.system(size: 32, weight: .bold, design: .monospaced))
                        .foregroundColor(.white)
                        .tracking(4) // Небольшой разряд между буквами
                }
                .padding(.bottom, 20)
                
                // Поля ввода с закругленными серыми блоками
                VStack(spacing: 16) {
                    // Поле: Имя пользователя / Email
                    HStack(spacing: 12) {
                        Image(systemName: "person")
                            .foregroundColor(.white.opacity(0.7))
                        TextField("Имя пользователя", text: $viewModel.email)
                            .foregroundColor(.white)
                            .autocapitalization(.none)
                            .disableAutocorrection(true)
                    }
                    .padding()
                    .background(Color(white: 0.15))
                    .cornerRadius(15) // Округленные края как на фото
                    
                    // Поле: Пароль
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
                
                // Сообщение об ошибке (если есть)
                if !viewModel.errorMessage.isEmpty {
                    Text(viewModel.errorMessage)
                        .font(.system(size: 14))
                        .foregroundColor(.red)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 24)
                }
                
                // Кнопка Войти (Контурная зеленая, как на твоем макете)
                Button(action: {
                    viewModel.login()
                }) {
                    Text("Войти")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(.green)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(
                            RoundedRectangle(cornerRadius: 30)
                                .stroke(Color.green, lineWidth: 2) // Тонкий зеленый контур
                        )
                }
                .padding(.horizontal, 24)
                .padding(.top, 10)
                
                Spacer()
                
                // Кнопка переключения вниз
                Button(action: {
                    showRegistration = true
                }) {
                    VStack(spacing: 6) {
                        Text("У вас нет своего аккаунта?")
                            .font(.system(size: 13))
                            .foregroundColor(.gray)
                        Text("Создать Аккаунт")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundColor(.green)
                            .underline() // Подчеркивание текста
                    }
                }
                .padding(.bottom, 20)
            }
        }
    }
}
