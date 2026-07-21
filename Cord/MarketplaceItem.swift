import Foundation
import FirebaseFirestore

struct MarketplaceItem: Identifiable, Codable {
    @DocumentID var id: String?
    let name: String
    let category: String
    let price: Int
    let rating: Double
    let imageURL: String
    

    let description: String?
    let sellerPhone: String?
    let sellerName: String?
}
