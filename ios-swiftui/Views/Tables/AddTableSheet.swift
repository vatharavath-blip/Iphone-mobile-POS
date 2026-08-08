import SwiftUI

struct AddTableSheet: View {
    @Environment(\.dismiss) private var dismiss
    @State private var tableNumber = ""
    let onAdd: (String) -> Void

    var body: some View {
        NavigationView {
            ZStack {
                AppColors.bgSurfaceRaised.ignoresSafeArea()

                VStack(spacing: 20) {
                    Text("បន្ថែមតុថ្មី")
                        .font(.headline)
                        .foregroundColor(.white)
                        .padding(.top, 16)

                    TextField("លេខតុ (ឧទាហរណ៍: 07)", text: $tableNumber)
                        .textFieldStyle(PlainTextFieldStyle())
                        .padding()
                        .background(AppColors.bgSurface)
                        .cornerRadius(10)
                        .foregroundColor(.white)
                        .padding(.horizontal, 20)

                    Button(action: {
                        if !tableNumber.trimmingCharacters(in: .whitespaces).isEmpty {
                            onAdd(tableNumber.trimmingCharacters(in: .whitespaces))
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
                            .padding(.horizontal, 20)
                    }

                    Spacer()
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
        }
    }
}
