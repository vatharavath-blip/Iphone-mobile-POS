import Foundation
import Combine

@MainActor
class MenuViewModel: ObservableObject {
    @Published var foodItems: [FoodItem] = []
    @Published var selectedCategory: String = "ទាំងអស់ (All)"
    @Published var searchQuery: String = ""
    @Published var isLoading: Bool = false
    @Published var errorMessage: String? = nil

    let categories = [
        "ទាំងអស់ (All)",
        "សាច់គោអាំង (Grilled Steak)",
        "ស៊ុប (Soups)",
        "បាយឆា (Fried Rice)",
        "ភេសជ្ជៈ (Beverages)"
    ]

    var filteredItems: [FoodItem] {
        foodItems.filter { item in
            let matchesCategory = (selectedCategory == "ទាំងអស់ (All)") || (item.category == selectedCategory)
            let matchesSearch = searchQuery.isEmpty || item.name.localizedCaseInsensitiveContains(searchQuery)
            return matchesCategory && matchesSearch
        }
    }

    func loadMenu() async {
        isLoading = true
        errorMessage = nil
        do {
            foodItems = try await APIService.shared.fetchMenu()
        } catch {
            errorMessage = " Failed to load menu items: \(error.localizedDescription)"
        }
        isLoading = false
    }

    func addFood(name: String, price: Double, category: String, imageUrl: String?) async -> Bool {
        do {
            let newItem = try await APIService.shared.addFood(name: name, price: price, category: category, imageUrl: imageUrl)
            foodItems.insert(newItem, at: 0)
            return true
        } catch {
            errorMessage = "Failed to add food item"
            return false
        }
    }

    func deleteFood(id: Int) async {
        do {
            try await APIService.shared.deleteFood(id: id)
            foodItems.removeAll { $0.id == id }
        } catch {
            errorMessage = "Failed to delete food item"
        }
    }
}
