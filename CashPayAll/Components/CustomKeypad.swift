import SwiftUI

/// Port de CustomKeypad.kt
struct CustomKeypad: View {
    let onDigit: (String) -> Void
    let onBackspace: () -> Void
    var onBiometric: (() -> Void)? = nil

    private let rows = [["1", "2", "3"], ["4", "5", "6"], ["7", "8", "9"]]

    var body: some View {
        VStack(spacing: 14) {
            ForEach(rows, id: \.self) { row in
                HStack(spacing: 14) {
                    ForEach(row, id: \.self) { digit in
                        KeypadKey(background: Toofan.white, border: nil, action: { onDigit(digit) }) {
                            Text(digit).font(.system(size: 26, weight: .bold)).foregroundColor(Toofan.mainDark)
                        }
                    }
                }
            }
            HStack(spacing: 14) {
                if let onBiometric {
                    KeypadKey(background: Color(hex: 0xE8F7F0),
                              border: Toofan.green.opacity(0.6), action: onBiometric) {
                        Image(bundle: "toofan_fingerprint")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 38, height: 38)
                    }
                    .accessibilityLabel("Empreinte biométrique")
                } else {
                    Color.clear.frame(maxWidth: .infinity, minHeight: 70)
                }
                KeypadKey(background: Toofan.white, border: nil, action: { onDigit("0") }) {
                    Text("0").font(.system(size: 26, weight: .bold)).foregroundColor(Toofan.mainDark)
                }
                KeypadKey(background: Toofan.white, border: nil, action: onBackspace) {
                    Image(bundle: "toofan_backspace")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 30, height: 30)
                }
                .accessibilityLabel("Effacer")
            }
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 6)
    }
}

private struct KeypadKey<Content: View>: View {
    let background: Color
    let border: Color?
    let action: () -> Void
    @ViewBuilder let content: () -> Content

    var body: some View {
        Button(action: action) {
            content()
                .frame(maxWidth: .infinity, minHeight: 70)
                .background(background)
                .clipShape(RoundedRectangle(cornerRadius: 16))
                .overlay(RoundedRectangle(cornerRadius: 16)
                    .stroke(border ?? .clear, lineWidth: 1.5))
                .shadow(color: .black.opacity(0.08), radius: 2, y: 1)
        }
        .buttonStyle(PressScaleStyle())
    }
}

private struct PressScaleStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.94 : 1)
            .animation(.easeOut(duration: 0.12), value: configuration.isPressed)
    }
}
