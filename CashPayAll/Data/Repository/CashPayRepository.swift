import Foundation
import Combine

/// Port de data/repository/CashPayRepository.kt (partie authentification, session, profil, pays).
/// Les `Result<T>` Kotlin deviennent `Result<T, Error>` ; les méthodes sont `async`.
/// Les autres domaines (cartes, prêts, agent...) sont ajoutés dans des extensions séparées.
final class CashPayRepository {
    static let shared = CashPayRepository()

    let api = ApiClient.shared
    let dao: LocalStore

    struct RepoError: LocalizedError {
        let message: String
        var errorDescription: String? { message }
    }

    init(dao: LocalStore = LocalStore.shared) {
        self.dao = dao
        api.tokenProvider = { ApiClient.shared.sessionToken }
        // Équivalent du collecteur de session de l'init Kotlin : le jeton alimente ApiClient + WebSocket.
        sessionCancellable = dao.getSession().sink { [weak self] sess in
            guard let self else { return }
            if let token = sess?.sessionToken, !token.isEmpty {
                ApiClient.shared.sessionToken = token
                self.wsClient.connect(tokenOverride: token)
            } else {
                self.wsClient.disconnect()
            }
        }
    }

    private var sessionCancellable: AnyCancellable?

    lazy var wsClient: NotificationWebSocketClient = NotificationWebSocketClient(onNotificationReceived: { [weak self] dto in
        guard let self else { return }
        Task {
            await self.dao.insertNotification(NotificationEntity(
                id: dto.id,
                title: dto.title ?? "",
                description: dto.description ?? "",
                timestamp: dto.timestamp ?? "",
                read: dto.read,
                type: dto.type ?? "general",
                link: dto.link))
        }
    })

    // MARK: - Flux

    var userProfile: AnyPublisher<UserProfileEntity?, Never> { dao.getUserProfile() }
    var session: AnyPublisher<SessionEntity?, Never> { dao.getSession() }
    var transactions: AnyPublisher<[TransactionEntity], Never> { dao.getTransactions() }
    var notifications: AnyPublisher<[NotificationEntity], Never> { dao.getNotifications() }
    var countries: AnyPublisher<[CountryDto], Never> {
        dao.getAllCountries()
            .map { list in list.map { CountryDto(code: $0.code, name: $0.name, dialCode: $0.dialCode) } }
            .eraseToAnyPublisher()
    }

    func getUserProfileOnce() async -> UserProfileEntity? { await dao.getUserProfileOnce() }

    func lockSession() async {
        if let current = await dao.getSessionOnce(), current.isAuthenticated {
            await dao.saveSession(current.copy { $0.isAuthenticated = false })
        }
    }

    func ensureSessionToken() async {
        if (ApiClient.shared.sessionToken ?? "").isEmpty,
           let sess = await dao.getSessionOnce(), let t = sess.sessionToken, !t.isEmpty {
            ApiClient.shared.sessionToken = t
        }
    }

    // MARK: - Messages d'erreur (sanitizeUserError / extractErrorMessage)

    func sanitizeUserError(_ rawMsg: String?, fallback: String) -> String {
        guard let raw = rawMsg, !raw.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return fallback }
        let clean = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        let lower = clean.lowercased()
        let banned = ["<", "<!doctype", "cashpay", "http://", "https://", "api/", "internal server error",
                      "exception", "sockettimeout", "unable to resolve host", "connection reset",
                      "failed to connect", "host"]
        if banned.contains(where: { lower.contains($0) }) || clean.count > 120 { return fallback }
        return clean
    }

    /// Message d'erreur lisible pour une erreur réseau/décodage.
    func userMessage(for error: Error, fallback: String) -> String {
        if let e = error as? ApiClient.ApiError, case .http(_, let msg) = e {
            return sanitizeUserError(msg, fallback: fallback)
        }
        if let r = error as? RepoError { return r.message }
        return sanitizeUserError((error as NSError).localizedDescription, fallback: fallback)
    }

    // MARK: - Pays

    @discardableResult
    func loadCountries() async -> Result<[CountryDto], Error> {
        func store(_ list: [CountryDto]) async {
            await dao.insertCountries(list.map { CountryEntity(code: $0.code, name: $0.name, dialCode: $0.dialCode) })
        }
        let count = await dao.getCountryCount()
        if count == 0 {
            do {
                let response = try await api.getCountries()
                if response.success, !response.countries.isEmpty {
                    let list = response.countries
                    await store(list)
                    return .success(list)
                }
            } catch {}
            let defaults = Self.getDefaultCountries()
            await store(defaults)
            return .success(defaults)
        }
        return .success([]) // observé via le flux
    }

    static func getDefaultCountries() -> [CountryDto] {
        [CountryDto(code: "CD", name: "République démocratique du Congo", dialCode: "+243"),
         CountryDto(code: "CG", name: "Congo", dialCode: "+242"),
         CountryDto(code: "RW", name: "Rwanda", dialCode: "+250"),
         CountryDto(code: "CM", name: "Cameroun", dialCode: "+237"),
         CountryDto(code: "CI", name: "Côte d’Ivoire", dialCode: "+225"),
         CountryDto(code: "SN", name: "Sénégal", dialCode: "+221"),
         CountryDto(code: "GA", name: "Gabon", dialCode: "+241"),
         CountryDto(code: "AO", name: "Angola", dialCode: "+244"),
         CountryDto(code: "KE", name: "Kenya", dialCode: "+254"),
         CountryDto(code: "ZA", name: "Afrique du Sud", dialCode: "+27"),
         CountryDto(code: "FR", name: "France", dialCode: "+33"),
         CountryDto(code: "BE", name: "Belgique", dialCode: "+32"),
         CountryDto(code: "US", name: "États-Unis", dialCode: "+1"),
         CountryDto(code: "CA", name: "Canada", dialCode: "+1"),
         CountryDto(code: "CH", name: "Suisse", dialCode: "+41"),
         CountryDto(code: "GB", name: "Royaume-Uni", dialCode: "+44")]
    }

    // MARK: - Authentification

    func login(walletId: String?, phone: String?) async -> Result<LoginResponse, Error> {
        do {
            let r = try await api.login(LoginRequest(walletId: walletId, phone: phone))
            if r.success { return .success(r) }
            return .failure(RepoError(message: sanitizeUserError(r.error ?? r.message, fallback: "Erreur d'identification")))
        } catch {
            return .failure(RepoError(message: userMessage(for: error, fallback: "Erreur d'identification")))
        }
    }

    func googleLogin(idToken: String) async -> Result<LoginResponse, Error> {
        do {
            let r = try await api.googleLogin(GoogleLoginRequest(idToken: idToken))
            if r.success { return .success(r) }
            return .failure(RepoError(message: sanitizeUserError(r.error ?? r.message, fallback: "Connexion Google impossible")))
        } catch {
            return .failure(RepoError(message: userMessage(for: error, fallback: "Connexion Google impossible")))
        }
    }

    func sendOtp(userId: Int64, channel: String) async -> Result<SendOtpResponse, Error> {
        do {
            let r = try await api.sendOtp(SendOtpRequest(userId: userId, channel: channel))
            if r.success { return .success(r) }
            return .failure(RepoError(message: sanitizeUserError(r.error ?? r.message, fallback: "Impossible d'envoyer l'OTP")))
        } catch {
            return .failure(RepoError(message: userMessage(for: error, fallback: "Impossible d'envoyer l'OTP")))
        }
    }

    func verifyOtp(userId: Int64, otp: String) async -> Result<VerifyOtpResponse, Error> {
        do {
            let body = try await api.verifyOtp(VerifyOtpRequest(userId: userId, otp: otp))
            guard body.success else {
                return .failure(RepoError(message: sanitizeUserError(body.error ?? body.message, fallback: "Code OTP invalide ou expiré")))
            }
            if let token = body.token, !token.isEmpty {
                ApiClient.shared.sessionToken = token
                if let existing = await dao.getSessionOnce() {
                    await dao.saveSession(existing.copy { $0.sessionToken = token })
                } else {
                    await dao.saveSession(SessionEntity(id: 1, userId: userId, walletId: nil, phone: nil,
                                                        isAuthenticated: false, biometricEnabled: true,
                                                        sessionToken: token))
                }
            }
            return .success(body)
        } catch {
            return .failure(RepoError(message: userMessage(for: error, fallback: "Code OTP invalide ou expiré")))
        }
    }

    func verifyPin(userId: Int64, pin: String) async -> Result<VerifyPinResponse, Error> {
        do {
            let body = try await api.verifyPin(VerifyPinRequest(userId: userId, pin: pin))
            if body.authenticated || body.success {
                let profile = await dao.getUserProfileOnce()
                let existing = await dao.getSessionOnce()
                await dao.saveSession(SessionEntity(id: 1, userId: userId, walletId: profile?.walletId,
                                                    phone: profile?.phone, isAuthenticated: true,
                                                    biometricEnabled: true, sessionToken: existing?.sessionToken))
            }
            return .success(body)
        } catch {
            return .failure(RepoError(message: userMessage(for: error, fallback: "Code PIN incorrect.")))
        }
    }

    func installProfile(phone: String) async -> Result<MeResponse, Error> {
        do {
            let normalized = phone.replacingOccurrences(of: "+", with: "").trimmingCharacters(in: .whitespaces)
            let me = try await api.getMe(phone: normalized)
            if me.success, let p = me.profile {
                await dao.insertUserProfile(mapProfileDtoToEntity(p))
                let existing = await dao.getSessionOnce()
                let token = existing?.sessionToken ?? "token_\(p.id)"
                await dao.saveSession(SessionEntity(id: 1, userId: p.id, walletId: p.walletId, phone: p.phone,
                                                    isAuthenticated: false, biometricEnabled: true,
                                                    sessionToken: token))
                return .success(me)
            }
            if me.success { return .success(me) }
            return .failure(RepoError(message: sanitizeUserError(me.error ?? me.message, fallback: "Impossible d'installer le profil.")))
        } catch {
            return .failure(RepoError(message: userMessage(for: error, fallback: "Impossible d'installer le profil.")))
        }
    }

    func updateProfile(phone: String, pin: String, updates: [String: String]) async -> Result<MeResponse, Error> {
        do {
            let normalized = phone.replacingOccurrences(of: "+", with: "").trimmingCharacters(in: .whitespaces)
            let me = try await api.updateMe(phone: normalized, UpdateProfileRequest(pin: pin, updates: updates))
            if me.success, let p = me.profile {
                await dao.insertUserProfile(mapProfileDtoToEntity(p))
                return .success(me)
            }
            return .failure(RepoError(message: sanitizeUserError(me.error ?? me.message,
                                                                 fallback: "Code PIN incorrect ou erreur de mise à jour")))
        } catch {
            return .failure(RepoError(message: userMessage(for: error, fallback: "Code PIN incorrect ou erreur de mise à jour")))
        }
    }

    func setBiometric(enabled: Bool) async { await dao.updateBiometric(enabled) }

    func logout() async {
        wsClient.disconnect()
        ApiClient.shared.sessionToken = nil
        await dao.clearSession()
        await dao.clearUserProfile()
        await dao.clearTransactions()
        await dao.clearNotifications()
    }

    // MARK: - Mapping

    func mapProfileDtoToEntity(_ p: UserProfileDto) -> UserProfileEntity {
        var representative: String?
        if let r = p.representative {
            representative = "\(r.name ?? "") (\(r.relation ?? "")) \(r.contact ?? "")"
                .trimmingCharacters(in: .whitespaces)
        }
        return UserProfileEntity(
            id: p.id, role: p.role, status: p.status, accountType: p.accountType, walletId: p.walletId,
            language: p.language, ussdLanguage: p.ussdLanguage, fullName: p.fullName,
            firstName: p.firstName, lastName: p.lastName, middleName: p.middleName, gender: p.gender,
            maritalStatus: p.maritalStatus, birthDate: p.birthDate, birthPlace: p.birthPlace,
            nationality: p.nationality, email: p.email, phone: p.phone, country: p.country,
            province: p.province, city: p.city, address: p.address, profession: p.profession,
            activityDescription: p.activityDescription, incomePerMonth: p.incomePerMonth,
            profilePhoto: p.profilePhoto, profilePhotoUrl: p.profilePhotoUrl, coverPhoto: p.coverPhoto,
            coverPhotoUrl: p.coverPhotoUrl, signatureImage: p.signatureImage, googleId: p.googleId,
            zoomId: p.zoomId, notificationsChannel: p.notificationsChannel?.joined(separator: ", "),
            assistantSettings: p.assistantSettings, availabilityStatus: p.availabilityStatus,
            schedule: p.schedule, representative: representative,
            verificationStatus: p.verificationStatus, tempPhotoExpiresAt: p.tempPhotoExpiresAt,
            isCryptoActive: p.isCryptoActive, createdAt: p.createdAt,
            astroSign: p.astro?.zodiac?.nameFr ?? p.astro?.zodiac?.key,
            astroElement: p.astro?.zodiac?.symbol, astroLuckyNumber: 7, astroFavorableDay: "Vendredi",
            astroFinanceInsight: "Opportunités d'investissement favorables")
    }
}
