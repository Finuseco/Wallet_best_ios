import SwiftUI

/// Port de OtpScreen.kt (choix du canal + vérification du code à 6 chiffres)
struct OtpScreen: View {
    @ObservedObject var viewModel: AuthViewModel
    private var uiState: AuthUiState { viewModel.uiState }

    var body: some View {
        ZStack {
            AuthBackground()
            ScrollView(showsIndicators: false) {
                VStack(spacing: 0) {
                    Spacer().frame(height: 28)
                    Image(bundle: "cashpay_logo_white").resizable().scaledToFit().frame(height: 50)
                    Spacer().frame(height: 20)

                    VStack(spacing: 0) {
                        if uiState.authStep == .otpChannelSelect { channelSelect } else { verification }

                        Spacer().frame(height: 16)
                        Button { viewModel.navigateBack() } label: {
                            Text("Ce n'est pas votre numéro ? Changer").font(.mulish(13, .bold))
                                .foregroundColor(Toofan.linkPink).frame(maxWidth: .infinity)
                        }.padding(.vertical, 4)
                        Button { viewModel.resetToLogin() } label: {
                            Text("Abandonner et retour").font(.mulish(12)).foregroundColor(Toofan.bodyText)
                                .frame(maxWidth: .infinity)
                        }.padding(.vertical, 4)
                    }
                    .padding(22)
                    .background(Toofan.white)
                    .clipShape(RoundedRectangle(cornerRadius: 22))
                    .shadow(color: .black.opacity(0.12), radius: 6, y: 3)
                }
                .padding(.horizontal, 20).padding(.vertical, 24)
            }
        }
    }

    // MARK: - Canal

    private struct Channel { let id: String; let title: String; let recipient: String }

    private var channels: [Channel] {
        uiState.channels.map { id in
            switch id.lowercased() {
            case "sms": return Channel(id: "sms", title: "SMS sécurisé", recipient: uiState.maskedPhone)
            case "whatsapp": return Channel(id: "whatsapp", title: "WhatsApp Direct", recipient: uiState.maskedPhone)
            case "email": return Channel(id: "email", title: "Courrier électronique", recipient: uiState.maskedEmail)
            default:
                return Channel(id: id, title: id.prefix(1).uppercased() + id.dropFirst(), recipient: uiState.maskedPhone)
            }
        }
    }

    private func icon(for id: String) -> String {
        switch id { case "sms": return "message.fill"; case "whatsapp": return "bubble.left.and.bubble.right.fill"
        default: return "envelope.fill" }
    }

    private var channelSelect: some View {
        VStack(spacing: 0) {
            Text("Choisissez le canal de réception").font(.mulish(20, .bold)).foregroundColor(Toofan.mainDark)
                .multilineTextAlignment(.center)
            Text("Sélectionnez où vous souhaitez recevoir le code de sécurité pour autoriser l'installation.")
                .font(.mulish(13)).foregroundColor(Toofan.bodyText).multilineTextAlignment(.center)
                .padding(.top, 6).padding(.bottom, 18)

            ForEach(channels, id: \.id) { ch in
                let selected = uiState.selectedChannel == ch.id
                Button { viewModel.selectOtpChannel(ch.id) } label: {
                    HStack(spacing: 12) {
                        Image(systemName: icon(for: ch.id)).font(.system(size: 16))
                            .foregroundColor(selected ? Toofan.green : Toofan.bodyText)
                            .frame(width: 38, height: 38)
                            .background(Circle().fill(selected ? Toofan.green.opacity(0.15) : Toofan.bg))
                        VStack(alignment: .leading, spacing: 2) {
                            Text(ch.title).font(.mulish(14, .bold)).foregroundColor(Toofan.mainDark)
                            Text(ch.recipient).font(.mulish(12, .medium)).foregroundColor(Toofan.green)
                        }
                        Spacer()
                        if selected {
                            Image(systemName: "checkmark").foregroundColor(Toofan.green).font(.system(size: 16, weight: .bold))
                        }
                    }
                    .padding(.horizontal, 14).padding(.vertical, 12)
                    .background(Toofan.white)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                    .overlay(RoundedRectangle(cornerRadius: 12)
                        .stroke(selected ? Toofan.green : Toofan.grey1.opacity(0.6), lineWidth: selected ? 1.8 : 1))
                    .shadow(color: .black.opacity(0.05), radius: 1, y: 1)
                }
                .padding(.vertical, 5)
            }

            Spacer().frame(height: 20)
            ToofanButton(title: "Envoyer le code OTP", isLoading: uiState.isOtpLoading) { viewModel.requestOtpSend() }
        }
    }

    // MARK: - Vérification

    private var verification: some View {
        VStack(spacing: 0) {
            Text("Vérification du code de sécurité").font(.mulish(20, .bold)).foregroundColor(Toofan.mainDark)
                .multilineTextAlignment(.center)
            Text("Code envoyé à \(uiState.selectedChannel == "email" ? uiState.maskedEmail : uiState.maskedPhone)")
                .font(.mulish(13, .bold)).foregroundColor(Toofan.green).multilineTextAlignment(.center)
                .padding(.top, 4).padding(.bottom, 20)

            OtpInputField(otp: Binding(get: { uiState.otpCode }, set: { viewModel.onOtpChanged($0) }),
                          isError: uiState.errorMessage != nil)

            Spacer().frame(height: 20)
            ToofanButton(title: "Confirmer le code OTP",
                         enabled: uiState.otpCode.count == 6 && !uiState.isOtpLoading,
                         isLoading: uiState.isOtpLoading) { viewModel.submitOtpVerification() }

            if let err = uiState.errorMessage {
                AuthErrorBanner(message: err).padding(.top, 12)
            }

            if uiState.isOtpLoading {
                HStack(spacing: 8) {
                    ProgressView().scaleEffect(0.8).tint(Toofan.green)
                    Text("Validation en cours...").font(.mulish(12)).foregroundColor(Toofan.green)
                }.padding(.top, 14)
            }

            Spacer().frame(height: 18)
            HStack(spacing: 0) {
                Text("Pas reçu le code ? ").font(.mulish(13)).foregroundColor(Toofan.bodyText)
                Button { viewModel.requestOtpSend() } label: {
                    Text("Renvoyer").font(.mulish(13, .bold)).foregroundColor(Toofan.linkPink)
                }
            }
        }
    }
}
