import Foundation
import Combine

// Port de ui/viewmodel/AuthViewModel.kt (connexion, OTP, installation du profil, PIN, PIN oublié).
// Les parties inscription (registerSend…/submitRegistration) sont portées avec RegisterAccountScreen.

enum AuthMethod { case phone, walletId }

enum AuthStep {
    case identification, registerForm, registerSuccess, otpChannelSelect,
         otpVerification, profileInstallation, pinEntry, completed
}

struct AuthUiState {
    var authMethod: AuthMethod = .phone
    var selectedCountry = CountryDto(code: "CD", name: "République démocratique du Congo", dialCode: "+243")
    var localPhone = "000000000"
    var walletId = ""
    var countries: [CountryDto] = []
    var isCountryPickerOpen = false
    var countrySearchQuery = ""
    var authStep: AuthStep = .identification
    var userId: Int64 = 1
    var channels: [String] = ["sms", "whatsapp", "email"]
    var selectedChannel = "sms"
    var rawPhone = ""
    var rawEmail = ""
    var serverMaskedPhone: String?
    var serverMaskedEmail: String?
    var otpCode = ""
    var pinCode = ""
    var isOtpLoading = false
    var isPinLoading = false
    var isRegisterLoading = false
    var isInstallingProfile = false

    // Infos de succès d'inscription
    var registrationSuccessWalletId: String?
    var registrationSuccessFullName: String?
    var registrationSuccessPhone: String?
    var registrationSuccessToken: String?

    // OTP téléphone (inscription)
    var isPhoneOtpSending = false
    var isPhoneOtpVerifying = false
    var isPhoneVerified = false
    var phoneOtpError: String?
    var phoneOtpSuccess: String?

    // OTP email
    var isEmailOtpSending = false
    var isEmailOtpVerifying = false
    var isEmailVerified = false
    var emailOtpError: String?
    var emailOtpSuccess: String?

    var installProgressPercent = 0
    var installStageText = "Initialisation du système..."
    var profileInstallation: ProfileInstallationDto?
    var installedUserProfile: UserProfileDto?
    var errorMessage: String?
    var successMessage: String?

    var existingAccountErrorModalMessage: String?

    // PIN oublié
    var isForgotPinOpen = false
    var forgotPinStep = 1
    var forgotPinPhone = ""
    var forgotPinChannel = "sms"
    var forgotPinUserId: Int64?
    var forgotPinOtp = ""
    var forgotPinNewPin = ""
    var forgotPinConfirmPin = ""
    var isForgotPinLoading = false
    var forgotPinError: String?
    var forgotPinSuccess: String?

    var fullPhone: String { "\(selectedCountry.dialCode)\(localPhone)" }
    var isPhoneValid: Bool { localPhone.count == 9 }
    var isWalletIdValid: Bool { !walletId.trimmingCharacters(in: .whitespaces).isEmpty && walletId.count >= 6 }
    var isIdentificationReady: Bool { authMethod == .phone ? isPhoneValid : isWalletIdValid }

    var maskedPhone: String {
        if let s = serverMaskedPhone, !s.trimmingCharacters(in: .whitespaces).isEmpty {
            return "\(selectedCountry.dialCode) \(s)"
        }
        let phoneToMask = rawPhone.trimmingCharacters(in: .whitespaces).isEmpty ? fullPhone : rawPhone
        let digits = phoneToMask.filter { $0.isNumber }
        if digits.count >= 9 {
            let dial = phoneToMask.hasPrefix("+") ? String(phoneToMask.prefix(4)) : "+243"
            let first2 = String(digits.dropFirst(3).prefix(2))
            let last2 = String(digits.suffix(2))
            return "\(dial) \(first2) ••• ••\(last2)"
        }
        return phoneToMask
    }

    var maskedEmail: String {
        if let s = serverMaskedEmail, !s.trimmingCharacters(in: .whitespaces).isEmpty { return s }
        let parts = rawEmail.split(separator: "@", omittingEmptySubsequences: false)
        if parts.count == 2 {
            return "\(parts[0].prefix(2))••••••@\(parts[1])"
        }
        return rawEmail
    }
}

@MainActor
final class AuthViewModel: ObservableObject {
    @Published var uiState = AuthUiState()
    @Published var currentSession: SessionEntity?
    @Published var currentUserProfile: UserProfileEntity?

    private let repository: CashPayRepository
    private var cancellables = Set<AnyCancellable>()

    init(repository: CashPayRepository = .shared) {
        self.repository = repository
        loadCountries()

        repository.countries.receive(on: DispatchQueue.main).sink { [weak self] list in
            guard let self, !list.isEmpty else { return }
            self.uiState.countries = list
        }.store(in: &cancellables)

        repository.userProfile.receive(on: DispatchQueue.main).sink { [weak self] profile in
            guard let self else { return }
            self.currentUserProfile = profile
            if let profile {
                self.uiState.installedUserProfile = Self.mapEntityToDto(profile)
                self.uiState.rawPhone = profile.phone ?? self.uiState.rawPhone
                self.uiState.walletId = profile.walletId ?? self.uiState.walletId
            }
        }.store(in: &cancellables)

        repository.session.receive(on: DispatchQueue.main).sink { [weak self] session in
            guard let self else { return }
            self.currentSession = session
            Task { await self.onSessionChanged(session) }
        }.store(in: &cancellables)
    }

    nonisolated static func mapEntityToDto(_ e: UserProfileEntity) -> UserProfileDto {
        UserProfileDto(id: e.id, role: e.role, status: e.status, accountType: e.accountType,
                       walletId: e.walletId, language: e.language, fullName: e.fullName,
                       firstName: e.firstName, lastName: e.lastName, email: e.email,
                       phone: e.phone, profilePhotoUrl: e.profilePhotoUrl)
    }

    private func onSessionChanged(_ session: SessionEntity?) async {
        if let session {
            if let t = session.sessionToken, !t.isEmpty { ApiClient.shared.sessionToken = t }
            let currentProfile = await repository.getUserProfileOnce()
            let dto = currentProfile.map { Self.mapEntityToDto($0) }
            uiState.userId = session.userId
            uiState.walletId = session.walletId ?? currentProfile?.walletId ?? uiState.walletId
            uiState.rawPhone = session.phone ?? currentProfile?.phone ?? uiState.rawPhone
            uiState.installedUserProfile = dto ?? uiState.installedUserProfile
            // Compte établi : toujours PIN / biométrie, jamais d'OTP.
            uiState.authStep = session.isAuthenticated ? .completed : .pinEntry
        } else if let profile = await repository.getUserProfileOnce() {
            uiState.userId = profile.id
            uiState.walletId = profile.walletId ?? uiState.walletId
            uiState.rawPhone = profile.phone ?? uiState.rawPhone
            uiState.installedUserProfile = Self.mapEntityToDto(profile)
            uiState.authStep = .pinEntry
        } else {
            ApiClient.shared.sessionToken = nil
            uiState = AuthUiState(selectedCountry: uiState.selectedCountry, countries: uiState.countries)
        }
    }

    private func loadCountries() {
        Task { await repository.loadCountries() }
    }

    // MARK: - Identification

    func setAuthMethod(_ method: AuthMethod) { uiState.authMethod = method; uiState.errorMessage = nil }
    func setCountryPickerOpen(_ open: Bool) { uiState.isCountryPickerOpen = open; uiState.countrySearchQuery = "" }
    func setCountrySearchQuery(_ q: String) { uiState.countrySearchQuery = q }

    func selectCountry(_ country: CountryDto) {
        uiState.selectedCountry = country
        uiState.isCountryPickerOpen = false
        uiState.countrySearchQuery = ""
        uiState.errorMessage = nil
    }

    func onLocalPhoneChanged(_ input: String) {
        uiState.localPhone = String(input.filter { $0.isNumber }.prefix(9))
        uiState.errorMessage = nil
    }

    func onWalletIdChanged(_ input: String) {
        uiState.walletId = String(input.uppercased().filter { $0.isLetter || $0.isNumber }.prefix(16))
        uiState.errorMessage = nil
    }

    func submitIdentification() {
        let state = uiState
        uiState.isOtpLoading = true
        uiState.errorMessage = nil
        Task {
            let phone = state.authMethod == .phone ? state.fullPhone : nil
            let wallet = state.authMethod == .walletId ? state.walletId : nil
            switch await repository.login(walletId: wallet, phone: phone) {
            case .success(let response):
                let channels = response.effectiveChannels
                uiState.isOtpLoading = false
                uiState.userId = response.userId ?? 1
                uiState.rawPhone = response.phone ?? state.fullPhone
                uiState.serverMaskedPhone = response.maskedPhone
                uiState.serverMaskedEmail = response.maskedEmail
                uiState.rawEmail = response.email ?? (response.maskedEmail ?? uiState.rawEmail)
                uiState.walletId = response.walletId ?? uiState.walletId
                uiState.channels = channels
                uiState.selectedChannel = channels.first ?? "sms"
                uiState.authStep = .otpChannelSelect
                uiState.successMessage = response.message
            case .failure(let err):
                uiState.isOtpLoading = false
                uiState.errorMessage = err.localizedDescription.isEmpty ? "Erreur d'identification" : err.localizedDescription
            }
        }
    }

    /// Connexion avec un compte Google déjà lié : identifie le compte, puis demande le PIN (pas d'OTP).
    func loginWithGoogle(idToken: String) {
        uiState.isOtpLoading = true
        uiState.errorMessage = nil
        Task {
            switch await repository.googleLogin(idToken: idToken) {
            case .success(let response):
                uiState.isOtpLoading = false
                uiState.userId = response.userId ?? 1
                uiState.rawPhone = response.phone ?? ""
                uiState.serverMaskedPhone = response.maskedPhone
                uiState.serverMaskedEmail = response.maskedEmail
                uiState.rawEmail = response.email ?? uiState.rawEmail
                uiState.walletId = response.walletId ?? uiState.walletId
                uiState.authStep = .profileInstallation
                startSystemProfileInstallation()
            case .failure(let err):
                uiState.isOtpLoading = false
                uiState.errorMessage = err.localizedDescription.isEmpty ? "Connexion Google impossible" : err.localizedDescription
            }
        }
    }

    func setError(_ message: String) { uiState.errorMessage = message }

    // MARK: - OTP

    func selectOtpChannel(_ channel: String) { uiState.selectedChannel = channel; uiState.errorMessage = nil }

    func requestOtpSend() {
        let state = uiState
        uiState.isOtpLoading = true
        uiState.errorMessage = nil
        Task {
            switch await repository.sendOtp(userId: state.userId, channel: state.selectedChannel) {
            case .success(let resp):
                uiState.isOtpLoading = false
                uiState.authStep = .otpVerification
                uiState.otpCode = ""
                uiState.errorMessage = nil
                uiState.successMessage = resp.message
            case .failure(let err):
                uiState.isOtpLoading = false
                uiState.errorMessage = err.localizedDescription.isEmpty ? "Impossible d'envoyer l'OTP" : err.localizedDescription
            }
        }
    }

    func submitOtpVerification() {
        if uiState.otpCode.count == 6 {
            verifyOtpAutomatically(uiState.otpCode)
        } else {
            uiState.errorMessage = "Veuillez saisir le code à 6 chiffres."
        }
    }

    func onOtpChanged(_ newOtp: String) {
        let filtered = String(newOtp.filter { $0.isNumber }.prefix(6))
        uiState.otpCode = filtered
        uiState.errorMessage = nil
        if filtered.count == 6 { verifyOtpAutomatically(filtered) }
    }

    private func verifyOtpAutomatically(_ otp: String) {
        let state = uiState
        uiState.isOtpLoading = true
        uiState.errorMessage = nil
        Task {
            switch await repository.verifyOtp(userId: state.userId, otp: otp) {
            case .success:
                uiState.isOtpLoading = false
                uiState.authStep = .profileInstallation
                uiState.errorMessage = nil
                startSystemProfileInstallation()
            case .failure(let err):
                uiState.isOtpLoading = false
                uiState.otpCode = ""
                uiState.errorMessage = err.localizedDescription.isEmpty ? "Code OTP incorrect." : err.localizedDescription
            }
        }
    }

    // MARK: - Installation du profil

    private func sleep(ms: UInt64) async { try? await Task.sleep(nanoseconds: ms * 1_000_000) }

    private func startSystemProfileInstallation() {
        let state = uiState
        uiState.authStep = .profileInstallation
        uiState.isInstallingProfile = true
        uiState.installProgressPercent = 1
        uiState.installStageText = "Connexion au serveur sécurisé CashPay..."

        Task {
            let phoneToQuery = state.rawPhone.trimmingCharacters(in: .whitespaces).isEmpty ? state.fullPhone : state.rawPhone

            for p in 2...30 {
                await sleep(ms: 30)
                uiState.installProgressPercent = p
                uiState.installStageText = "Noyau CashPay • Résolution du compte \(state.maskedPhone)..."
            }

            let result = await repository.installProfile(phone: phoneToQuery)

            for p in 31...65 {
                await sleep(ms: 25)
                uiState.installProgressPercent = p
                uiState.installStageText = "Chiffrement AES-256 • Synchronisation des certificats de paiement..."
            }

            if case .success(let response) = result {
                uiState.profileInstallation = response.profileInstallation
                uiState.installedUserProfile = response.profile
            }

            for p in 66...99 {
                await sleep(ms: 20)
                uiState.installProgressPercent = p
                uiState.installStageText = "Finalisation de l'environnement • Module USSD & Profil Astrologique..."
            }

            await sleep(ms: 100)
            uiState.installProgressPercent = 100
            uiState.installStageText = "Profil installé • Confirmation par code PIN requise."
            uiState.isInstallingProfile = false

            await sleep(ms: 400)
            uiState.authStep = .pinEntry
        }
    }

    // MARK: - PIN

    func onPinDigitEntered(_ digit: String) {
        let current = uiState.pinCode
        guard current.count < 4 else { return }
        let updated = current + digit
        uiState.pinCode = updated
        uiState.errorMessage = nil
        if updated.count == 4 { verifyPinAutomatically(updated) }
    }

    func onPinBackspace() {
        guard !uiState.pinCode.isEmpty else { return }
        uiState.pinCode.removeLast()
        uiState.errorMessage = nil
    }

    private func verifyPinAutomatically(_ pin: String) {
        let state = uiState
        uiState.isPinLoading = true
        uiState.errorMessage = nil
        Task {
            switch await repository.verifyPin(userId: state.userId, pin: pin) {
            case .success(let resp):
                if resp.authenticated || resp.success {
                    uiState.isPinLoading = false
                    uiState.authStep = .completed
                    uiState.pinCode = ""
                    uiState.errorMessage = nil
                } else {
                    uiState.isPinLoading = false
                    uiState.pinCode = ""
                    uiState.errorMessage = resp.error ?? "Code PIN incorrect."
                }
            case .failure(let err):
                uiState.isPinLoading = false
                uiState.pinCode = ""
                uiState.errorMessage = err.localizedDescription.isEmpty ? "Code PIN incorrect." : err.localizedDescription
            }
        }
    }

    /// Connexion biométrique réussie (Face ID / Touch ID) : la session déjà installée est déverrouillée.
    func onBiometricAuthenticated() {
        Task {
            if let existing = await repository.dao.getSessionOnce() {
                await repository.dao.saveSession(existing.copy { $0.isAuthenticated = true })
            }
            uiState.pinCode = ""
            uiState.errorMessage = nil
            uiState.authStep = .completed
        }
    }

    func onBiometricClicked() {
        uiState.errorMessage = "Veuillez saisir votre code PIN CashPay pour synchroniser la sécurité biométrique."
    }

    // MARK: - Navigation

    func goToRegister() { uiState.authStep = .registerForm; uiState.errorMessage = nil }

    func navigateBack() {
        let previous: AuthStep
        switch uiState.authStep {
        case .identification, .registerForm, .registerSuccess, .otpChannelSelect: previous = .identification
        case .otpVerification: previous = .otpChannelSelect
        case .profileInstallation, .pinEntry: previous = .otpVerification
        case .completed: previous = .completed
        }
        uiState.authStep = previous
        uiState.errorMessage = nil
        uiState.pinCode = ""
        uiState.otpCode = ""
    }

    func clearPhoneOtpError() { uiState.phoneOtpError = nil }
    func clearExistingAccountErrorModal() { uiState.existingAccountErrorModalMessage = nil }

    func navigateToLoginWithPhone(_ phone: String = "") {
        var local = uiState.localPhone
        if !phone.trimmingCharacters(in: .whitespaces).isEmpty {
            let digits = phone.filter { $0.isNumber }
            if digits.count >= 9 { local = String(digits.suffix(9)) }
        }
        uiState.authStep = .identification
        uiState.authMethod = .phone
        uiState.localPhone = local
        uiState.existingAccountErrorModalMessage = nil
        uiState.errorMessage = nil
    }

    func resetToLogin() {
        uiState = AuthUiState(selectedCountry: uiState.selectedCountry, countries: uiState.countries)
    }

    func finishRegistrationToLogin() {
        uiState.authStep = .identification
        uiState.authMethod = .walletId
        uiState.walletId = uiState.registrationSuccessWalletId ?? uiState.walletId
        uiState.errorMessage = nil
    }

    func logout() {
        Task {
            await repository.logout()
            uiState = AuthUiState(selectedCountry: uiState.selectedCountry, countries: uiState.countries)
        }
    }

    // MARK: - PIN oublié

    func openForgotPin() {
        uiState.isForgotPinOpen = true
        uiState.forgotPinStep = 1
        uiState.forgotPinPhone = uiState.fullPhone
        uiState.forgotPinChannel = "sms"
        uiState.forgotPinUserId = nil
        uiState.forgotPinOtp = ""
        uiState.forgotPinNewPin = ""
        uiState.forgotPinConfirmPin = ""
        uiState.isForgotPinLoading = false
        uiState.forgotPinError = nil
        uiState.forgotPinSuccess = nil
    }

    func closeForgotPin() { uiState.isForgotPinOpen = false }
    func setForgotPinPhone(_ v: String) { uiState.forgotPinPhone = v; uiState.forgotPinError = nil }
    func setForgotPinChannel(_ v: String) { uiState.forgotPinChannel = v; uiState.forgotPinError = nil }
    func setForgotPinOtp(_ v: String) { uiState.forgotPinOtp = v; uiState.forgotPinError = nil }
    func setForgotPinNewPin(_ v: String) { uiState.forgotPinNewPin = v; uiState.forgotPinError = nil }
    func setForgotPinConfirmPin(_ v: String) { uiState.forgotPinConfirmPin = v; uiState.forgotPinError = nil }

    func submitForgotPinRequest() {
        let phone = uiState.forgotPinPhone
        let channel = uiState.forgotPinChannel
        uiState.isForgotPinLoading = true
        uiState.forgotPinError = nil
        Task {
            switch await repository.forgotPinRequest(phone: phone, channel: channel) {
            case .success(let res):
                if res.success, let uid = res.userId {
                    uiState.isForgotPinLoading = false
                    uiState.forgotPinStep = 2
                    uiState.forgotPinUserId = uid
                    uiState.forgotPinError = nil
                } else {
                    uiState.isForgotPinLoading = false
                    uiState.forgotPinError = res.error ?? "Impossible d'envoyer le code."
                }
            case .failure(let err):
                uiState.isForgotPinLoading = false
                uiState.forgotPinError = err.localizedDescription.isEmpty ? "Erreur réseau." : err.localizedDescription
            }
        }
    }

    func submitForgotPinVerify() {
        guard let userId = uiState.forgotPinUserId else { return }
        let otp = uiState.forgotPinOtp
        uiState.isForgotPinLoading = true
        uiState.forgotPinError = nil
        Task {
            switch await repository.forgotPinVerify(userId: userId, otp: otp) {
            case .success(let res):
                if res.success {
                    uiState.isForgotPinLoading = false
                    uiState.forgotPinStep = 3
                    uiState.forgotPinError = nil
                } else {
                    uiState.isForgotPinLoading = false
                    uiState.forgotPinError = res.error ?? "Code invalide."
                }
            case .failure(let err):
                uiState.isForgotPinLoading = false
                uiState.forgotPinError = err.localizedDescription.isEmpty
                    ? "Code de vérification invalide ou expiré." : err.localizedDescription
            }
        }
    }

    func submitForgotPinReset() {
        guard let userId = uiState.forgotPinUserId else { return }
        let otp = uiState.forgotPinOtp
        let newPin = uiState.forgotPinNewPin
        let confirmPin = uiState.forgotPinConfirmPin
        if newPin != confirmPin {
            uiState.forgotPinError = "Les nouveaux codes PIN ne correspondent pas."
            return
        }
        uiState.isForgotPinLoading = true
        uiState.forgotPinError = nil
        Task {
            switch await repository.forgotPinReset(userId: userId, otp: otp, newPin: newPin, confirmPin: confirmPin) {
            case .success(let res):
                if res.success {
                    uiState.isForgotPinLoading = false
                    uiState.forgotPinStep = 4
                    uiState.forgotPinSuccess = res.message ?? "Votre PIN a été réinitialisé avec succès."
                    uiState.forgotPinError = nil
                } else {
                    uiState.isForgotPinLoading = false
                    uiState.forgotPinError = res.error ?? "Erreur de réinitialisation."
                }
            case .failure(let err):
                uiState.isForgotPinLoading = false
                uiState.forgotPinError = err.localizedDescription.isEmpty ? "Échec de réinitialisation." : err.localizedDescription
            }
        }
    }
}
