import SwiftUI

/// Port de OtpInputField.kt : champ de saisie invisible + cases stylées
/// (hauteur 52, arrondi 10, espacement 6, bordure 1 / 1.8 si actif).
/// Comme sur Android, le clavier n'apparaît qu'au toucher des cases.
struct OtpInputField: View {
    @Binding var otp: String
    var otpLength: Int = 6
    var isError: Bool = false
    @FocusState private var focused: Bool

    var body: some View {
        ZStack {
            TextField("", text: $otp)
                .keyboardType(.numberPad)
                .textContentType(.oneTimeCode)
                .focused($focused)
                .opacity(0.01)
                .frame(width: 1, height: 1)
                .onChange(of: otp) { newValue in
                    let digits = String(newValue.filter(\.isNumber).prefix(otpLength))
                    if digits != newValue { otp = digits }
                }

            HStack(spacing: 6) {
                ForEach(0..<otpLength, id: \.self) { i in
                    let chars = Array(otp)
                    let char = i < chars.count ? String(chars[i]) : ""
                    let isFocused = otp.count == i
                    let active = isFocused || !char.isEmpty

                    Text(char)
                        .font(.mulish(22, .bold))
                        .foregroundColor(Toofan.mainDark)
                        .frame(maxWidth: .infinity)
                        .frame(height: 52)
                        .background(Toofan.white)
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                        .overlay(
                            RoundedRectangle(cornerRadius: 10)
                                .strokeBorder(borderColor(isFocused: isFocused, hasChar: !char.isEmpty),
                                              lineWidth: active ? 1.8 : 1)
                        )
                        .animation(.easeInOut(duration: 0.3), value: otp)
                        .animation(.easeInOut(duration: 0.3), value: isError)
                }
            }
            .contentShape(Rectangle())
            .onTapGesture { focused = true }
        }
    }

    private func borderColor(isFocused: Bool, hasChar: Bool) -> Color {
        if isError { return Color(hex: 0xFF4868) }
        if isFocused { return Toofan.green }
        if hasChar { return Toofan.green }
        return Toofan.grey1
    }
}
