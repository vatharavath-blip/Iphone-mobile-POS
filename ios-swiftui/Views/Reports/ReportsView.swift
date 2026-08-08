import SwiftUI

struct ReportsView: View {
    @StateObject private var viewModel = ReportViewModel()
    @State private var showClearConfirmAlert = false
    @State private var selectedOrderForReceipt: OrderModel? = nil

    var body: some View {
        NavigationView {
            ZStack {
                AppColors.bgPage.ignoresSafeArea()

                VStack(spacing: 16) {
                    // Summary KPI Cards
                    if let report = viewModel.salesReport {
                        HStack(spacing: 10) {
                            KPICard(title: "ចំណូលថ្ងៃនេះ", value: "$\(String(format: "%.2f", report.totalSalesToday))", color: AppColors.accentGold)
                            KPICard(title: "ការកុម្មង់សរុប", value: "\(report.totalOrders)", color: AppColors.statusAvailable)
                        }
                        .padding(.horizontal, 16)
                        .padding(.top, 12)

                        HStack {
                            Text("ម្ហូបលក់ដាច់បំផុត:")
                                .font(.caption)
                                .foregroundColor(.gray)
                            Text(report.bestSellingItem)
                                .font(.caption)
                                .fontWeight(.bold)
                                .foregroundColor(AppColors.accentGold)
                            Spacer()
                        }
                        .padding(.horizontal, 16)
                    }

                    // Order History List
                    if viewModel.isLoading {
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle(tint: AppColors.accentGold))
                            .frame(maxHeight: .infinity)
                    } else if let report = viewModel.salesReport, report.orders.isEmpty {
                        VStack(spacing: 12) {
                            Image(systemName: "doc.text.magnifyingglass")
                                .font(.system(size: 48))
                                .foregroundColor(.gray)
                            Text("មិនទាន់មានប្រវត្តិការលក់នៅឡើយទេ")
                                .foregroundColor(.gray)
                        }
                        .frame(maxHeight: .infinity)
                    } else if let report = viewModel.salesReport {
                        List(report.orders) { order in
                            Button(action: {
                                selectedOrderForReceipt = order
                            }) {
                                HStack {
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text("តុ \(order.tableNumber) - ក្បាលវិក្កយបត្រ #\(order.id)")
                                            .font(.subheadline)
                                            .fontWeight(.bold)
                                            .foregroundColor(.white)
                                        Text(order.createdAt ?? "ថ្ងៃនេះ")
                                            .font(.caption2)
                                            .foregroundColor(.gray)
                                    }

                                    Spacer()

                                    VStack(alignment: .trailing, spacing: 4) {
                                        Text("$\(String(format: "%.2f", order.totalUsd))")
                                            .font(.headline)
                                            .fontWeight(.bold)
                                            .foregroundColor(AppColors.accentGold)
                                        Text("៛\(Int(order.totalKhr))")
                                            .font(.caption2)
                                            .foregroundColor(.gray)
                                    }
                                }
                                .padding(.vertical, 4)
                            }
                            .listRowBackground(AppColors.bgSurface)
                        }
                        .listStyle(PlainListStyle())
                    }
                }
            }
            .navigationTitle("របាយការណ៍លក់")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { showClearConfirmAlert = true }) {
                        Image(systemName: "trash")
                            .foregroundColor(.red.opacity(0.9))
                    }
                }
            }
            .alert("លុបប្រវត្តិការលក់", isPresented: $showClearConfirmAlert) {
                Button("No", role: .cancel) { }
                Button("Yes", role: .destructive) {
                    Task {
                        _ = await viewModel.clearHistory()
                    }
                }
            } message: {
                Text("តើអ្នកប្រាកដជាចង់លុបប្រវត្តិការលក់ទាំងអស់មែនទេ? (លុបហើយមិនអាចត្រឡប់វិញបានទេ)")
            }
            .sheet(item: $selectedOrderForReceipt) { order in
                OrderDetailSheet(order: order)
            }
            .task {
                await viewModel.loadReport()
            }
        }
    }
}

struct KPICard: View {
    let title: String
    let value: String
    let color: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.caption)
                .foregroundColor(.gray)
            Text(value)
                .font(.title3)
                .fontWeight(.bold)
                .foregroundColor(color)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .background(AppColors.bgSurface)
        .cornerRadius(12)
    }
}
