import SwiftUI

extension Color {
    // App theme colors
    static let primaryApp = Color("AppPrimaryColor")
    static let secondaryApp = Color("AppSecondaryColor")
    static let accentApp = Color("AccentColor")
    static let backgroundApp = Color("BackgroundColor")
    
    // Semantic colors
    static let success = Color.green
    static let warning = Color.yellow
    static let error = Color.red
    static let info = Color.blue
    
    // Text colors
    static let textPrimary = Color.primary
    static let textSecondary = Color.secondary
    
    // Chore status colors
    static let choreCompleted = Color.green.opacity(0.8)
    static let choreOverdue = Color.red.opacity(0.8)
    static let choreUpcoming = Color.orange.opacity(0.8)
    
    // Gradient backgrounds
    static let appGradientStart = Color("GradientStart")
    static let appGradientEnd = Color("GradientEnd")
    
    // Create a color from hex string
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
            (a, r, g, b) = (1, 1, 1, 0)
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

// Common gradients
extension LinearGradient {
    static let primaryGradient = LinearGradient(
        gradient: Gradient(colors: [Color.appGradientStart, Color.appGradientEnd]),
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
}
