import SwiftUI

/// Port de LoginScreen.kt
struct LoginScreen: View {
    @ObservedObject var viewModel: AuthViewModel
    @State private var rememberMe = true
    @State private var showGoogleToast = false

    private var uiState: AuthUiState { viewModel.uiState }

    var body: some View {
        ZStack {
            Toofan.bg.ignoresSafeArea()
            Color.clear.overlay(Image(bundle: "fintech_bg_person_1790609860029").resizable().scaledToFill()).clipped().ignoresSafeArea()
            LinearGradient(colors: [Color(hex: 0x190A28, alpha: 0.45), Color(hex: 0x190A28, alpha: 0.55),
                                    Color(hex: 0x190A28, alpha: 0.72)], startPoint: .top, endPoint: .bottom)
                .ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 0) {
                    Spacer().frame(height: 12)
                    Image(bundle: "cashpay_logo_white").resizable().scaledToFit().frame(height: 52)
                    Spacer().frame(height: 20)

                    authMethodTabs
                    Spacer().frame(height: 18)

                    if uiState.authMethod == .phone { phoneFields } else { walletFields }

                    Spacer().frame(height: 18)
                    rememberRow

                    if let err = uiState.errorMessage {
                        HStack(spacing: 8) {
                            Image(systemName: "exclamationmark.triangle.fill").foregroundColor(Toofan.error)
                                .font(.system(size: 16))
                            Text(err).font(.mulish(13)).foregroundColor(Toofan.error)
                            Spacer(minLength: 0)
                        }
                        .padding(12)
                        .background(RoundedRectangle(cornerRadius: 10).fill(Color(hex: 0xFFECEF)))
                        .padding(.top, 14)
                        .transition(.opacity)
                    }

                    Spacer().frame(height: 24)
                    ToofanButton(title: "Sign in / Continuer",
                                 enabled: uiState.isIdentificationReady && !uiState.isOtpLoading,
                                 isLoading: uiState.isOtpLoading) { viewModel.submitIdentification() }

                    Spacer().frame(height: 24)
                    Button { viewModel.goToRegister() } label: {
                        HStack(spacing: 0) {
                            Text("No account? ").font(.mulish(14)).foregroundColor(.white.opacity(0.9))
                            Text("Register now").font(.mulish(14, .bold)).foregroundColor(Color(hex: 0xD6B3FF))
                        }
                    }

                    Spacer().frame(height: 24)
                    Button { startGoogleSignIn() } label: {
                        HStack(spacing: 10) {
                            Text("G").font(.system(size: 20, weight: .bold)).foregroundColor(Color(hex: 0xEA4335))
                            Text("Continuer avec Google").font(.mulish(14, .bold)).foregroundColor(Toofan.mainDark)
                        }
                        .frame(maxWidth: .infinity).frame(height: 48)
                        .background(Toofan.white).clipShape(RoundedRectangle(cornerRadius: 12))
                        .shadow(color: .black.opacity(0.1), radius: 2, y: 1)
                    }

                    Spacer().frame(height: 24)
                    Text("CashPay • Powered by FINUSECO SA").font(.mulish(12)).foregroundColor(.gray)
                        .multilineTextAlignment(.center)
                    Spacer().frame(height: 20)
                }
                .padding(.horizontal, 20).padding(.vertical, 20)
                .frame(maxWidth: .infinity)
                .animation(.easeInOut(duration: 0.2), value: uiState.errorMessage)
            }
        }
        .sheet(isPresented: Binding(get: { uiState.isCountryPickerOpen },
                                    set: { viewModel.setCountryPickerOpen($0) })) {
            CountryPickerBottomSheet(
                countries: uiState.countries, selectedCountry: uiState.selectedCountry,
                searchQuery: uiState.countrySearchQuery,
                onSearchQueryChange: { viewModel.setCountrySearchQuery($0) },
                onCountrySelected: { viewModel.selectCountry($0) },
                onDismissRequest: { viewModel.setCountryPickerOpen(false) })
            .presentationDetents([.large])
        }
        .alert("Connexion Google non disponible pour le moment", isPresented: $showGoogleToast) {
            Button("OK", role: .cancel) {}
        }
    }

    private func startGoogleSignIn() {
        guard GoogleAuth.isConfigured else { showGoogleToast = true; return }
        Task {
            do { viewModel.loginWithGoogle(idToken: try await GoogleAuth.idToken()) }
            catch { viewModel.setError(error.localizedDescription) }
        }
    }

    // MARK: - Onglets Téléphone / Wallet ID

    private var authMethodTabs: some View {
        HStack(spacing: 0) {
            tab(title: "Téléphone", icon: "phone.fill", selected: uiState.authMethod == .phone) {
                viewModel.setAuthMethod(.phone)
            }
            tab(title: "Wallet ID", icon: "creditcard.fill", selected: uiState.authMethod == .walletId) {
                viewModel.setAuthMethod(.walletId)
            }
        }
        .background(Toofan.white)
        .clipShape(RoundedRectangle(cornerRadius: 10))
        .overlay(RoundedRectangle(cornerRadius: 10).stroke(Toofan.grey1.opacity(0.6), lineWidth: 1))
    }

    private func tab(title: String, icon: String, selected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(spacing: 0) {
                HStack(spacing: 6) {
                    Image(systemName: icon).font(.system(size: 14))
                    Text(title).font(.mulish(14, .bold))
                }
                .foregroundColor(selected ? Toofan.green : Toofan.bodyText)
                .frame(maxWidth: .infinity).frame(height: 46)
                Rectangle().fill(selected ? Toofan.green : Color.clear).frame(height: 3)
            }
        }
    }

    // MARK: - Champs téléphone

    private var phoneFields: some View {
        VStack(spacing: 0) {
            Button { viewModel.setCountryPickerOpen(true) } label: {
                HStack {
                    HStack(spacing: 10) {
                        Text(uiState.selectedCountry.flagEmoji).font(.system(size: 22))
                        Text(uiState.selectedCountry.name).font(.mulish(14, .semibold))
                            .foregroundColor(Toofan.mainDark).lineLimit(1)
                    }
                    Spacer()
                    HStack(spacing: 4) {
                        Text(uiState.selectedCountry.dialCode).font(.mulish(16, .bold)).foregroundColor(Toofan.green)
                        Image(systemName: "arrowtriangle.down.fill").font(.system(size: 9)).foregroundColor(Toofan.bodyText)
                    }
                }
                .padding(.horizontal, 14).frame(height: 52).background(Toofan.white)
                .clipShape(RoundedRectangle(cornerRadius: 10))
                .overlay(RoundedRectangle(cornerRadius: 10).stroke(Toofan.grey1.opacity(0.8), lineWidth: 1))
            }

            Spacer().frame(height: 12)
            ToofanInputField(
                text: Binding(get: { uiState.localPhone }, set: { viewModel.onLocalPhoneChanged($0) }),
                placeholder: "812345678", keyboard: .numberPad,
                onSubmit: { if uiState.isPhoneValid { viewModel.submitIdentification() } },
                leading: {
                    Text(uiState.selectedCountry.dialCode).font(.mulish(15, .bold)).foregroundColor(Toofan.green)
                },
                trailing: {
                    Text("\(uiState.localPhone.count)/9").font(.mulish(12, .bold))
                        .foregroundColor(uiState.localPhone.count == 9 ? Toofan.green : Toofan.bodyText.opacity(0.5))
                })

            Spacer().frame(height: 6)
            HStack {
                Text("Numéro complet : \(uiState.fullPhone)").font(.mulish(12)).foregroundColor(.white.opacity(0.85))
                Spacer()
            }
        }
    }

    private var walletFields: some View {
        ToofanInputField(
            text: Binding(get: { uiState.walletId }, set: { viewModel.onWalletIdChanged($0) }),
            placeholder: "CD0100000001", keyboard: .asciiCapable,
            onSubmit: { if uiState.isWalletIdValid { viewModel.submitIdentification() } },
            leading: {
                Image(systemName: "creditcard.fill").foregroundColor(Toofan.green).font(.system(size: 18))
            },
            trailing: { EmptyView() })
    }

    private var rememberRow: some View {
        HStack {
            Button { rememberMe.toggle() } label: {
                HStack(spacing: 8) {
                    RoundedRectangle(cornerRadius: 4).fill(Toofan.white).frame(width: 18, height: 18)
                        .overlay(RoundedRectangle(cornerRadius: 4).stroke(Color(hex: 0x868698), lineWidth: 1))
                        .overlay {
                            if rememberMe {
                                RoundedRectangle(cornerRadius: 2).fill(Color(hex: 0x868698)).frame(width: 10, height: 10)
                            }
                        }
                    Text("Remember me").font(.mulish(14, .medium)).foregroundColor(.white.opacity(0.9))
                }
            }
            Spacer()
            Text("Aide connexion ?").font(.mulish(14, .medium)).foregroundColor(Color(hex: 0xD6B3FF))
        }
    }
}
