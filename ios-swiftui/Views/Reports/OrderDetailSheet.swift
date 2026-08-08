import SwiftUI

struct OrderDetailSheet: View {
    @Environment(\.dismiss) private var dismiss
    let order: OrderModel

    var body: some View {
        NavigationView {
            ZStack {
                AppColors.bgSurfaceRaised.ignoresSafeArea()

                VStack(spacing: 16) {
                    // Header Logo & Receipt Title
                    VStack(spacing: 6) {
                        Image(systemName: "flame.fill")
                            .font(.largeTitle)
                            .foregroundColor(AppColors.accentGold)
                        Text("វិក្កយបត្រ - ផ្ទះគោជុំ")
                            .font(.headline)
                            .fontWeight(.bold)
                            .foregroundColor(.white)
                        Text("តុ \(order.tableNumber) · Order #\(order.id)")
                            .font(.caption)
                            .foregroundColor(.gray)
                    }
                    .padding(.top, 16)

                    Divider().background(AppColors.borderSubtle)

                    // Receipt Item List
                    if let items = order.items {
                        ScrollView {
                            VStack(spacing: 10) {
                                ForEach(items) { item in
                                    HStack {
                                        Text(item.name)
                                            .font(.subheadline)
                                            .foregroundColor(.white)
                                        Spacer()
                                        Text("\(item.qty) x $\(String(format: "%.2f", item.price))")
                                            .font(.caption)
                                            .foregroundColor(.gray)
                                        Text("$\(String(format: "%.2f", item.subtotal))")
                                            .font(.subheadline)
                                            .fontWeight(.bold)
                                            .foregroundColor(AppColors.accentGold)
                                    }
                                }
                            }
                            .padding(.horizontal, 20)
                        }
                    }

                    Divider().background(AppColors.borderSubtle)

                    // Receipt Totals
                    VStack(spacing: 8) {
                        HStack {
                            Text("សរុប ($ USD)").foregroundColor(.gray)
                            Spacer()
                            Text("$\(String(format: "%.2f", order.totalUsd))")
                                .font(.title3)
                                .fontWeight(.bold)
                                .foregroundColor(AppColors.accentGold)
                        }

                        HStack {
                            Text("សរុប (៛ KHR)").foregroundColor(.gray)
                            Spacer()
                            Text("៛\(Int(order.totalKhr))")
                                .font(.headline)
                                .foregroundColor(.white)
                        }
                    }
                    .padding(.horizontal, 20)

                    Spacer()
                }
            }
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("បិទ") {
                        dismiss()
                    }
                    .foregroundColor(.gray)
                }
            }
        }
    }
}
