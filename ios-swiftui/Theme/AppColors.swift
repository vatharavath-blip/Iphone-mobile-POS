import SwiftUI

struct AppColors {
    // Brand Palette
    static let brandGreen = Color(hex: "0E3B2E")    // Deep Green for Splash & Headers
    static let accentGold = Color(hex: "D4A94A")    // Gold for Active Buttons & Highlights
    
    // Page & Surface Backgrounds (Dark Mode Design System)
    static let bgPage = Color(hex: "0E0E10")        // Darkest Screen Background
    static let bgSurface = Color(hex: "1A1A1D")     // Cards, Nav Bar, Headers
    static let bgSurfaceRaised = Color(hex: "242428") // Dialogs & Popovers
    
    // Status Accents
    static let statusAvailable = Color(hex: "10B981") // Green for Available Tables
    static let statusOccupied = Color(hex: "F43F5E")  // Coral Red for Occupied Tables
    
    static let textPrimary = Color.white
    static let textSecondary = Color(white: 0.7)
    static let borderSubtle = Color(white: 0.2)
}

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (1, 1, 1, 1)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}
