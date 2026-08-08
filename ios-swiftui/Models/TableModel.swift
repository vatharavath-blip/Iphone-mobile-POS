import Foundation

enum TableStatus: String, Codable {
    case available
    case occupied
}

struct TableModel: Identifiable, Codable, Hashable {
    let id: Int
    var number: String
    var status: TableStatus
    var guestCount: Int
    var elapsedMinutes: Int
    var currentOrderId: Int?

    enum CodingKeys: String, CodingKey {
        case id
        case number
        case status
        case guestCount = "guest_count"
        case elapsedMinutes = "elapsed_minutes"
        case currentOrderId = "current_order_id"
    }
}
