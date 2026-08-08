import SwiftUI

struct MenuView: View {
    @StateObject private var viewModel = MenuViewModel()
    @State private var showAddFoodSheet = false

    let columns = [
        GridItem(.flexible(), spacing: 12),
        GridItem(.flexible(), spacing: 12)
    ]

    var body: some View {
        NavigationView {
            ZStack {
                AppColors.bgPage.ignoresSafeArea()

                VStack(spacing: 12) {
                    // Search Field
                    HStack {
                        Image(systemName: "magnifyingglass")
                            .foregroundColor(.gray)
                        TextField("ស្វែងរកមុខម្ហូប...", text: $viewModel.searchQuery)
                            .foregroundColor(.white)
                    }
                    .padding(10)
                    .background(AppColors.bgSurface)
                    .cornerRadius(10)
                    .padding(.horizontal, 16)
                    .padding(.top, 8)

                    // Category Chips Horizontal Scroll
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(viewModel.categories, id: \.self) { cat in
                                Button(action: {
                                    viewModel.selectedCategory = cat
                                }) {
                                    Text(cat)
                                        .font(.caption)
                                        .fontWeight(viewModel.selectedCategory == cat ? .bold : .medium)
                                        .padding(.horizontal, 14)
                                        .padding(.vertical, 8)
                                        .background(viewModel.selectedCategory == cat ? AppColors.accentGold : AppColors.bgSurface)
                                        .foregroundColor(viewModel.selectedCategory == cat ? AppColors.brandGreen : .white)
                                        .cornerRadius(20)
                                }
                            }
                        }
                        .padding(.horizontal, 16)
                    }

                    // Food Grid
                    if viewModel.isLoading {
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle(tint: AppColors.accentGold))
                            .frame(maxHeight: .infinity)
                    } else if viewModel.filteredItems.isEmpty {
                        VStack(spacing: 12) {
                            Image(systemName: "fork.knife.circle")
                                .font(.system(size: 48))
                                .foregroundColor(.gray)
                            Text("មិនមានមុខម្ហូបឡើយ")
                                .foregroundColor(.gray)
                        }
                        .frame(maxHeight: .infinity)
                    } else {
                        ScrollView {
                            LazyVGrid(columns: columns, spacing: 12) {
                                ForEach(viewModel.filteredItems) { food in
                                    FoodCardView(food: food) {
                                        Task {
                                            await viewModel.deleteFood(id: food.id)
                                        }
                                    }
                                }
                            }
                            .padding(.horizontal, 16)
                        }
                    }
                }
            }
            .navigationTitle("គ្រប់គ្រងម្ហូប")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { showAddFoodSheet = true }) {
                        Image(systemName: "plus.circle.fill")
                            .foregroundColor(AppColors.accentGold)
                    }
                }
            }
            .sheet(isPresented: $showAddFoodSheet) {
                AddEditFoodSheet(categories: viewModel.categories.filter { $0 != "ទាំងអស់ (All)" }) { name, price, category, imageUrl in
                    Task {
                        _ = await viewModel.addFood(name: name, price: price, category: category, imageUrl: imageUrl)
                    }
                }
            }
            .task {
                await viewModel.loadMenu()
            }
        }
    }
}
