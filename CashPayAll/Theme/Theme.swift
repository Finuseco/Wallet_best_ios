import SwiftUI

extension Color {
    init(hex: UInt32, alpha: Double = 1) {
        self.init(.sRGB,
                  red: Double((hex >> 16) & 0xFF) / 255,
                  green: Double((hex >> 8) & 0xFF) / 255,
                  blue: Double(hex & 0xFF) / 255,
                  opacity: alpha)
    }
}

// Port de ui/theme/Color.kt
enum Toofan {
    static let mainDark = Color(hex: 0x0F172A)
    static let bodyText = Color(hex: 0x64748B)
    static let bg = Color(hex: 0xF6F8FC)
    static let white = Color.white
    static let green = Color(hex: 0x00C48C)
    static let grey1 = Color(hex: 0xE2E8F0)
    static let linkPink = Color(hex: 0xFF5887)
    static let orange = Color(hex: 0xFF8A71)
    static let blue = Color(hex: 0x55ACEE)
    static let yellow = Color(hex: 0xEECC55)

    static let darkBackground = Color(hex: 0x121438)
    static let darkSurface = Color(hex: 0x1B1D4D)
    static let darkSurfaceVariant = Color(hex: 0x262963)
    static let darkTextSecondary = Color(hex: 0xA5A7C4)

    static let success = Color(hex: 0x3EB290)
    static let error = Color(hex: 0xFF4868)
}

// Port de ui/theme/Type.kt (police Mulish)
enum MulishWeight {
    case regular, medium, semibold, bold
    var fontName: String {
        switch self {
        case .regular: return "Mulish-Regular"
        case .medium: return "Mulish-Medium"
        case .semibold: return "Mulish-SemiBold"
        case .bold: return "Mulish-Bold"
        }
    }
}

extension Font {
    static func mulish(_ size: CGFloat, _ weight: MulishWeight = .regular) -> Font {
        .custom(weight.fontName, size: size)
    }

    static let headlineLarge = Font.mulish(36, .bold)
    static let headlineMedium = Font.mulish(28, .bold)
    static let headlineSmall = Font.mulish(22, .bold)
    static let titleLarge = Font.mulish(20, .bold)
    static let titleMedium = Font.mulish(16, .semibold)
    static let titleSmall = Font.mulish(14, .semibold)
    static let bodyLarge = Font.mulish(16)
    static let bodyMedium = Font.mulish(14)
    static let bodySmall = Font.mulish(12)
    static let labelLarge = Font.mulish(14, .semibold)
    static let labelMedium = Font.mulish(12, .medium)
    static let labelSmall = Font.mulish(11, .medium)
}
