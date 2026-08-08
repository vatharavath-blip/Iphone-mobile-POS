import Foundation

class APIService {
    static let shared = APIService()
    
    // Set your Laravel API host URL here (e.g. http://localhost:8000/api/v1)
    var baseURL = "http://localhost:8000/api/v1"

    private init() {}

    func fetchMenu() async throws -> [FoodItem] {
        guard let url = URL(string: "\(baseURL)/menu") else { throw URLError(.badURL) }
        let (data, _) = try await URLSession.shared.data(from: url)
        let response = try JSONDecoder().decode(APIResponse<[FoodItem]>.self, from: data)
        return response.data ?? []
    }

    func addFood(name: String, price: Double, category: String, imageUrl: String?) async throws -> FoodItem {
        guard let url = URL(string: "\(baseURL)/menu") else { throw URLError(.badURL) }
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")

        let body: [String: Any] = [
            "name": name,
            "price": price,
            "category": category,
            "image_url": imageUrl as Any
        ]
        request.httpBody = try JSONSerialization.data(withJSONObject: body)

        let (data, _) = try await URLSession.shared.data(for: request)
        let response = try JSONDecoder().decode(APIResponse<FoodItem>.self, from: data)
        guard let food = response.data else { throw URLError(.cannotParseResponse) }
        return food
    }

    func deleteFood(id: Int) async throws {
        guard let url = URL(string: "\(baseURL)/menu/\(id)") else { throw URLError(.badURL) }
        var request = URLRequest(url: url)
        request.httpMethod = "DELETE"
        _ = try await URLSession.shared.data(for: request)
    }

    func fetchTables() async throws -> [TableModel] {
        guard let url = URL(string: "\(baseURL)/tables") else { throw URLError(.badURL) }
        let (data, _) = try await URLSession.shared.data(from: url)
        let response = try JSONDecoder().decode(APIResponse<[TableModel]>.self, from: data)
        return response.data ?? []
    }

    func addTable(number: String) async throws -> TableModel {
        guard let url = URL(string: "\(baseURL)/tables") else { throw URLError(.badURL) }
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")

        let body: [String: Any] = ["number": number]
        request.httpBody = try JSONSerialization.data(withJSONObject: body)

        let (data, _) = try await URLSession.shared.data(for: request)
        let response = try JSONDecoder().decode(APIResponse<TableModel>.self, from: data)
        guard let table = response.data else { throw URLError(.cannotParseResponse) }
        return table
    }

    func updateTableStatus(id: Int, status: TableStatus, guestCount: Int?, elapsedMinutes: Int?) async throws -> TableModel {
        guard let url = URL(string: "\(baseURL)/tables/\(id)/status") else { throw URLError(.badURL) }
        var request = URLRequest(url: url)
        request.httpMethod = "PATCH"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")

        var body: [String: Any] = ["status": status.rawValue]
        if let g = guestCount { body["guest_count"] = g }
        if let e = elapsedMinutes { body["elapsed_minutes"] = e }

        request.httpBody = try JSONSerialization.data(withJSONObject: body)

        let (data, _) = try await URLSession.shared.data(for: request)
        let response = try JSONDecoder().decode(APIResponse<TableModel>.self, from: data)
        guard let table = response.data else { throw URLError(.cannotParseResponse) }
        return table
    }

    func checkoutOrder(tableId: Int, totalUsd: Double, items: [OrderItemDetail]) async throws -> OrderModel {
        guard let url = URL(string: "\(baseURL)/orders/checkout") else { throw URLError(.badURL) }
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")

        let itemsPayload = items.map { item -> [String: Any] in
            return [
                "food_item_id": item.foodItemId,
                "name": item.name,
                "price": item.price,
                "qty": item.qty,
                "notes": item.notes as Any
            ]
        }

        let body: [String: Any] = [
            "table_id": tableId,
            "total_usd": totalUsd,
            "items": itemsPayload
        ]
        request.httpBody = try JSONSerialization.data(withJSONObject: body)

        let (data, _) = try await URLSession.shared.data(for: request)
        let response = try JSONDecoder().decode(APIResponse<OrderModel>.self, from: data)
        guard let order = response.data else { throw URLError(.cannotParseResponse) }
        return order
    }

    func fetchSalesReport() async throws -> SalesReportData {
        guard let url = URL(string: "\(baseURL)/reports/sales") else { throw URLError(.badURL) }
        let (data, _) = try await URLSession.shared.data(from: url)
        let response = try JSONDecoder().decode(APIResponse<SalesReportData>.self, from: data)
        guard let report = response.data else { throw URLError(.cannotParseResponse) }
        return report
    }

    func clearSalesHistory() async throws {
        guard let url = URL(string: "\(baseURL)/reports/clear") else { throw URLError(.badURL) }
        var request = URLRequest(url: url)
        request.httpMethod = "DELETE"
        _ = try await URLSession.shared.data(for: request)
    }
}
