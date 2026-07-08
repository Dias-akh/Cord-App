import SwiftUI

struct RegisterView: View {
    @StateObject private var viewModel = AuthViewModel()
    
    var body: some View {
        ZStack {
            Color(red: 0.05, green: 0.05, blue: 0.05).ignoresSafeArea()
            
            VStack(spacing: 25) {
                Spacer()
                
                VStack(spacing: 8) {
                    Text("CORD")
                        .font(.system(size: 40, weight: .black, design: .monospaced))
                        .foregroundColor(Color(red: 0.2, green: 0.8, blue: 0.5))
                    
                    Text("Создай свой профиль путешественника")
                        .font(.system(size: 14))
                        .foregroundColor(.white.opacity(0.5))
                }
                .padding(.bottom, 20)
                
                VStack(spacing: 16) {
                    HStack {
                        Image(systemName: "person").foregroundColor(.white.opacity(0.4))
                        TextField("Имя пользователя", text: $viewModel.username)
                            .foregroundColor(.white)
                            .autocapitalization(.none)
                    }
                    .padding(14)
                    .background(RoundedRectangle(cornerRadius: 15).fill(Color.white.opacity(0.05)))
                    
                    HStack {
                        Image(systemName: "envelope").foregroundColor(.white.opacity(0.4))
                        TextField("Email", text: $viewModel.email)
                            .foregroundColor(.white)
                            .keyboardType(.emailAddress)
                            .autocapitalization(.none)
                    }
                    .padding(14)
                    .background(RoundedRectangle(cornerRadius: 15).fill(Color.white.opacity(0.05)))
                    
                    HStack {
                        Image(systemName: "lock").foregroundColor(.white.opacity(0.4))
                        SecureField("Пароль", text: $viewModel.password)
                            .foregroundColor(.white)
                            .autocapitalization(.none)
                    }
                    .padding(14)
                    .background(RoundedRectangle(cornerRadius: 15).fill(Color.white.opacity(0.05)))
                }
                .padding(.horizontal, 20)
                
                if !viewModel.errorMessage.isEmpty {
                    Text(viewModel.errorMessage)
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(.red)
                        .padding(.horizontal, 20)
                        .multilineTextAlignment(.center)
                }
                
                Button {
                    viewModel.register()
                } label: {
                    Text("Создать аккаунт")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(.black)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(Capsule().fill(Color(red: 0.2, green: 0.8, blue: 0.5)))
                }
                .padding(.horizontal, 20)
                .padding(.top, 10)
                
                Spacer()
            }
        }
        .contentShape(Rectangle())
        .onTapGesture {
            UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
        }
        .fullScreenCover(isPresented: $viewModel.isFullyRegistered) {
            ContentView() // Экран, куда перекинет после успешного создания аккаунта
        }
    }
}
