import Foundation
import Combine

@MainActor
class TableViewModel: ObservableObject {
    @Published var tables: [TableModel] = []
    @Published var isLoading: Bool = false
    @Published var errorMessage: String? = nil

    var totalTables: Int { tables.count }
    var availableTables: Int { tables.filter { $0.status == .available }.count }
    var occupiedTables: Int { tables.filter { $0.status == .occupied }.count }

    func loadTables() async {
        isLoading = true
        errorMessage = nil
        do {
            tables = try await APIService.shared.fetchTables()
        } catch {
            errorMessage = "Failed to load tables: \(error.localizedDescription)"
        }
        isLoading = false
    }

    func addTable(number: String) async -> Bool {
        do {
            let newTable = try await APIService.shared.addTable(number: number)
            tables.append(newTable)
            return true
        } catch {
            errorMessage = "Failed to add table"
            return false
        }
    }

    func toggleTableStatus(table: TableModel) async {
        let newStatus: TableStatus = (table.status == .available) ? .occupied : .available
        let guestCount = (newStatus == .occupied) ? 2 : 0
        let elapsed = (newStatus == .occupied) ? 15 : 0

        do {
            let updated = try await APIService.shared.updateTableStatus(
                id: table.id,
                status: newStatus,
                guestCount: guestCount,
                elapsedMinutes: elapsed
            )
            if let index = tables.firstIndex(where: { $0.id == table.id }) {
                tables[index] = updated
            }
        } catch {
            errorMessage = "Failed to update table status"
        }
    }
}
