import SwiftUI

struct AddEditFoodSheet: View {
    @Environment(\.dismiss) private var dismiss
    let categories: [String]
    let onSave: (String, Double, String, String?) -> Void

    @State private var name = ""
    @State private var priceString = ""
    @State private var selectedCategory = ""
    @State private var imageUrl = ""

    var body: some View {
        NavigationView {
            ZStack {
                AppColors.bgSurfaceRaised.ignoresSafeArea()

                ScrollView {
                    VStack(alignment: .leading, spacing: 16) {
                        Text("បន្ថែមមុខម្ហូបថ្មី")
                            .font(.headline)
                            .foregroundColor(.white)
                            .padding(.top, 16)

                        // Name
                        VStack(alignment: .leading, spacing: 6) {
                            Text("ឈ្មោះមុខម្ហូប").font(.caption).foregroundColor(.gray)
                            TextField("ឧទាហរណ៍: សាច់គោអាំងប្រហុក", text: $name)
                                .padding(12)
                                .background(AppColors.bgSurface)
                                .cornerRadius(8)
                                .foregroundColor(.white)
                        }

                        // Price
                        VStack(alignment: .leading, spacing: 6) {
                            Text("តម្លៃ ($ USD)").font(.caption).foregroundColor(.gray)
                            TextField("ឧទាហរណ៍: 7.50", text: $priceString)
                                .keyboardType(.decimalPad)
                                .padding(12)
                                .background(AppColors.bgSurface)
                                .cornerRadius(8)
                                .foregroundColor(.white)
                        }

                        // Category Picker
                        VStack(alignment: .leading, spacing: 6) {
                            Text("ប្រភេទ").font(.caption).foregroundColor(.gray)
                            Picker("ជ្រើសរើសប្រភេទ", selection: $selectedCategory) {
                                ForEach(categories, id: \.self) { cat in
                                    Text(cat).tag(cat)
                                }
                            }
                            .pickerStyle(MenuPickerStyle())
                            .padding(8)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(AppColors.bgSurface)
                            .cornerRadius(8)
                            .accentColor(AppColors.accentGold)
                        }

                        // Image URL (Optional)
                        VStack(alignment: .leading, spacing: 6) {
                            Text("Link រូបភាព (Optional)").font(.caption).foregroundColor(.gray)
                            TextField("https://...", text: $imageUrl)
                                .padding(12)
                                .background(AppColors.bgSurface)
                                .cornerRadius(8)
                                .foregroundColor(.white)
                        }

                        Button(action: {
                            if let price = Double(priceString), !name.isEmpty, !selectedCategory.isEmpty {
                                onSave(name, price, selectedCategory, imageUrl.isEmpty ? nil : imageUrl)
                                dismiss()
                            }
                        }) {
                            Text("រក្សាទុក")
                                .font(.headline)
                                .foregroundColor(AppColors.brandGreen)
                                .frame(maxWidth: .infinity)
                                .frame(height: 48)
                                .background(AppColors.accentGold)
                                .cornerRadius(10)
                        }
                        .padding(.top, 10)
                    }
                    .padding(20)
                }
            }
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("បោះបង់") {
                        dismiss()
                    }
                    .foregroundColor(.gray)
                }
            }
            .onAppear {
                if let first = categories.first {
                    selectedCategory = first
                }
            }
        }
    }
}
