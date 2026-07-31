import SwiftUI

struct MarketplaceDetailSheet: View {
    let item: MarketplaceItem
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        ZStack(alignment: .bottom) {
            Color(red: 0.07, green: 0.07, blue: 0.07)
                .ignoresSafeArea()
            
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    
                    // 1. ИЗОБРАЖЕНИЕ ТОВАРА / ТУРА
                    ZStack(alignment: .topTrailing) {
                        if item.imageURL.hasPrefix("http") {
                            AsyncImage(url: URL(string: item.imageURL)) { image in
                                image
                                    .resizable()
                                    .scaledToFill()
                            } placeholder: {
                                Rectangle()
                                    .fill(Color.white.opacity(0.05))
                                    .overlay(ProgressView())
                            }
                            .frame(height: 280)
                            .clipped()
                        } else {
                            ZStack {
                                Color.white.opacity(0.05)
                                Image(systemName: item.imageURL.isEmpty ? "mountain.2.fill" : item.imageURL)
                                    .font(.system(size: 80))
                                    .foregroundColor(Color(red: 0.2, green: 0.8, blue: 0.5))
                            }
                            .frame(height: 280)
                        }
                        
                        // Кнопка закрытия окна (крестик)
                        Button(action: { dismiss() }) {
                            Image(systemName: "xmark.circle.fill")
                                .font(.system(size: 28))
                                .foregroundColor(.white.opacity(0.8))
                                .padding()
                        }
                    }
                    
                    // 2. ИНФОРМАЦИЯ
                    VStack(alignment: .leading, spacing: 14) {
                        HStack {
                            Text(item.category == "tour" ? L10n.t("store.serviceTour") : L10n.t("store.gearUpper"))
                                .font(.system(size: 11, weight: .bold))
                                .foregroundColor(Color(red: 0.2, green: 0.8, blue: 0.5))
                                .padding(.horizontal, 10)
                                .padding(.vertical, 5)
                                .background(Color(red: 0.2, green: 0.8, blue: 0.5).opacity(0.15))
                                .cornerRadius(6)
                            
                            Spacer()
                            
                            HStack(spacing: 4) {
                                Image(systemName: "star.fill")
                                    .foregroundColor(.orange)
                                    .font(.system(size: 14))
                                
                                Text(String(format: "%.1f", item.rating))
                                    .font(.system(size: 14, weight: .bold))
                                    .foregroundColor(.white)
                            }
                            .padding(.horizontal, 10)
                            .padding(.vertical, 5)
                            .background(Color.white.opacity(0.08))
                            .cornerRadius(6)
                        }
                        
                        Text(item.name)
                            .font(.system(size: 24, weight: .bold))
                            .foregroundColor(.white)
                        
                        Text("\(item.price) ₸")
                            .font(.system(size: 22, weight: .semibold))
                            .foregroundColor(.white.opacity(0.9))
                        
                        Divider()
                            .background(Color.white.opacity(0.1))
                        
                        VStack(alignment: .leading, spacing: 8) {
                            Text(L10n.t("store.description"))
                                .font(.headline)
                                .foregroundColor(.white)
                            
                            Text(item.description ?? L10n.t("store.defaultDescription"))
                                .font(.system(size: 15))
                                .foregroundColor(.white.opacity(0.7))
                                .lineSpacing(4)
                        }
                    }
                    .padding(.horizontal, 20)
                    
                    Spacer(minLength: 120)
                }
            }
            
            // 3. КНОПКА СВЯЗИ В WHATSAPP
            VStack {
                Button(action: {
                    let phone = item.sellerPhone ?? "77077211526"
                    openWhatsApp(phone: phone, itemName: item.name, price: item.price)
                }) {
                    HStack {
                        Image(systemName: "message.fill")
                        Text(L10n.t("store.whatsapp"))
                            .bold()
                    }
                    .font(.system(size: 16))
                    .foregroundColor(.black)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(Color(red: 0.2, green: 0.8, blue: 0.5))
                    .cornerRadius(14)
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 20)
            }
            .background(
                LinearGradient(
                    colors: [Color(red: 0.07, green: 0.07, blue: 0.07).opacity(0), Color(red: 0.07, green: 0.07, blue: 0.07)],
                    startPoint: .top,
                    endPoint: .bottom
                )
            )
        }
    }
    
    private func openWhatsApp(phone: String, itemName: String, price: Int) {
        let cleanPhone = phone.replacingOccurrences(of: "[^0-9]", with: "", options: .regularExpression)
        let message = L10n.formatted("store.whatsappMessage", itemName, price)
        
        if let encodedMessage = message.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed),
           let url = URL(string: "https://wa.me/\(cleanPhone)?text=\(encodedMessage)") {
            UIApplication.shared.open(url)
        }
    }
}
