import SwiftUI

/// Port de ToofanComponents.kt : ToofanButton
struct ToofanButton: View {
    let title: String
    var enabled: Bool = true
    var isLoading: Bool = false
    var containerColor: Color? = nil
    var contentColor: Color = Toofan.white
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            ZStack {
                if isLoading {
                    ProgressView().progressViewStyle(.circular).tint(contentColor)
                } else {
                    Text(title)
                        .font(.mulish(16, .bold))
                        .foregroundColor(contentColor)
                }
            }
            .frame(maxWidth: .infinity)
            .frame(height: 56)
            .background(
                Group {
                    if let c = containerColor {
                        LinearGradient(colors: [c, c], startPoint: .leading, endPoint: .trailing)
                    } else {
                        LinearGradient(colors: [Toofan.brandViolet, Toofan.brandIndigo, Toofan.brandSky],
                                       startPoint: .leading, endPoint: .trailing)
                    }
                }
                .opacity(enabled ? 1 : 0.5)
            )
            .clipShape(RoundedRectangle(cornerRadius: 14))
            .shadow(color: .black.opacity(enabled ? 0.12 : 0), radius: 2, y: 1)
        }
        .disabled(!enabled || isLoading)
    }
}

/// Port de ToofanInputField (champ de saisie 56 pt, coins 14, bordure grise).
struct ToofanInputField<Leading: View, Trailing: View>: View {
    @Binding var text: String
    var placeholder: String = ""
    var keyboard: UIKeyboardType = .default
    var isSecure: Bool = false
    var submitLabel: SubmitLabel = .done
    var onSubmit: () -> Void = {}
    @ViewBuilder var leading: () -> Leading
    @ViewBuilder var trailing: () -> Trailing

    var body: some View {
        HStack(spacing: 8) {
            leading()
            ZStack(alignment: .leading) {
                if text.isEmpty {
                    Text(placeholder).font(.mulish(15)).foregroundColor(Toofan.bodyText.opacity(0.5))
                }
                Group {
                    if isSecure { SecureField("", text: $text) } else { TextField("", text: $text) }
                }
                .font(.mulish(15, .medium))
                .foregroundColor(Toofan.mainDark)
                .keyboardType(keyboard)
                .submitLabel(submitLabel)
                .onSubmit(onSubmit)
                .autocorrectionDisabled(true)
                .textInputAutocapitalization(.never)
            }
            trailing()
        }
        .padding(.horizontal, 14)
        .frame(height: 56)
        .background(Toofan.white)
        .clipShape(RoundedRectangle(cornerRadius: 14))
        .overlay(RoundedRectangle(cornerRadius: 14).stroke(Toofan.grey1.opacity(0.8), lineWidth: 1))
    }
}

extension ToofanInputField where Leading == EmptyView, Trailing == EmptyView {
    init(text: Binding<String>, placeholder: String = "", keyboard: UIKeyboardType = .default,
         isSecure: Bool = false, submitLabel: SubmitLabel = .done, onSubmit: @escaping () -> Void = {}) {
        self.init(text: text, placeholder: placeholder, keyboard: keyboard, isSecure: isSecure,
                  submitLabel: submitLabel, onSubmit: onSubmit, leading: { EmptyView() }, trailing: { EmptyView() })
    }
}
