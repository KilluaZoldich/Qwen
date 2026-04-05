//
//  Theme.swift
//  LuxeTV
//
//  High Fashion Design System - Colors, Typography, Spacing
//

import SwiftUI

// MARK: - Color Palette
extension Color {
    // Primary palette - Elegant dark theme
    static let luxeBlack = Color(hex: "0A0A0A")
    static let luxeCharcoal = Color(hex: "141414")
    static let luxeGraphite = Color(hex: "1C1C1C")
    
    // Accent colors - Subtle luxury
    static let luxeGold = Color(hex: "D4AF37")
    static let luxeChampagne = Color(hex: "F7E7CE")
    static let luxeSilver = Color(hex: "C0C0C0")
    
    // Functional colors
    static let luxeWhite = Color(hex: "FAFAFA")
    static let luxeGray = Color(hex: "8E8E93")
    static let luxeRed = Color(hex: "E50914") // Netflix-inspired accent
    
    // Background layers
    static let backgroundPrimary = luxeBlack
    static let backgroundSecondary = luxeCharcoal
    static let backgroundTertiary = luxeGraphite
    
    // Text colors
    static let textPrimary = luxeWhite
    static let textSecondary = luxeSilver
    static let textTertiary = luxeGray
}

// MARK: - Hex Color Initializer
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
            (a, r, g, b) = (255, 0, 0, 0)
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

// MARK: - Typography
struct LuxeTypography {
    static let largeTitle = Font.system(size: 48, weight: .light, design: .default)
    static let title = Font.system(size: 34, weight: .regular, design: .default)
    static let title2 = Font.system(size: 28, weight: .medium, design: .default)
    static let title3 = Font.system(size: 22, weight: .medium, design: .default)
    static let headline = Font.system(size: 17, weight: .semibold, design: .default)
    static let body = Font.system(size: 17, weight: .regular, design: .default)
    static let callout = Font.system(size: 16, weight: .regular, design: .default)
    static let subheadline = Font.system(size: 15, weight: .regular, design: .default)
    static let footnote = Font.system(size: 13, weight: .regular, design: .default)
    static let caption = Font.system(size: 12, weight: .regular, design: .default)
    static let caption2 = Font.system(size: 11, weight: .regular, design: .default)
}

// MARK: - Spacing & Layout
struct LuxeSpacing {
    static let xs: CGFloat = 4
    static let sm: CGFloat = 8
    static let md: CGFloat = 16
    static let lg: CGFloat = 24
    static let xl: CGFloat = 32
    static let xxl: CGFloat = 48
    static let huge: CGFloat = 64
}

// MARK: - Corner Radius
struct LuxeRadius {
    static let sm: CGFloat = 4
    static let md: CGFloat = 8
    static let lg: CGFloat = 12
    static let xl: CGFloat = 16
    static let xxl: CGFloat = 24
    static let circle: CGFloat = 999
}

// MARK: - Shadows
struct LuxeShadows {
    static let subtle = Shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)
    static let medium = Shadow(color: .black.opacity(0.15), radius: 8, x: 0, y: 4)
    static let large = Shadow(color: .black.opacity(0.2), radius: 16, x: 0, y: 8)
    static let glow = Shadow(color: .luxeGold.opacity(0.3), radius: 12, x: 0, y: 0)
}

struct Shadow {
    let color: Color
    let radius: CGFloat
    let x: CGFloat
    let y: CGFloat
}

// MARK: - Animation
struct LuxeAnimation {
    static let swift = Animation.easeOut(duration: 0.2)
    static let smooth = Animation.easeInOut(duration: 0.35)
    static let elegant = Animation.spring(response: 0.5, dampingFraction: 0.8, blendDuration: 0.3)
    static let slow = Animation.easeInOut(duration: 0.6)
}
