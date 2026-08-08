import Foundation
import Combine

@MainActor
class ReportViewModel: ObservableObject {
    @Published var salesReport: SalesReportData? = nil
    @Published var isLoading: Bool = false
    @Published var errorMessage: String? = nil

    func loadReport() async {
        isLoading = true
        errorMessage = nil
        do {
            salesReport = try await APIService.shared.fetchSalesReport()
        } catch {
            errorMessage = "Failed to load sales report: \(error.localizedDescription)"
        }
        isLoading = false
    }

    func clearHistory() async -> Bool {
        do {
            try await APIService.shared.clearSalesHistory()
            await loadReport()
            return true
        } catch {
            errorMessage = "Failed to clear sales history"
            return false
        }
    }
}
