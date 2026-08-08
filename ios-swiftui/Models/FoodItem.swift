import Foundation

struct FoodItem: Identifiable, Codable, Hashable {
    let id: Int
    var name: String
    var price: Double
    var category: String
    var imageUrl: String?
    var isActive: Bool?

    enum CodingKeys: String, CodingKey {
        case id
        case name
        case price
        case category
        case imageUrl = "image_url"
        case isActive = "is_active"
    }
}
