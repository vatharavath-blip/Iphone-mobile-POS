import Foundation

struct OrderItemDetail: Identifiable, Codable, Hashable {
    let id: Int?
    let foodItemId: Int
    let name: String
    let price: Double
    var qty: Int
    var subtotal: Double {
        price * Double(qty)
    }
    var notes: String?

    enum CodingKeys: String, CodingKey {
        case id
        case foodItemId = "food_item_id"
        case name
        case price
        case qty
        case subtotal
        case notes
    }
}

struct OrderModel: Identifiable, Codable, Hashable {
    let id: Int
    let tableId: Int
    let tableNumber: String
    let totalUsd: Double
    let totalKhr: Double
    let status: String
    let createdAt: String?
    let items: [OrderItemDetail]?

    enum CodingKeys: String, CodingKey {
        case id
        case tableId = "table_id"
        case tableNumber = "table_number"
        case totalUsd = "total_usd"
        case totalKhr = "total_khr"
        case status
        case createdAt = "created_at"
        case items
    }
}

struct SalesReportData: Codable {
    let orders: [OrderModel]
    let totalSalesToday: Double
    let totalOrders: Int
    let bestSellingItem: String

    enum CodingKeys: String, CodingKey {
        case orders
        case totalSalesToday = "total_sales_today"
        case totalOrders = "total_orders"
        case bestSellingItem = "best_selling_item"
    }
}

struct APIResponse<T: Codable>: Codable {
    let success: Bool
    let message: String?
    let data: T?
}
