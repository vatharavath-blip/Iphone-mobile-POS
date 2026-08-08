import SwiftUI

struct TablesView: View {
    @StateObject private var viewModel = TableViewModel()
    @State private var showAddTableSheet = false
    @State private var selectedTableForOrder: TableModel? = nil
    @State private var showOrderView = false

    let columns = [
        GridItem(.flexible(), spacing: 12),
        GridItem(.flexible(), spacing: 12)
    ]

    var body: some View {
        NavigationView {
            ZStack {
                AppColors.bgPage.ignoresSafeArea()

                VStack(spacing: 16) {
                    // 3-Across Compact Stat Bar
                    HStack(spacing: 8) {
                        StatCard(title: "សរុប", value: "\(viewModel.totalTables)", color: AppColors.accentGold)
                        StatCard(title: "ទំនេរ", value: "\(viewModel.availableTables)", color: AppColors.statusAvailable)
                        StatCard(title: "មានភ្ញៀវ", value: "\(viewModel.occupiedTables)", color: AppColors.statusOccupied)
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 12)

                    // Tables Grid
                    if viewModel.isLoading {
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle(tint: AppColors.accentGold))
                            .frame(maxHeight: .infinity)
                    } else if viewModel.tables.isEmpty {
                        VStack(spacing: 12) {
                            Image(systemName: "square.grid.2x2")
                                .font(.system(size: 48))
                                .foregroundColor(.gray)
                            Text("មិនទាន់មានតុនៅឡើយទេ")
                                .foregroundColor(.gray)
                        }
                        .frame(maxHeight: .infinity)
                    } else {
                        ScrollView {
                            LazyVGrid(columns: columns, spacing: 12) {
                                ForEach(viewModel.tables) { table in
                                    TableCard(table: table) {
                                        selectedTableForOrder = table
                                        showOrderView = true
                                    } onToggleStatus: {
                                        Task {
                                            await viewModel.toggleTableStatus(table: table)
                                        }
                                    }
                                }
                            }
                            .padding(.horizontal, 16)
                        }
                    }
                }
            }
            .navigationTitle("គ្រប់គ្រងតុ")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { showAddTableSheet = true }) {
                        Image(systemName: "plus.circle.fill")
                            .foregroundColor(AppColors.accentGold)
                    }
                }
            }
            .sheet(isPresented: $showAddTableSheet) {
                AddTableSheet { number in
                    Task {
                        _ = await viewModel.addTable(number: number)
                    }
                }
            }
            .sheet(isPresented: $showOrderView) {
                if let table = selectedTableForOrder {
                    OrderView(table: table)
                }
            }
            .task {
                await viewModel.loadTables()
            }
        }
    }
}

// 3-Across Stat Card Component
struct StatCard: View {
    let title: String
    let value: String
    let color: Color

    var body: some View {
        VStack(spacing: 4) {
            Text(title)
                .font(.caption)
                .foregroundColor(.gray)
            Text(value)
                .font(.headline)
                .fontWeight(.bold)
                .foregroundColor(color)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 10)
        .background(AppColors.bgSurface)
        .cornerRadius(10)
    }
}

// Table Card Component with 3px Left-Edge Status Bar
struct TableCard: View {
    let table: TableModel
    let onTap: () -> Void
    let onToggleStatus: () -> Void

    var isAvailable: Bool {
        table.status == .available
    }

    var accentColor: Color {
        isAvailable ? AppColors.statusAvailable : AppColors.statusOccupied
    }

    var body: some View {
        HStack(spacing: 0) {
            // 3px Left-Edge Bar
            Rectangle()
                .fill(accentColor)
                .frame(width: 4)

            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Text("តុ \(table.number)")
                        .font(.title3)
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                    Spacer()
                    // Pill Badge
                    HStack(spacing: 4) {
                        Circle()
                            .fill(accentColor)
                            .frame(width: 6, height: 6)
                        Text(isAvailable ? "ទំនេរ" : "មានភ្ញៀវ")
                            .font(.caption2)
                            .fontWeight(.medium)
                            .foregroundColor(accentColor)
                    }
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(accentColor.opacity(0.15))
                    .cornerRadius(12)
                }

                if !isAvailable {
                    Text("\(table.guestCount) នាក់ · \(table.elapsedMinutes) នាទី")
                        .font(.caption)
                        .foregroundColor(.gray)
                }

                HStack {
                    Button(action: onTap) {
                        Text("កុម្មង់")
                            .font(.caption)
                            .fontWeight(.bold)
                            .foregroundColor(AppColors.brandGreen)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background(AppColors.accentGold)
                            .cornerRadius(8)
                    }

                    Spacer()

                    Button(action: onToggleStatus) {
                        Image(systemName: isAvailable ? "person.fill.checkmark" : "arrow.utensils")
                            .font(.caption)
                            .foregroundColor(accentColor)
                            .padding(8)
                            .background(AppColors.bgSurfaceRaised)
                            .cornerRadius(8)
                    }
                }
            }
            .padding(12)
        }
        .background(AppColors.bgSurface)
        .cornerRadius(12)
    }
}
