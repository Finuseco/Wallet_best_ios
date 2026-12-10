import SwiftUI

/// Port de PinDots.kt
/// Rangée de points (espacement 14), 12pt si rempli / 10pt sinon (spring),
/// couleur animée : erreur #FF4868, rempli ToofanMainDark, vide #BDC5D2.
struct PinDots: View {
    let pinLength: Int
    var maxDigits: Int = 4
    var isError: Bool = false

    var body: some View {
        HStack(spacing: 14) {
            ForEach(0..<maxDigits, id: \.self) { index in
                let filled = index < pinLength
                Circle()
                    .fill(color(filled: filled))
                    .frame(width: filled ? 12 : 10, height: filled ? 12 : 10)
                    .animation(.spring(), value: filled)
                    .animation(.easeInOut(duration: 0.3), value: isError)
            }
        }
    }

    private func color(filled: Bool) -> Color {
        if isError { return Color(hex: 0xFF4868) }
        return filled ? Toofan.mainDark : Color(hex: 0xBDC5D2)
    }
}
