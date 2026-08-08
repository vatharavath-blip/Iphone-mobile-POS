import SwiftUI

struct SplashView: View {
    @State private var isPulsing = false
    @State private var navigateToMain = false

    var body: some View {
        if navigateToMain {
            MainTabView()
        } else {
            ZStack {
                AppColors.brandGreen
                    .ignoresSafeArea()

                // Decorative floating gold circles
                VStack {
                    HStack {
                        Circle()
                            .fill(AppColors.accentGold.opacity(0.08))
                            .frame(width: 250, height: 250)
                            .offset(x: -80, y: -40)
                        Spacer()
                    }
                    Spacer()
                    HStack {
                        Spacer()
                        Circle()
                            .fill(AppColors.accentGold.opacity(0.06))
                            .frame(width: 280, height: 280)
                            .offset(x: 70, y: 50)
                    }
                }

                // Main Content
                VStack(spacing: 24) {
                    Spacer()

                    // Glowing Pulsing Logo Frame
                    ZStack {
                        Circle()
                            .fill(Color.black.opacity(0.25))
                            .frame(width: 140, height: 140)
                            .overlay(
                                Circle()
                                    .stroke(AppColors.accentGold, lineWidth: 2.5)
                                    .shadow(color: AppColors.accentGold.opacity(0.4), radius: 15)
                            )
                            .scaleEffect(isPulsing ? 1.05 : 0.98)
                            .animation(.easeInOut(duration: 2.5).repeatForever(autoreverses: true), value: isPulsing)

                        Image(systemName: "flame.fill")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 60, height: 60)
                            .foregroundColor(AppColors.accentGold)
                    }

                    // Khmer Ornate Wordmark "ផ្ទះគោជុំ"
                    VStack(spacing: 8) {
                        Text("ផ្ទះគោជុំ")
                            .font(.system(size: 36, weight: .bold))
                            .foregroundColor(AppColors.accentGold)

                        Text("Welcome to Mobile POS")
                            .font(.subheadline)
                            .foregroundColor(.white.opacity(0.8))
                    }

                    Spacer()

                    // Action Button "ចាប់ផ្តើម" (Get Started)
                    Button(action: {
                        withAnimation {
                            navigateToMain = true
                        }
                    }) {
                        HStack {
                            Text("ចាប់ផ្តើម")
                                .font(.headline)
                                .fontWeight(.bold)
                            Image(systemName: "arrow.right")
                        }
                        .foregroundColor(AppColors.brandGreen)
                        .frame(maxWidth: .infinity)
                        .frame(height: 52)
                        .background(AppColors.accentGold)
                        .cornerRadius(12)
                        .padding(.horizontal, 24)
                    }
                    .padding(.bottom, 32)
                }
            }
            .onAppear {
                isPulsing = true
            }
        }
    }
}

#Preview {
    SplashView()
}
