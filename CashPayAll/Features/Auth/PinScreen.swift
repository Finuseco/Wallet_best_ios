import SwiftUI

/// Port de PinScreen.kt
struct PinScreen: View {
    @ObservedObject var viewModel: AuthViewModel
    private var uiState: AuthUiState { viewModel.uiState }

    private var initials: String {
        let source = (uiState.installedUserProfile?.fullName ?? uiState.rawPhone).trimmingCharacters(in: .whitespaces)
        let letters = source.split(separator: " ").compactMap { $0.first.map(String.init) }.prefix(2).joined().uppercased()
        return letters.isEmpty ? "CP" : letters
    }

    private var displayName: String {
        if let n = uiState.installedUserProfile?.fullName { return n }
        return uiState.rawPhone.trimmingCharacters(in: .whitespaces).isEmpty ? "Mon Compte" : uiState.rawPhone
    }

    var body: some View {
        ZStack {
            AuthBackground()
            ScrollView(showsIndicators: false) {
                VStack(spacing: 0) {
                    Spacer().frame(height: 24)
                    Image(bundle: "cashpay_logo_white").resizable().scaledToFit().frame(height: 50)
                    Spacer().frame(height: 20)

                    VStack(spacing: 0) {
                        avatar
                        Spacer().frame(height: 10)
                        HStack(spacing: 6) {
                            Text(displayName).font(.mulish(20, .bold)).foregroundColor(Toofan.mainDark)
                            Image(bundle: "badge_verified").resizable().scaledToFit().frame(width: 18, height: 18)
                        }
                        Text("Entrez votre code PIN CashPay").font(.mulish(14)).foregroundColor(Toofan.bodyText)
                            .padding(.top, 2).padding(.bottom, 18)

                        PinDots(pinLength: uiState.pinCode.count, maxDigits: 4, isError: uiState.errorMessage != nil)

                        if uiState.isPinLoading {
                            HStack(spacing: 8) {
                                ProgressView().scaleEffect(0.8).tint(Toofan.green)
                                Text("Vérification du code PIN...").font(.mulish(13)).foregroundColor(Toofan.green)
                            }.padding(.top, 14)
                        }

                        if let err = uiState.errorMessage {
                            AuthErrorBanner(message: err).padding(.top, 12)
                        }

                        Spacer().frame(height: 18)
                        CustomKeypad(
                            onDigit: { if !uiState.isPinLoading { viewModel.onPinDigitEntered($0) } },
                            onBackspace: { if !uiState.isPinLoading { viewModel.onPinBackspace() } },
                            onBiometric: { biometricTapped() })

                        Spacer().frame(height: 12)
                        Button { viewModel.openForgotPin() } label: {
                            Text("Code PIN oublié ?").font(.mulish(13, .bold)).foregroundColor(Toofan.green)
                                .frame(maxWidth: .infinity)
                        }.padding(.vertical, 6)
                        Button { viewModel.logout() } label: {
                            Text("Ce n'est pas votre compte ? Changer de compte").font(.mulish(12))
                                .foregroundColor(Toofan.linkPink).frame(maxWidth: .infinity)
                        }.padding(.vertical, 4)
                        Button { viewModel.navigateBack() } label: {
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
        .sheet(isPresented: Binding(get: { uiState.isForgotPinOpen }, set: { if !$0 { viewModel.closeForgotPin() } })) {
            ForgotPinDialog(viewModel: viewModel)
        }
    }

    private var avatar: some View {
        Group {
            if let urlString = uiState.installedUserProfile?.profilePhotoUrl,
               !urlString.trimmingCharacters(in: .whitespaces).isEmpty, let url = URL(string: urlString) {
                AsyncImage(url: url) { phase in
                    if let img = phase.image { img.resizable().scaledToFill() } else { initialsView }
                }
            } else {
                initialsView
            }
        }
        .frame(width: 72, height: 72).clipShape(Circle())
        .padding(2).background(Circle().fill(Color.white))
        .overlay(Circle().stroke(Toofan.green, lineWidth: 2))
        .frame(width: 76, height: 76)
    }

    private var initialsView: some View {
        ZStack {
            LinearGradient(colors: [Color(hex: 0x000E38), Color(hex: 0x00E5FF)], startPoint: .topLeading, endPoint: .bottomTrailing)
            Text(initials).font(.mulish(24, .bold)).foregroundColor(.white)
        }
    }

    /// Android affiche seulement un message ; sur iOS, si un appareil biométrique est enregistré,
    /// on déverrouille réellement avec Face ID / Touch ID (API /auth/biometric).
    private func biometricTapped() {
        guard BiometricAuthService.shared.isRegistered else { viewModel.onBiometricClicked(); return }
        Task {
            do {
                try await BiometricAuthService.shared.authenticate()
                viewModel.onBiometricAuthenticated()
            } catch {
                viewModel.uiState.errorMessage = error.localizedDescription
            }
        }
    }
}
