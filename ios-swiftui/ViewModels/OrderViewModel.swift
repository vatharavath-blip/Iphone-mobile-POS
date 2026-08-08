import Foundation
import Combine

@MainActor
class OrderViewModel: ObservableObject {
    @Published var cartItems: [OrderItemDetail] = []
    @Published var selectedTable: TableModel? = nil
    @Published var isProcessingCheckout: Bool = false
    @Published var checkoutSuccess: Bool = false
    @Published var errorMessage: String? = nil

    var totalUsd: Double {
        cartItems.reduce(0) { $0 + $1.subtotal }
    }

    var totalKhr: Double {
        round(totalUsd * 4100)
    }

    func addToCart(food: FoodItem) {
        if let index = cartItems.firstIndex(where: { $0.foodItemId == food.id }) {
            cartItems[index].qty += 1
        } else {
            let newItem = OrderItemDetail(
                id: nil,
                foodItemId: food.id,
                name: food.name,
                price: food.price,
                qty: 1,
                notes: nil
            )
            cartItems.append(newItem)
        }
    }

    func updateQty(foodItemId: Int, delta: Int) {
        if let index = cartItems.firstIndex(where: { $0.foodItemId == foodItemId }) {
            cartItems[index].qty += delta
            if cartItems[index].qty <= 0 {
                cartItems.remove(at: index)
            }
        }
    }

    func checkout() async -> Bool {
        guard let table = selectedTable else {
            errorMessage = "Please select a table"
            return false
        }
        guard !cartItems.isEmpty else {
            errorMessage = "Cart is empty"
            return false
        }

        isProcessingCheckout = true
        errorMessage = nil
        do {
            _ = try await APIService.shared.checkoutOrder(tableId: table.id, totalUsd: totalUsd, items: cartItems)
            cartItems.removeAll()
            checkoutSuccess = true
            isProcessingCheckout = false
            return true
        } catch {
            errorMessage = "Checkout failed: \(error.localizedDescription)"
            isProcessingCheckout = false
            return false
        }
    }
}
