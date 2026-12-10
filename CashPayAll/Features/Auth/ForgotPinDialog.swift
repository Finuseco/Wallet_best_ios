import SwiftUI

/// Port de ForgotPinDialog.kt (AlertDialog Compose -> feuille modale SwiftUI)
struct ForgotPinDialog: View {
    @ObservedObject var viewModel: AuthViewModel
    private var s: AuthUiState { viewModel.uiState }

    private let orange = Color(hex: 0xFF5B37)

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 10) {
                Image(systemName: "lock.rotation").foregroundColor(orange).font(.system(size: 18))
                    .frame(width: 36, height: 36).background(Circle().fill(orange.opacity(0.12)))
                Text("Réinitialiser le PIN").font(.mulish(18, .bold)).foregroundColor(Toofan.mainDark)
                Spacer()
            }

            HStack {
                ForEach(Array(["1. Canal", "2. OTP", "3. PIN"].enumerated()), id: \.offset) { index, label in
                    let active = s.forgotPinStep == index + 1
                    let completed = s.forgotPinStep > index + 1
                    Text(label).font(.mulish(10, .bold))
                        .foregroundColor(active ? .white : (completed ? Toofan.green : Color(hex: 0x64748B)))
                        .padding(.horizontal, 8).padding(.vertical, 4)
                        .background(Capsule().fill(active ? Toofan.green
                                    : (completed ? Toofan.green.opacity(0.2) : Color(hex: 0xF1F5F9))))
                        .overlay(Capsule().stroke((active || completed) ? Toofan.green : Color(hex: 0xE2E8F0), lineWidth: 1))
                    if index < 2 { Spacer() }
                }
            }

            Divider().background(Color.gray.opacity(0.3))

            if let err = s.forgotPinError {
                HStack(spacing: 8) {
                    Image(systemName: "exclamationmark.circle.fill").foregroundColor(Toofan.error).font(.system(size: 16))
                    Text(err).font(.mulish(12)).foregroundColor(Toofan.error)
                    Spacer(minLength: 0)
                }
                .padding(10)
                .background(RoundedRectangle(cornerRadius: 10).fill(Color(hex: 0xFFECEF)))
                .overlay(RoundedRectangle(cornerRadius: 10).stroke(Toofan.error.opacity(0.3), lineWidth: 1))
            }

            if s.forgotPinSuccess != nil || s.forgotPinStep == 4 {
                successView
            } else {
                switch s.forgotPinStep {
                case 1: stepChannel
                case 2: stepOtp
                case 3: stepReset
                default: EmptyView()
                }
            }

            HStack {
                Spacer()
                Button { viewModel.closeForgotPin() } label: {
                    Text("Fermer").font(.mulish(14)).foregroundColor(Color(hex: 0x64748B))
                }
            }
        }
        .padding(20)
        .background(Toofan.white)
        .presentationDetents([.medium, .large])
    }

    private var successView: some View {
        VStack(spacing: 10) {
            Image(systemName: "checkmark.circle.fill").font(.system(size: 30)).foregroundColor(Toofan.green)
                .frame(width: 54, height: 54).background(Circle().fill(Toofan.green.opacity(0.15)))
            Text("PIN Réinitialisé !").font(.mulish(16, .bold)).foregroundColor(Toofan.mainDark)
            Text(s.forgotPinSuccess ?? "Votre code PIN a été modifié avec succès. Vous pouvez maintenant vous connecter avec votre nouveau PIN.")
                .font(.mulish(12)).foregroundColor(Toofan.bodyText).multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
    }

    private var stepChannel: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Entrez votre numéro CashPay et choisissez le canal de réception de votre code de vérification :")
                .font(.mulish(12)).foregroundColor(Toofan.bodyText)
            ToofanInputField(text: Binding(get: { s.forgotPinPhone }, set: { viewModel.setForgotPinPhone($0) }),
                             placeholder: "+243812345678", keyboard: .phonePad)
            Text("Canal de réception :").font(.mulish(12, .bold)).foregroundColor(Toofan.mainDark)
            HStack(spacing: 8) {
                ForEach([("sms", "💬 SMS"), ("whatsapp", "🟢 WhatsApp")], id: \.0) { key, label in
                    let sel = s.forgotPinChannel == key
                    Button { viewModel.setForgotPinChannel(key) } label: {
                        Text(label).font(.mulish(12, sel ? .bold : .regular))
                            .foregroundColor(sel ? Toofan.green : Toofan.mainDark)
                            .frame(maxWidth: .infinity).padding(.vertical, 10)
                            .background(RoundedRectangle(cornerRadius: 10).fill(sel ? Toofan.green.opacity(0.12) : Color(hex: 0xF8FAFC)))
                            .overlay(RoundedRectangle(cornerRadius: 10).stroke(sel ? Toofan.green : Color(hex: 0xE2E8F0), lineWidth: 1))
                    }
                }
            }
            ToofanButton(title: "Recevoir le code OTP",
                         enabled: s.forgotPinPhone.trimmingCharacters(in: .whitespaces).count >= 8,
                         isLoading: s.isForgotPinLoading) { viewModel.submitForgotPinRequest() }
                .padding(.top, 6)
        }
    }

    private var stepOtp: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Saisissez le code de vérification à 6 chiffres envoyé sur votre \(s.forgotPinChannel) :")
                .font(.mulish(12)).foregroundColor(Toofan.bodyText)
            ToofanInputField(text: Binding(get: { s.forgotPinOtp }, set: { viewModel.setForgotPinOtp($0) }),
                             placeholder: "482731", keyboard: .numberPad)
            ToofanButton(title: "Vérifier le code OTP", enabled: s.forgotPinOtp.count == 6,
                         isLoading: s.isForgotPinLoading) { viewModel.submitForgotPinVerify() }
                .padding(.top, 6)
        }
    }

    private var stepReset: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Définissez votre nouveau code PIN à 4 chiffres :").font(.mulish(12)).foregroundColor(Toofan.bodyText)
            pinField("Nouveau PIN (4 chiffres)", Binding(get: { s.forgotPinNewPin }, set: { if $0.count <= 4 { viewModel.setForgotPinNewPin($0) } }))
            pinField("Confirmer le nouveau PIN", Binding(get: { s.forgotPinConfirmPin }, set: { if $0.count <= 4 { viewModel.setForgotPinConfirmPin($0) } }))
            ToofanButton(title: "Réinitialiser le PIN",
                         enabled: s.forgotPinNewPin.count == 4 && s.forgotPinConfirmPin.count == 4 && s.forgotPinNewPin == s.forgotPinConfirmPin,
                         isLoading: s.isForgotPinLoading) { viewModel.submitForgotPinReset() }
                .padding(.top, 6)
        }
    }

    private func pinField(_ placeholder: String, _ binding: Binding<String>) -> some View {
        SecureField(placeholder, text: binding).keyboardType(.numberPad)
            .padding(.horizontal, 14).frame(height: 56)
            .overlay(RoundedRectangle(cornerRadius: 10).stroke(Color.gray.opacity(0.5), lineWidth: 1))
    }
}
