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
    // Palette alignée sur l'application Android (ui/theme/Color.kt)
    static let mainDark = Color(hex: 0x190A28)
    static let bodyText = Color(hex: 0x7B42AD)
    static let bg = Color(hex: 0xF7F3FB)
    static let white = Color.white
    static let green = Color(hex: 0x108A43)
    static let grey1 = Color(hex: 0xE6DCF0)
    static let linkPink = Color(hex: 0x7A22D4)
    static let orange = Color(hex: 0x7A22D4)
    static let blue = Color(hex: 0x59158D)
    static let yellow = Color(hex: 0xF59E0B)

    static let darkBackground = Color(hex: 0x190A28)
    static let darkSurface = Color(hex: 0x2A0E42)
    static let darkSurfaceVariant = Color(hex: 0x59158D)
    static let darkTextSecondary = Color(hex: 0xA5A7C4)

    static let success = Color(hex: 0x108A43)
    static let error = Color(hex: 0xDC2626)

    static let brandPurple = Color(hex: 0x7A22D4)
    static let brandViolet = Color(hex: 0x8B3FE8)
    static let brandIndigo = Color(hex: 0x5B5BE6)
    static let brandSky = Color(hex: 0x4A8BF5)
    static let brandMagenta = Color(hex: 0xB04ADF)
    static let brandOrchid = Color(hex: 0x9B5CF0)
    static let brandDeepViolet = Color(hex: 0x4A2A9E)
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
