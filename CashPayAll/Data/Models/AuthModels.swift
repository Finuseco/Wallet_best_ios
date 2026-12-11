import Foundation

// Port de data/model/AuthModels.kt (généré depuis les sources Kotlin, noms de types/propriétés/clés JSON identiques).
// Convention : propriété Kotlin nullable => Optional ; non-null avec valeur par défaut => valeur par défaut appliquée au décodage ;
// non-null sans défaut => requis. Décodage tolérant (Int/Double/String/Bool ambigus) via ModelSupport.

struct CountryDto: Codable, Hashable {
    var code: String
    var name: String
    var dialCode: String

    enum CodingKeys: String, CodingKey {
        case code
        case name
        case dialCode
    }

    init(code: String, name: String, dialCode: String) {
        self.code = code
        self.name = name
        self.dialCode = dialCode
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        code = try c.req(.code, String.self)
        name = try c.req(.name, String.self)
        dialCode = try c.req(.dialCode, String.self)
    }
}

extension CountryDto {
    /// Port de `flagEmoji` (indicateurs régionaux Unicode).
    var flagEmoji: String {
        let c = code.uppercased().unicodeScalars
        guard c.count == 2 else { return "" }
        return String(String.UnicodeScalarView(c.compactMap { UnicodeScalar(0x1F1E6 + $0.value - 0x41) }))
    }
}
extension CountryDto: Identifiable {
    /// Identité = code pays.
    var id: String { code }
}

struct CountriesResponse: Codable, Hashable {
    var success: Bool
    var countries: [CountryDto]
    var error: String?

    enum CodingKeys: String, CodingKey {
        case success
        case countries
        case error
    }

    init(success: Bool, countries: [CountryDto] = [], error: String? = nil) {
        self.success = success
        self.countries = countries
        self.error = error
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        success = try c.req(.success, Bool.self)
        countries = c.lv(.countries, [CountryDto].self) ?? []
        error = c.lv(.error, String.self)
    }
}

struct LoginRequest: Codable, Hashable {
    var walletId: String?
    var phone: String?

    enum CodingKeys: String, CodingKey {
        case walletId
        case phone
    }
}

struct GoogleLoginRequest: Codable, Hashable {
    var idToken: String
}

struct LoginResponse: Codable, Hashable {
    var success: Bool
    var userId: Int64?
    var walletId: String?
    var phone: String?
    var email: String?
    var maskedPhone: String?
    var maskedEmail: String?
    var isGoogleLinked: Bool?
    var availableChannels: [String]?
    var channels: [String]?
    var message: String?
    var error: String?

    enum CodingKeys: String, CodingKey {
        case success
        case userId
        case walletId
        case phone
        case email
        case maskedPhone
        case maskedEmail
        case isGoogleLinked
        case availableChannels
        case channels
        case message
        case error
    }

    init(success: Bool, userId: Int64? = nil, walletId: String? = nil, phone: String? = nil, email: String? = nil, maskedPhone: String? = nil, maskedEmail: String? = nil, isGoogleLinked: Bool? = nil, availableChannels: [String]? = nil, channels: [String]? = nil, message: String? = nil, error: String? = nil) {
        self.success = success
        self.userId = userId
        self.walletId = walletId
        self.phone = phone
        self.email = email
        self.maskedPhone = maskedPhone
        self.maskedEmail = maskedEmail
        self.isGoogleLinked = isGoogleLinked
        self.availableChannels = availableChannels
        self.channels = channels
        self.message = message
        self.error = error
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        success = try c.req(.success, Bool.self)
        userId = c.lv(.userId, Int64.self)
        walletId = c.lv(.walletId, String.self)
        phone = c.lv(.phone, String.self)
        email = c.lv(.email, String.self)
        maskedPhone = c.lv(.maskedPhone, String.self)
        maskedEmail = c.lv(.maskedEmail, String.self)
        isGoogleLinked = c.lv(.isGoogleLinked, Bool.self)
        availableChannels = c.lv(.availableChannels, [String].self)
        channels = c.lv(.channels, [String].self)
        message = c.lv(.message, String.self)
        error = c.lv(.error, String.self)
    }
}

extension LoginResponse {
    var effectiveChannels: [String] { availableChannels ?? channels ?? ["sms", "email", "whatsapp"] }
}

struct SendOtpRequest: Codable, Hashable {
    var userId: Int64
    var channel: String

    enum CodingKeys: String, CodingKey {
        case userId
        case channel
    }
}

struct SendOtpResponse: Codable, Hashable {
    var success: Bool
    var message: String?
    var channel: String?
    var destination: String?
    var userId: Int64?
    var error: String?

    enum CodingKeys: String, CodingKey {
        case success
        case message
        case channel
        case destination
        case userId
        case error
    }

    init(success: Bool, message: String? = nil, channel: String? = nil, destination: String? = nil, userId: Int64? = nil, error: String? = nil) {
        self.success = success
        self.message = message
        self.channel = channel
        self.destination = destination
        self.userId = userId
        self.error = error
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        success = try c.req(.success, Bool.self)
        message = c.lv(.message, String.self)
        channel = c.lv(.channel, String.self)
        destination = c.lv(.destination, String.self)
        userId = c.lv(.userId, Int64.self)
        error = c.lv(.error, String.self)
    }
}

struct VerifyOtpRequest: Codable, Hashable {
    var userId: Int64
    var otp: String

    enum CodingKeys: String, CodingKey {
        case userId
        case otp
    }
}

struct VerifyOtpResponse: Codable, Hashable {
    var success: Bool
    var message: String?
    var token: String?
    var error: String?

    enum CodingKeys: String, CodingKey {
        case success
        case message
        case token
        case error
    }

    init(success: Bool, message: String? = nil, token: String? = nil, error: String? = nil) {
        self.success = success
        self.message = message
        self.token = token
        self.error = error
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        success = try c.req(.success, Bool.self)
        message = c.lv(.message, String.self)
        token = c.lv(.token, String.self)
        error = c.lv(.error, String.self)
    }
}

struct VerifyPinRequest: Codable, Hashable {
    var userId: Int64
    var pin: String

    enum CodingKeys: String, CodingKey {
        case userId
        case pin
    }
}

struct UserRefDto: Codable, Hashable, Identifiable {
    var id: Int64

    enum CodingKeys: String, CodingKey {
        case id
    }

    init(id: Int64) {
        self.id = id
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = try c.req(.id, Int64.self)
    }
}

struct VerifyPinResponse: Codable, Hashable {
    var success: Bool
    var authenticated: Bool
    var user: UserRefDto?
    var error: String?

    enum CodingKeys: String, CodingKey {
        case success
        case authenticated
        case user
        case error
    }

    init(success: Bool, authenticated: Bool = false, user: UserRefDto? = nil, error: String? = nil) {
        self.success = success
        self.authenticated = authenticated
        self.user = user
        self.error = error
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        success = try c.req(.success, Bool.self)
        authenticated = c.lv(.authenticated, Bool.self) ?? false
        user = c.lv(.user, UserRefDto.self)
        error = c.lv(.error, String.self)
    }
}

struct AvatarDto: Codable, Hashable {
    var available: Bool
    var source: String?
    var url: String?
    var `default`: Bool

    enum CodingKeys: String, CodingKey {
        case available
        case source
        case url
        case `default`
    }

    init(available: Bool = false, source: String? = nil, url: String? = nil, `default`: Bool = true) {
        self.available = available
        self.source = source
        self.url = url
        self.`default` = `default`
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        available = c.lv(.available, Bool.self) ?? false
        source = c.lv(.source, String.self)
        url = c.lv(.url, String.self)
        `default` = c.lv(.`default`, Bool.self) ?? true
    }
}

struct ProfileInstallationDto: Codable, Hashable {
    var ready: Bool
    var userId: Int64
    var walletId: String?
    var phone: String?
    var avatar: AvatarDto?

    enum CodingKeys: String, CodingKey {
        case ready
        case userId
        case walletId
        case phone
        case avatar
    }

    init(ready: Bool = false, userId: Int64 = 0, walletId: String? = nil, phone: String? = nil, avatar: AvatarDto? = nil) {
        self.ready = ready
        self.userId = userId
        self.walletId = walletId
        self.phone = phone
        self.avatar = avatar
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        ready = c.lv(.ready, Bool.self) ?? false
        userId = c.lv(.userId, Int64.self) ?? 0
        walletId = c.lv(.walletId, String.self)
        phone = c.lv(.phone, String.self)
        avatar = c.lv(.avatar, AvatarDto.self)
    }
}

struct ZodiacDto: Codable, Hashable {
    var key: String?
    var symbol: String?
    var nameFr: String?
    var nameEn: String?

    enum CodingKeys: String, CodingKey {
        case key
        case symbol
        case nameFr
        case nameEn
    }

    init(key: String? = nil, symbol: String? = nil, nameFr: String? = nil, nameEn: String? = nil) {
        self.key = key
        self.symbol = symbol
        self.nameFr = nameFr
        self.nameEn = nameEn
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        key = c.lv(.key, String.self)
        symbol = c.lv(.symbol, String.self)
        nameFr = c.lv(.nameFr, String.self)
        nameEn = c.lv(.nameEn, String.self)
    }
}

struct AstroProfileDto: Codable, Hashable {
    var userId: Int64?
    var birthDate: String?
    var zodiac: ZodiacDto?

    enum CodingKeys: String, CodingKey {
        case userId
        case birthDate
        case zodiac
    }

    init(userId: Int64? = nil, birthDate: String? = nil, zodiac: ZodiacDto? = nil) {
        self.userId = userId
        self.birthDate = birthDate
        self.zodiac = zodiac
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        userId = c.lv(.userId, Int64.self)
        birthDate = c.lv(.birthDate, String.self)
        zodiac = c.lv(.zodiac, ZodiacDto.self)
    }
}

struct RepresentativeDto: Codable, Hashable {
    var name: String?
    var contact: String?
    var relation: String?

    enum CodingKeys: String, CodingKey {
        case name
        case contact
        case relation
    }

    init(name: String? = nil, contact: String? = nil, relation: String? = nil) {
        self.name = name
        self.contact = contact
        self.relation = relation
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        name = c.lv(.name, String.self)
        contact = c.lv(.contact, String.self)
        relation = c.lv(.relation, String.self)
    }
}

struct UserProfileDto: Codable, Hashable, Identifiable {
    var id: Int64
    var role: String?
    var status: String?
    var accountType: String?
    var walletId: String?
    var language: String?
    var ussdLanguage: String?
    var fullName: String?
    var firstName: String?
    var lastName: String?
    var middleName: String?
    var gender: String?
    var maritalStatus: String?
    var birthDate: String?
    var birthPlace: String?
    var nationality: String?
    var email: String?
    var phone: String?
    var country: String?
    var province: String?
    var city: String?
    var address: String?
    var profession: String?
    var activityDescription: String?
    var incomePerMonth: String?
    var profilePhoto: String?
    var profilePhotoUrl: String?
    var coverPhoto: String?
    var coverPhotoUrl: String?
    var signatureImage: String?
    var googleId: String?
    var zoomId: String?
    var notificationsChannel: [String]?
    var assistantSettings: String?
    var availabilityStatus: String?
    var schedule: String?
    var representative: RepresentativeDto?
    var verificationStatus: String?
    var tempPhotoExpiresAt: String?
    var isCryptoActive: Bool?
    var createdAt: String?
    var astro: AstroProfileDto?

    enum CodingKeys: String, CodingKey {
        case id
        case role
        case status
        case accountType
        case walletId
        case language
        case ussdLanguage
        case fullName
        case firstName
        case lastName
        case middleName
        case gender
        case maritalStatus
        case birthDate
        case birthPlace
        case nationality
        case email
        case phone
        case country
        case province
        case city
        case address
        case profession
        case activityDescription
        case incomePerMonth
        case profilePhoto
        case profilePhotoUrl
        case coverPhoto
        case coverPhotoUrl
        case signatureImage
        case googleId
        case zoomId
        case notificationsChannel
        case assistantSettings
        case availabilityStatus
        case schedule
        case representative
        case verificationStatus
        case tempPhotoExpiresAt
        case isCryptoActive
        case createdAt
        case astro
    }

    init(id: Int64 = 0, role: String? = nil, status: String? = nil, accountType: String? = nil, walletId: String? = nil, language: String? = "fr", ussdLanguage: String? = "fr", fullName: String? = nil, firstName: String? = nil, lastName: String? = nil, middleName: String? = nil, gender: String? = nil, maritalStatus: String? = nil, birthDate: String? = nil, birthPlace: String? = nil, nationality: String? = nil, email: String? = nil, phone: String? = nil, country: String? = "République démocratique du Congo", province: String? = nil, city: String? = nil, address: String? = nil, profession: String? = nil, activityDescription: String? = nil, incomePerMonth: String? = nil, profilePhoto: String? = nil, profilePhotoUrl: String? = nil, coverPhoto: String? = nil, coverPhotoUrl: String? = nil, signatureImage: String? = nil, googleId: String? = nil, zoomId: String? = nil, notificationsChannel: [String]? = nil, assistantSettings: String? = nil, availabilityStatus: String? = "offline", schedule: String? = nil, representative: RepresentativeDto? = nil, verificationStatus: String? = nil, tempPhotoExpiresAt: String? = nil, isCryptoActive: Bool? = false, createdAt: String? = nil, astro: AstroProfileDto? = nil) {
        self.id = id
        self.role = role
        self.status = status
        self.accountType = accountType
        self.walletId = walletId
        self.language = language
        self.ussdLanguage = ussdLanguage
        self.fullName = fullName
        self.firstName = firstName
        self.lastName = lastName
        self.middleName = middleName
        self.gender = gender
        self.maritalStatus = maritalStatus
        self.birthDate = birthDate
        self.birthPlace = birthPlace
        self.nationality = nationality
        self.email = email
        self.phone = phone
        self.country = country
        self.province = province
        self.city = city
        self.address = address
        self.profession = profession
        self.activityDescription = activityDescription
        self.incomePerMonth = incomePerMonth
        self.profilePhoto = profilePhoto
        self.profilePhotoUrl = profilePhotoUrl
        self.coverPhoto = coverPhoto
        self.coverPhotoUrl = coverPhotoUrl
        self.signatureImage = signatureImage
        self.googleId = googleId
        self.zoomId = zoomId
        self.notificationsChannel = notificationsChannel
        self.assistantSettings = assistantSettings
        self.availabilityStatus = availabilityStatus
        self.schedule = schedule
        self.representative = representative
        self.verificationStatus = verificationStatus
        self.tempPhotoExpiresAt = tempPhotoExpiresAt
        self.isCryptoActive = isCryptoActive
        self.createdAt = createdAt
        self.astro = astro
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = c.lv(.id, Int64.self) ?? 0
        role = c.lv(.role, String.self)
        status = c.lv(.status, String.self)
        accountType = c.lv(.accountType, String.self)
        walletId = c.lv(.walletId, String.self)
        language = c.has(.language) ? c.lv(.language, String.self) : "fr"
        ussdLanguage = c.has(.ussdLanguage) ? c.lv(.ussdLanguage, String.self) : "fr"
        fullName = c.lv(.fullName, String.self)
        firstName = c.lv(.firstName, String.self)
        lastName = c.lv(.lastName, String.self)
        middleName = c.lv(.middleName, String.self)
        gender = c.lv(.gender, String.self)
        maritalStatus = c.lv(.maritalStatus, String.self)
        birthDate = c.lv(.birthDate, String.self)
        birthPlace = c.lv(.birthPlace, String.self)
        nationality = c.lv(.nationality, String.self)
        email = c.lv(.email, String.self)
        phone = c.lv(.phone, String.self)
        country = c.has(.country) ? c.lv(.country, String.self) : "République démocratique du Congo"
        province = c.lv(.province, String.self)
        city = c.lv(.city, String.self)
        address = c.lv(.address, String.self)
        profession = c.lv(.profession, String.self)
        activityDescription = c.lv(.activityDescription, String.self)
        incomePerMonth = c.lv(.incomePerMonth, String.self)
        profilePhoto = c.lv(.profilePhoto, String.self)
        profilePhotoUrl = c.lv(.profilePhotoUrl, String.self)
        coverPhoto = c.lv(.coverPhoto, String.self)
        coverPhotoUrl = c.lv(.coverPhotoUrl, String.self)
        signatureImage = c.lv(.signatureImage, String.self)
        googleId = c.lv(.googleId, String.self)
        zoomId = c.lv(.zoomId, String.self)
        notificationsChannel = c.lv(.notificationsChannel, [String].self)
        assistantSettings = c.lv(.assistantSettings, String.self)
        availabilityStatus = c.has(.availabilityStatus) ? c.lv(.availabilityStatus, String.self) : "offline"
        schedule = c.lv(.schedule, String.self)
        representative = c.lv(.representative, RepresentativeDto.self)
        verificationStatus = c.lv(.verificationStatus, String.self)
        tempPhotoExpiresAt = c.lv(.tempPhotoExpiresAt, String.self)
        isCryptoActive = c.has(.isCryptoActive) ? c.lv(.isCryptoActive, Bool.self) : false
        createdAt = c.lv(.createdAt, String.self)
        astro = c.lv(.astro, AstroProfileDto.self)
    }
}

struct MeResponse: Codable, Hashable {
    var success: Bool
    var found: Bool?
    var profileInstallation: ProfileInstallationDto?
    var profile: UserProfileDto?
    var error: String?
    var message: String?

    enum CodingKeys: String, CodingKey {
        case success
        case found
        case profileInstallation
        case profile
        case error
        case message
    }

    init(success: Bool, found: Bool? = nil, profileInstallation: ProfileInstallationDto? = nil, profile: UserProfileDto? = nil, error: String? = nil, message: String? = nil) {
        self.success = success
        self.found = found
        self.profileInstallation = profileInstallation
        self.profile = profile
        self.error = error
        self.message = message
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        success = try c.req(.success, Bool.self)
        found = c.lv(.found, Bool.self)
        profileInstallation = c.lv(.profileInstallation, ProfileInstallationDto.self)
        profile = c.lv(.profile, UserProfileDto.self)
        error = c.lv(.error, String.self)
        message = c.lv(.message, String.self)
    }
}

struct UpdateProfileRequest: Codable, Hashable {
    var pin: String
    var updates: [String: String]

    enum CodingKeys: String, CodingKey {
        case pin
        case updates
    }
}

struct RegisterRequest: Codable, Hashable {
    var action: String
    var phone: String?
    var countryCode: String?
    var country: String?
    var accountType: String?
    var preferredOtpChannel: String?
    var language: String? = "fr"
    var companyName: String?
    var firstName: String?
    var middleName: String?
    var lastName: String?
    var gender: String?
    var birthDate: String?
    var maritalStatus: String?
    var nationality: String?
    var email: String?
    var otp: String?
    var city: String?
    var address: String?
    var profession: String?
    var idType: String?
    var idNumber: String?
    var idFrontImage: String?
    var profilePhoto: String?
    var signatureImage: String?
    var representative: RepresentativeDto?

    enum CodingKeys: String, CodingKey {
        case action
        case phone
        case countryCode
        case country
        case accountType = "account_type"
        case preferredOtpChannel = "preferred_otp_channel"
        case language
        case companyName = "company_name"
        case firstName = "first_name"
        case middleName = "middle_name"
        case lastName = "last_name"
        case gender
        case birthDate = "birth_date"
        case maritalStatus = "marital_status"
        case nationality
        case email
        case otp
        case city
        case address
        case profession
        case idType = "id_type"
        case idNumber = "id_number"
        case idFrontImage = "id_front_image"
        case profilePhoto = "profile_photo"
        case signatureImage = "signature_image"
        case representative
    }
}

struct RegisterUserDto: Codable, Hashable, Identifiable {
    var id: Int64?
    var idWallet: String?
    var walletId: String?
    var fullName: String?
    var firstName: String?
    var lastName: String?
    var phone: String?
    var country: String?
    var accountType: String?

    enum CodingKeys: String, CodingKey {
        case id
        case idWallet = "id_wallet"
        case walletId
        case fullName = "full_name"
        case firstName
        case lastName
        case phone
        case country
        case accountType = "account_type"
    }

    init(id: Int64? = nil, idWallet: String? = nil, walletId: String? = nil, fullName: String? = nil, firstName: String? = nil, lastName: String? = nil, phone: String? = nil, country: String? = nil, accountType: String? = nil) {
        self.id = id
        self.idWallet = idWallet
        self.walletId = walletId
        self.fullName = fullName
        self.firstName = firstName
        self.lastName = lastName
        self.phone = phone
        self.country = country
        self.accountType = accountType
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = c.lv(.id, Int64.self)
        idWallet = c.lv(.idWallet, String.self)
        walletId = c.lv(.walletId, String.self)
        fullName = c.lv(.fullName, String.self)
        firstName = c.lv(.firstName, String.self)
        lastName = c.lv(.lastName, String.self)
        phone = c.lv(.phone, String.self)
        country = c.lv(.country, String.self)
        accountType = c.lv(.accountType, String.self)
    }
}

extension RegisterUserDto {
    var effectiveWalletId: String { idWallet ?? walletId ?? "" }
    var effectiveFullName: String {
        fullName ?? "\(firstName ?? "") \(lastName ?? "")".trimmingCharacters(in: .whitespacesAndNewlines)
    }
}

struct RegisterResponse: Codable, Hashable {
    var success: Bool
    var action: String?
    var phone: String?
    var countryCode: String?
    var country: String?
    var accountType: String?
    var email: String?
    var emailVerificationRequired: Bool?
    var phoneVerificationRequired: Bool?
    var phoneVerified: Bool?
    var emailVerified: Bool?
    var next: String?
    var idWallet: String?
    var idWalletAlt: String?
    var token: String?
    var user: RegisterUserDto?
    var message: String?
    var error: String?

    enum CodingKeys: String, CodingKey {
        case success
        case action
        case phone
        case countryCode
        case country
        case accountType = "account_type"
        case email
        case emailVerificationRequired
        case phoneVerificationRequired
        case phoneVerified
        case emailVerified
        case next
        case idWallet = "id_wallet"
        case idWalletAlt = "idWallet"
        case token
        case user
        case message
        case error
    }

    init(success: Bool, action: String? = nil, phone: String? = nil, countryCode: String? = nil, country: String? = nil, accountType: String? = nil, email: String? = nil, emailVerificationRequired: Bool? = nil, phoneVerificationRequired: Bool? = nil, phoneVerified: Bool? = nil, emailVerified: Bool? = nil, next: String? = nil, idWallet: String? = nil, idWalletAlt: String? = nil, token: String? = nil, user: RegisterUserDto? = nil, message: String? = nil, error: String? = nil) {
        self.success = success
        self.action = action
        self.phone = phone
        self.countryCode = countryCode
        self.country = country
        self.accountType = accountType
        self.email = email
        self.emailVerificationRequired = emailVerificationRequired
        self.phoneVerificationRequired = phoneVerificationRequired
        self.phoneVerified = phoneVerified
        self.emailVerified = emailVerified
        self.next = next
        self.idWallet = idWallet
        self.idWalletAlt = idWalletAlt
        self.token = token
        self.user = user
        self.message = message
        self.error = error
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        success = try c.req(.success, Bool.self)
        action = c.lv(.action, String.self)
        phone = c.lv(.phone, String.self)
        countryCode = c.lv(.countryCode, String.self)
        country = c.lv(.country, String.self)
        accountType = c.lv(.accountType, String.self)
        email = c.lv(.email, String.self)
        emailVerificationRequired = c.lv(.emailVerificationRequired, Bool.self)
        phoneVerificationRequired = c.lv(.phoneVerificationRequired, Bool.self)
        phoneVerified = c.lv(.phoneVerified, Bool.self)
        emailVerified = c.lv(.emailVerified, Bool.self)
        next = c.lv(.next, String.self)
        idWallet = c.lv(.idWallet, String.self)
        idWalletAlt = c.lv(.idWalletAlt, String.self)
        token = c.lv(.token, String.self)
        user = c.lv(.user, RegisterUserDto.self)
        message = c.lv(.message, String.self)
        error = c.lv(.error, String.self)
    }
}

extension RegisterResponse {
    var effectiveWalletId: String? { idWallet ?? idWalletAlt ?? user?.effectiveWalletId }
    var effectiveFullName: String? { user?.effectiveFullName }
}

struct WalletInfoDto: Codable, Hashable, Identifiable {
    var id: Int64
    var userId: Int64
    var walletId: String
    var isGroupWallet: Bool
    var lastUpdated: String?

    enum CodingKeys: String, CodingKey {
        case id
        case userId
        case walletId
        case isGroupWallet
        case lastUpdated
    }

    init(id: Int64, userId: Int64, walletId: String, isGroupWallet: Bool = false, lastUpdated: String? = nil) {
        self.id = id
        self.userId = userId
        self.walletId = walletId
        self.isGroupWallet = isGroupWallet
        self.lastUpdated = lastUpdated
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = try c.req(.id, Int64.self)
        userId = try c.req(.userId, Int64.self)
        walletId = try c.req(.walletId, String.self)
        isGroupWallet = c.lv(.isGroupWallet, Bool.self) ?? false
        lastUpdated = c.lv(.lastUpdated, String.self)
    }
}

struct NationalCurrencyDto: Codable, Hashable {
    var countryCode: String?
    var code: String?
    var name: String?
    var symbol: String?
    var rate: Double?
    var exchangeRate: Double?
    var rateToUsd: Double?
    var usdRate: Double?

    enum CodingKeys: String, CodingKey {
        case countryCode
        case code
        case name
        case symbol
        case rate
        case exchangeRate
        case rateToUsd
        case usdRate
    }

    init(countryCode: String? = nil, code: String? = nil, name: String? = nil, symbol: String? = nil, rate: Double? = nil, exchangeRate: Double? = nil, rateToUsd: Double? = nil, usdRate: Double? = nil) {
        self.countryCode = countryCode
        self.code = code
        self.name = name
        self.symbol = symbol
        self.rate = rate
        self.exchangeRate = exchangeRate
        self.rateToUsd = rateToUsd
        self.usdRate = usdRate
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        countryCode = c.lv(.countryCode, String.self)
        code = c.lv(.code, String.self)
        name = c.lv(.name, String.self)
        symbol = c.lv(.symbol, String.self)
        rate = c.lv(.rate, Double.self)
        exchangeRate = c.lv(.exchangeRate, Double.self)
        rateToUsd = c.lv(.rateToUsd, Double.self)
        usdRate = c.lv(.usdRate, Double.self)
    }
}

extension NationalCurrencyDto {
    var effectiveRate: Double? { rate ?? exchangeRate ?? rateToUsd ?? usdRate }
}

struct CryptoBalanceDto: Codable, Hashable {
    var currency: String
    var balance: Double

    enum CodingKeys: String, CodingKey {
        case currency
        case balance
    }

    init(currency: String, balance: Double) {
        self.currency = currency
        self.balance = balance
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        currency = try c.req(.currency, String.self)
        balance = try c.req(.balance, Double.self)
    }
}

struct BalancesDto: Codable, Hashable {
    var fiat: [String: Double]
    var crypto: [CryptoBalanceDto]

    enum CodingKeys: String, CodingKey {
        case fiat
        case crypto
    }

    init(fiat: [String: Double] = [:], crypto: [CryptoBalanceDto] = []) {
        self.fiat = fiat
        self.crypto = crypto
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        fiat = c.lv(.fiat, [String: Double].self) ?? [:]
        crypto = c.lv(.crypto, [CryptoBalanceDto].self) ?? []
    }
}

struct BitcoinInfoDto: Codable, Hashable {
    var address: String?
    var balance: Double
    var available: Bool

    enum CodingKeys: String, CodingKey {
        case address
        case balance
        case available
    }

    init(address: String? = nil, balance: Double = 0.0, available: Bool = false) {
        self.address = address
        self.balance = balance
        self.available = available
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        address = c.lv(.address, String.self)
        balance = c.lv(.balance, Double.self) ?? 0.0
        available = c.lv(.available, Bool.self) ?? false
    }
}

struct CardInfoDto: Codable, Hashable, Identifiable {
    var id: String?
    var brand: String?
    var cardType: String?
    var currency: String?
    var last4: String?
    var status: String?
    var isPrimary: Bool
    var cardProviderId: String?

    enum CodingKeys: String, CodingKey {
        case id
        case brand
        case cardType
        case currency
        case last4
        case status
        case isPrimary
        case cardProviderId
    }

    init(id: String? = nil, brand: String? = nil, cardType: String? = nil, currency: String? = "USD", last4: String? = nil, status: String? = nil, isPrimary: Bool = false, cardProviderId: String? = nil) {
        self.id = id
        self.brand = brand
        self.cardType = cardType
        self.currency = currency
        self.last4 = last4
        self.status = status
        self.isPrimary = isPrimary
        self.cardProviderId = cardProviderId
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = c.lv(.id, String.self)
        brand = c.lv(.brand, String.self)
        cardType = c.lv(.cardType, String.self)
        currency = c.has(.currency) ? c.lv(.currency, String.self) : "USD"
        last4 = c.lv(.last4, String.self)
        status = c.lv(.status, String.self)
        isPrimary = c.lv(.isPrimary, Bool.self) ?? false
        cardProviderId = c.lv(.cardProviderId, String.self)
    }
}

struct WalletResponse: Codable, Hashable {
    var success: Bool
    var wallet: WalletInfoDto?
    var nationalCurrency: NationalCurrencyDto?
    var balances: BalancesDto?
    var bitcoin: BitcoinInfoDto?
    var cards: [CardInfoDto]
    var rate: Double?
    var exchangeRate: Double?
    var rates: [String: Double]?
    var error: String?

    enum CodingKeys: String, CodingKey {
        case success
        case wallet
        case nationalCurrency
        case balances
        case bitcoin
        case cards
        case rate
        case exchangeRate
        case rates
        case error
    }

    init(success: Bool, wallet: WalletInfoDto? = nil, nationalCurrency: NationalCurrencyDto? = nil, balances: BalancesDto? = nil, bitcoin: BitcoinInfoDto? = nil, cards: [CardInfoDto] = [], rate: Double? = nil, exchangeRate: Double? = nil, rates: [String: Double]? = nil, error: String? = nil) {
        self.success = success
        self.wallet = wallet
        self.nationalCurrency = nationalCurrency
        self.balances = balances
        self.bitcoin = bitcoin
        self.cards = cards
        self.rate = rate
        self.exchangeRate = exchangeRate
        self.rates = rates
        self.error = error
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        success = try c.req(.success, Bool.self)
        wallet = c.lv(.wallet, WalletInfoDto.self)
        nationalCurrency = c.lv(.nationalCurrency, NationalCurrencyDto.self)
        balances = c.lv(.balances, BalancesDto.self)
        bitcoin = c.lv(.bitcoin, BitcoinInfoDto.self)
        cards = c.lv(.cards, [CardInfoDto].self) ?? []
        rate = c.lv(.rate, Double.self)
        exchangeRate = c.lv(.exchangeRate, Double.self)
        rates = c.lv(.rates, [String: Double].self)
        error = c.lv(.error, String.self)
    }
}

struct TransferCurrencyDto: Codable, Hashable {
    var code: String
    var name: String
    var symbol: String
    var type: String
    var balance: Double
    var rate: Double?
    var exchangeRate: Double?

    enum CodingKeys: String, CodingKey {
        case code
        case name
        case symbol
        case type
        case balance
        case rate
        case exchangeRate
    }

    init(code: String, name: String, symbol: String, type: String, balance: Double, rate: Double? = nil, exchangeRate: Double? = nil) {
        self.code = code
        self.name = name
        self.symbol = symbol
        self.type = type
        self.balance = balance
        self.rate = rate
        self.exchangeRate = exchangeRate
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        code = try c.req(.code, String.self)
        name = try c.req(.name, String.self)
        symbol = try c.req(.symbol, String.self)
        type = try c.req(.type, String.self)
        balance = try c.req(.balance, Double.self)
        rate = c.lv(.rate, Double.self)
        exchangeRate = c.lv(.exchangeRate, Double.self)
    }
}

struct TransfersMetaResponse: Codable, Hashable {
    var success: Bool
    var country: [String: String]?
    var localCurrency: NationalCurrencyDto?
    var currencies: [TransferCurrencyDto]
    var rate: Double?
    var exchangeRate: Double?
    var rates: [String: Double]?
    var error: String?

    enum CodingKeys: String, CodingKey {
        case success
        case country
        case localCurrency
        case currencies
        case rate
        case exchangeRate
        case rates
        case error
    }

    init(success: Bool, country: [String: String]? = nil, localCurrency: NationalCurrencyDto? = nil, currencies: [TransferCurrencyDto] = [], rate: Double? = nil, exchangeRate: Double? = nil, rates: [String: Double]? = nil, error: String? = nil) {
        self.success = success
        self.country = country
        self.localCurrency = localCurrency
        self.currencies = currencies
        self.rate = rate
        self.exchangeRate = exchangeRate
        self.rates = rates
        self.error = error
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        success = try c.req(.success, Bool.self)
        country = c.lv(.country, [String: String].self)
        localCurrency = c.lv(.localCurrency, NationalCurrencyDto.self)
        currencies = c.lv(.currencies, [TransferCurrencyDto].self) ?? []
        rate = c.lv(.rate, Double.self)
        exchangeRate = c.lv(.exchangeRate, Double.self)
        rates = c.lv(.rates, [String: Double].self)
        error = c.lv(.error, String.self)
    }
}

struct TransferRequest: Codable, Hashable {
    var userId: Int64
    var receiverWalletId: String?
    var recipientAddress: String?
    var amount: Double
    var currency: String
    var pin: String?
    var preview: Bool?

    enum CodingKeys: String, CodingKey {
        case userId
        case receiverWalletId
        case recipientAddress
        case amount
        case currency
        case pin
        case preview
    }
}

struct TransactionDetailsDto: Codable, Hashable, Identifiable {
    var id: Int64?
    var reference: String?
    var amount: Double?
    var currency: NationalCurrencyDto?
    var senderWalletId: String?
    var receiverWalletId: String?
    var fee: Double?
    var senderNewBalance: Double?
    var receiverNewBalance: Double?

    enum CodingKeys: String, CodingKey {
        case id
        case reference
        case amount
        case currency
        case senderWalletId
        case receiverWalletId
        case fee
        case senderNewBalance
        case receiverNewBalance
    }

    init(id: Int64? = nil, reference: String? = nil, amount: Double? = nil, currency: NationalCurrencyDto? = nil, senderWalletId: String? = nil, receiverWalletId: String? = nil, fee: Double? = nil, senderNewBalance: Double? = nil, receiverNewBalance: Double? = nil) {
        self.id = id
        self.reference = reference
        self.amount = amount
        self.currency = currency
        self.senderWalletId = senderWalletId
        self.receiverWalletId = receiverWalletId
        self.fee = fee
        self.senderNewBalance = senderNewBalance
        self.receiverNewBalance = receiverNewBalance
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = c.lv(.id, Int64.self)
        reference = c.lv(.reference, String.self)
        amount = c.lv(.amount, Double.self)
        currency = c.lv(.currency, NationalCurrencyDto.self)
        senderWalletId = c.lv(.senderWalletId, String.self)
        receiverWalletId = c.lv(.receiverWalletId, String.self)
        fee = c.lv(.fee, Double.self)
        senderNewBalance = c.lv(.senderNewBalance, Double.self)
        receiverNewBalance = c.lv(.receiverNewBalance, Double.self)
    }
}

struct TransferResponse: Codable, Hashable {
    var success: Bool
    var status: Int?
    var message: String?
    var amount: Double?
    var currency: String?
    var fee: Double?
    var totalDebit: Double?
    var transaction: TransactionDetailsDto?
    var error: String?

    enum CodingKeys: String, CodingKey {
        case success
        case status
        case message
        case amount
        case currency
        case fee
        case totalDebit
        case transaction
        case error
    }

    init(success: Bool, status: Int? = nil, message: String? = nil, amount: Double? = nil, currency: String? = nil, fee: Double? = nil, totalDebit: Double? = nil, transaction: TransactionDetailsDto? = nil, error: String? = nil) {
        self.success = success
        self.status = status
        self.message = message
        self.amount = amount
        self.currency = currency
        self.fee = fee
        self.totalDebit = totalDebit
        self.transaction = transaction
        self.error = error
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        success = try c.req(.success, Bool.self)
        status = c.lv(.status, Int.self)
        message = c.lv(.message, String.self)
        amount = c.lv(.amount, Double.self)
        currency = c.lv(.currency, String.self)
        fee = c.lv(.fee, Double.self)
        totalDebit = c.lv(.totalDebit, Double.self)
        transaction = c.lv(.transaction, TransactionDetailsDto.self)
        error = c.lv(.error, String.self)
    }
}

struct TransactionUserDto: Codable, Hashable {
    var userId: Int64?
    var walletId: String?
    var fullName: String?
    var profilePhoto: String?

    enum CodingKeys: String, CodingKey {
        case userId
        case walletId
        case fullName
        case profilePhoto
    }

    init(userId: Int64? = nil, walletId: String? = nil, fullName: String? = nil, profilePhoto: String? = nil) {
        self.userId = userId
        self.walletId = walletId
        self.fullName = fullName
        self.profilePhoto = profilePhoto
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        userId = c.lv(.userId, Int64.self)
        walletId = c.lv(.walletId, String.self)
        fullName = c.lv(.fullName, String.self)
        profilePhoto = c.lv(.profilePhoto, String.self)
    }
}

struct TransactionDisplayDto: Codable, Hashable {
    var kind: String?
    var name: String?
    var avatar: String?
    var icon: String?

    enum CodingKeys: String, CodingKey {
        case kind
        case name
        case avatar
        case icon
    }

    init(kind: String? = nil, name: String? = nil, avatar: String? = nil, icon: String? = nil) {
        self.kind = kind
        self.name = name
        self.avatar = avatar
        self.icon = icon
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        kind = c.lv(.kind, String.self)
        name = c.lv(.name, String.self)
        avatar = c.lv(.avatar, String.self)
        icon = c.lv(.icon, String.self)
    }
}

struct TransactionItemDto: Codable, Hashable, Identifiable {
    var id: Int64
    var reference: String?
    var type: String?
    var status: String?
    var direction: String?
    var amount: String?
    var currency: String?
    var fee: String?
    var description: String?
    var sender: TransactionUserDto?
    var receiver: TransactionUserDto?
    var otherUser: TransactionUserDto?
    var display: TransactionDisplayDto?
    var createdAt: String?

    enum CodingKeys: String, CodingKey {
        case id
        case reference
        case type
        case status
        case direction
        case amount
        case currency
        case fee
        case description
        case sender
        case receiver
        case otherUser
        case display
        case createdAt
    }

    init(id: Int64, reference: String? = nil, type: String? = nil, status: String? = "completed", direction: String? = nil, amount: String? = "0.00", currency: String? = "USD", fee: String? = "0.00", description: String? = nil, sender: TransactionUserDto? = nil, receiver: TransactionUserDto? = nil, otherUser: TransactionUserDto? = nil, display: TransactionDisplayDto? = nil, createdAt: String? = nil) {
        self.id = id
        self.reference = reference
        self.type = type
        self.status = status
        self.direction = direction
        self.amount = amount
        self.currency = currency
        self.fee = fee
        self.description = description
        self.sender = sender
        self.receiver = receiver
        self.otherUser = otherUser
        self.display = display
        self.createdAt = createdAt
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = try c.req(.id, Int64.self)
        reference = c.lv(.reference, String.self)
        type = c.lv(.type, String.self)
        status = c.has(.status) ? c.lv(.status, String.self) : "completed"
        direction = c.lv(.direction, String.self)
        amount = c.has(.amount) ? c.lv(.amount, String.self) : "0.00"
        currency = c.has(.currency) ? c.lv(.currency, String.self) : "USD"
        fee = c.has(.fee) ? c.lv(.fee, String.self) : "0.00"
        description = c.lv(.description, String.self)
        sender = c.lv(.sender, TransactionUserDto.self)
        receiver = c.lv(.receiver, TransactionUserDto.self)
        otherUser = c.lv(.otherUser, TransactionUserDto.self)
        display = c.lv(.display, TransactionDisplayDto.self)
        createdAt = c.lv(.createdAt, String.self)
    }
}

struct TransactionsResponse: Codable, Hashable {
    var success: Bool
    var userId: Int64?
    var count: Int?
    var limit: Int?
    var offset: Int?
    var transactions: [TransactionItemDto]
    var error: String?

    enum CodingKeys: String, CodingKey {
        case success
        case userId
        case count
        case limit
        case offset
        case transactions
        case error
    }

    init(success: Bool, userId: Int64? = nil, count: Int? = 0, limit: Int? = 50, offset: Int? = 0, transactions: [TransactionItemDto] = [], error: String? = nil) {
        self.success = success
        self.userId = userId
        self.count = count
        self.limit = limit
        self.offset = offset
        self.transactions = transactions
        self.error = error
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        success = try c.req(.success, Bool.self)
        userId = c.lv(.userId, Int64.self)
        count = c.has(.count) ? c.lv(.count, Int.self) : 0
        limit = c.has(.limit) ? c.lv(.limit, Int.self) : 50
        offset = c.has(.offset) ? c.lv(.offset, Int.self) : 0
        transactions = c.lv(.transactions, [TransactionItemDto].self) ?? []
        error = c.lv(.error, String.self)
    }
}

struct ForgotPinRequestDto: Codable, Hashable {
    var phone: String
    var channel: String

    enum CodingKeys: String, CodingKey {
        case phone
        case channel
    }
}

struct ForgotPinRequestResponse: Codable, Hashable {
    var success: Bool
    var message: String?
    var channel: String?
    var destination: String?
    var userId: Int64?
    var error: String?

    enum CodingKeys: String, CodingKey {
        case success
        case message
        case channel
        case destination
        case userId
        case error
    }

    init(success: Bool = false, message: String? = nil, channel: String? = nil, destination: String? = nil, userId: Int64? = nil, error: String? = nil) {
        self.success = success
        self.message = message
        self.channel = channel
        self.destination = destination
        self.userId = userId
        self.error = error
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        success = c.lv(.success, Bool.self) ?? false
        message = c.lv(.message, String.self)
        channel = c.lv(.channel, String.self)
        destination = c.lv(.destination, String.self)
        userId = c.lv(.userId, Int64.self)
        error = c.lv(.error, String.self)
    }
}

struct ForgotPinVerifyDto: Codable, Hashable {
    var userId: Int64
    var otp: String

    enum CodingKeys: String, CodingKey {
        case userId
        case otp
    }
}

struct ForgotPinVerifyResponse: Codable, Hashable {
    var success: Bool
    var message: String?
    var error: String?

    enum CodingKeys: String, CodingKey {
        case success
        case message
        case error
    }

    init(success: Bool = false, message: String? = nil, error: String? = nil) {
        self.success = success
        self.message = message
        self.error = error
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        success = c.lv(.success, Bool.self) ?? false
        message = c.lv(.message, String.self)
        error = c.lv(.error, String.self)
    }
}

struct ForgotPinResetDto: Codable, Hashable {
    var userId: Int64
    var otp: String
    var newPin: String
    var confirmPin: String

    enum CodingKeys: String, CodingKey {
        case userId
        case otp
        case newPin
        case confirmPin
    }
}

struct ForgotPinResetResponse: Codable, Hashable {
    var success: Bool
    var message: String?
    var error: String?

    enum CodingKeys: String, CodingKey {
        case success
        case message
        case error
    }

    init(success: Bool = false, message: String? = nil, error: String? = nil) {
        self.success = success
        self.message = message
        self.error = error
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        success = c.lv(.success, Bool.self) ?? false
        message = c.lv(.message, String.self)
        error = c.lv(.error, String.self)
    }
}

struct ActivateAgentRequest: Codable, Hashable {
    var plan: String
    var pin: String

    enum CodingKeys: String, CodingKey {
        case plan
        case pin
    }
}

struct ActivateAgentResponse: Codable, Hashable {
    var success: Bool
    var message: String?
    var error: String?

    enum CodingKeys: String, CodingKey {
        case success
        case message
        case error
    }

    init(success: Bool = false, message: String? = nil, error: String? = nil) {
        self.success = success
        self.message = message
        self.error = error
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        success = c.lv(.success, Bool.self) ?? false
        message = c.lv(.message, String.self)
        error = c.lv(.error, String.self)
    }
}
