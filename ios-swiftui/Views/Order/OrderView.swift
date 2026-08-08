import SwiftUI

struct OrderView: View {
    @Environment(\.dismiss) private var dismiss
    let table: TableModel

    @StateObject private var menuViewModel = MenuViewModel()
    @StateObject private var orderViewModel = OrderViewModel()

    var body: some View {
        NavigationView {
            ZStack {
                AppColors.bgPage.ignoresSafeArea()

                VStack(spacing: 0) {
                    // Header Bar
                    HStack {
                        VStack(alignment: .leading) {
                            Text("កុម្មង់ម្ហូប - តុ \(table.number)")
                                .font(.headline)
                                .fontWeight(.bold)
                                .foregroundColor(.white)
                            Text("ជ្រើសរើសម្ហូបសម្រាប់តុនេះ")
                                .font(.caption)
                                .foregroundColor(.gray)
                        }
                        Spacer()
                    }
                    .padding()
                    .background(AppColors.bgSurface)

                    // Main Split Content (Menu list top / Cart list bottom)
                    ScrollView {
                        VStack(alignment: .leading, spacing: 16) {
                            // Menu Grid Selection
                            Text("បញ្ជីមុខម្ហូប")
                                .font(.subheadline)
                                .fontWeight(.bold)
                                .foregroundColor(AppColors.accentGold)
                                .padding(.horizontal)
                                .padding(.top, 12)

                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 10) {
                                    ForEach(menuViewModel.foodItems) { food in
                                        Button(action: {
                                            orderViewModel.addToCart(food: food)
                                        }) {
                                            VStack(alignment: .leading, spacing: 4) {
                                                Text(food.name)
                                                    .font(.caption)
                                                    .fontWeight(.bold)
                                                    .foregroundColor(.white)
                                                    .lineLimit(1)
                                                Text("$\(String(format: "%.2f", food.price))")
                                                    .font(.caption)
                                                    .foregroundColor(AppColors.accentGold)
                                            }
                                            .padding(10)
                                            .frame(width: 110, height: 60)
                                            .background(AppColors.bgSurface)
                                            .cornerRadius(8)
                                        }
                                    }
                                }
                                .padding(.horizontal)
                            }

                            Divider().background(AppColors.borderSubtle).padding(.vertical, 8)

                            // Cart Items List
                            Text("មុខម្ហូបដែលបានជ្រើសរើស (\(orderViewModel.cartItems.count))")
                                .font(.subheadline)
                                .fontWeight(.bold)
                                .foregroundColor(.white)
                                .padding(.horizontal)

                            if orderViewModel.cartItems.isEmpty {
                                Text("មិនទាន់បានជ្រើសរើសមុខម្ហូបឡើយ")
                                    .font(.caption)
                                    .foregroundColor(.gray)
                                    .padding(.horizontal)
                            } else {
                                VStack(spacing: 8) {
                                    ForEach(orderViewModel.cartItems) { item in
                                        HStack {
                                            VStack(alignment: .leading, spacing: 2) {
                                                Text(item.name)
                                                    .font(.subheadline)
                                                    .fontWeight(.bold)
                                                    .foregroundColor(.white)
                                                Text("$\(String(format: "%.2f", item.price)) x \(item.qty)")
                                                    .font(.caption)
                                                    .foregroundColor(.gray)
                                            }

                                            Spacer()

                                            // Quantity Stepper (- / +)
                                            HStack(spacing: 12) {
                                                Button(action: {
                                                    orderViewModel.updateQty(foodItemId: item.foodItemId, delta: -1)
                                                }) {
                                                    Image(systemName: "minus.circle.fill")
                                                        .foregroundColor(.red.opacity(0.8))
                                                }

                                                Text("\(item.qty)")
                                                    .font(.subheadline)
                                                    .fontWeight(.bold)
                                                    .foregroundColor(.white)

                                                Button(action: {
                                                    orderViewModel.updateQty(foodItemId: item.foodItemId, delta: 1)
                                                }) {
                                                    Image(systemName: "plus.circle.fill")
                                                        .foregroundColor(AppColors.accentGold)
                                                }
                                            }
                                        }
                                        .padding(12)
                                        .background(AppColors.bgSurface)
                                        .cornerRadius(8)
                                    }
                                }
                                .padding(.horizontal)
                            }
                        }
                    }

                    // Bottom Total & Checkout Bar
                    VStack(spacing: 12) {
                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                Text("សរុបត្រូវទូទាត់")
                                    .font(.caption)
                                    .foregroundColor(.gray)
                                Text("$\(String(format: "%.2f", orderViewModel.totalUsd))")
                                    .font(.title2)
                                    .fontWeight(.heavy)
                                    .foregroundColor(AppColors.accentGold)
                            }

                            Spacer()

                            Text("៛\(Int(orderViewModel.totalKhr))")
                                .font(.headline)
                                .fontWeight(.bold)
                                .foregroundColor(.white)
                        }

                        Button(action: {
                            Task {
                                let success = await orderViewModel.checkout()
                                if success {
                                    dismiss()
                                }
                            }
                        }) {
                            if orderViewModel.isProcessingCheckout {
                                ProgressView()
                                    .progressViewStyle(CircularProgressViewStyle(tint: AppColors.brandGreen))
                            } else {
                                HStack {
                                    Image(systemName: "creditcard.fill")
                                    Text("គិតលុយ (Checkout)")
                                        .font(.headline)
                                        .fontWeight(.bold)
                                }
                                .foregroundColor(AppColors.brandGreen)
                                .frame(maxWidth: .infinity)
                                .frame(height: 48)
                                .background(orderViewModel.cartItems.isEmpty ? Color.gray : AppColors.accentGold)
                                .cornerRadius(10)
                            }
                        }
                        .disabled(orderViewModel.cartItems.isEmpty || orderViewModel.isProcessingCheckout)
                    }
                    .padding()
                    .background(AppColors.bgSurface)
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
            .onAppear {
                orderViewModel.selectedTable = table
            }
            .task {
                await menuViewModel.loadMenu()
            }
        }
    }
}
