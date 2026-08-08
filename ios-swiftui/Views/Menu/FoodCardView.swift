import SwiftUI

struct FoodCardView: View {
    let food: FoodItem
    let onDelete: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            ZStack(alignment: .topTrailing) {
                // Image or Placeholder
                Rectangle()
                    .fill(AppColors.bgSurfaceRaised)
                    .aspectRatio(1.3, contentMode: .fit)
                    .overlay(
                        Image(systemName: "photo")
                            .font(.largeTitle)
                            .foregroundColor(.gray.opacity(0.5))
                    )
                    .cornerRadius(8)

                Button(action: onDelete) {
                    Image(systemName: "trash.fill")
                        .font(.caption2)
                        .padding(6)
                        .background(Color.red.opacity(0.8))
                        .foregroundColor(.white)
                        .clipShape(Circle())
                        .padding(6)
                }
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(food.name)
                    .font(.subheadline)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
                    .lineLimit(1)

                Text(food.category)
                    .font(.caption2)
                    .foregroundColor(AppColors.accentGold)

                HStack {
                    Text("$\(String(format: "%.2f", food.price))")
                        .font(.headline)
                        .fontWeight(.heavy)
                        .foregroundColor(AppColors.accentGold)

                    Spacer()

                    Text("៛\(Int(round(food.price * 4100)))")
                        .font(.caption2)
                        .foregroundColor(.gray)
                }
            }
            .padding(.horizontal, 4)
            .padding(.bottom, 6)
        }
        .padding(8)
        .background(AppColors.bgSurface)
        .cornerRadius(12)
    }
}
