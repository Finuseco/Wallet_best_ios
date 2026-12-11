import SwiftUI

/// Fond commun des écrans d'authentification (image fintech + voile), équivalent des Box/Image répétés en Kotlin.
struct AuthBackground: View {
    var body: some View {
        ZStack {
            Toofan.bg
            Color.clear.overlay(Image(bundle: "fintech_bg_person_1790609860029").resizable().scaledToFill()).clipped()
            LinearGradient(colors: [Color(hex: 0x070F22, alpha: 0.13), Color(hex: 0x0F1E3D, alpha: 0.2),
                                    Color(hex: 0x050B17, alpha: 0.33)], startPoint: .top, endPoint: .bottom)
        }
        .ignoresSafeArea()
    }
}

/// Bandeau d'erreur rose (Surface 0xFFFFECEF).
struct AuthErrorBanner: View {
    let message: String
    var iconSize: CGFloat = 16
    var fontSize: CGFloat = 12
    var padding: CGFloat = 10

    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: "exclamationmark.triangle.fill").foregroundColor(Toofan.error)
                .font(.system(size: iconSize))
            Text(message).font(.mulish(fontSize)).foregroundColor(Toofan.error)
            Spacer(minLength: 0)
        }
        .padding(padding)
        .background(RoundedRectangle(cornerRadius: 10).fill(Color(hex: 0xFFECEF)))
    }
}
