import Foundation

// Port de data/model/PublicProfileModels.kt (généré depuis les sources Kotlin, noms de types/propriétés/clés JSON identiques).
// Convention : propriété Kotlin nullable => Optional ; non-null avec valeur par défaut => valeur par défaut appliquée au décodage ;
// non-null sans défaut => requis. Décodage tolérant (Int/Double/String/Bool ambigus) via ModelSupport.

struct BitcoinPublicDto: Codable, Hashable {
    var available: Bool
    var address: String?

    enum CodingKeys: String, CodingKey {
        case available
        case address
    }

    init(available: Bool, address: String? = nil) {
        self.available = available
        self.address = address
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        available = try c.req(.available, Bool.self)
        address = c.lv(.address, String.self)
    }
}

struct PublicProfileDto: Codable, Hashable {
    var walletId: String
    var fullName: String
    var role: String?
    var profilePhoto: String?
    var profilePhotoUrl: String?
    var coverPhoto: String?
    var coverPhotoUrl: String?
    var profession: String?
    var activityDescription: String?
    var birthDate: String?
    var nationality: String?
    var language: String?
    var address: String?
    var city: String?
    var province: String?
    var country: String?
    var verificationStatus: String?
    var createdAt: String?
    var bitcoin: BitcoinPublicDto?
    var boutiques: [BoutiqueDto]?

    enum CodingKeys: String, CodingKey {
        case walletId
        case fullName
        case role
        case profilePhoto
        case profilePhotoUrl
        case coverPhoto
        case coverPhotoUrl
        case profession
        case activityDescription
        case birthDate
        case nationality
        case language
        case address
        case city
        case province
        case country
        case verificationStatus
        case createdAt
        case bitcoin
        case boutiques
    }

    init(walletId: String, fullName: String, role: String? = nil, profilePhoto: String? = nil, profilePhotoUrl: String? = nil, coverPhoto: String? = nil, coverPhotoUrl: String? = nil, profession: String? = nil, activityDescription: String? = nil, birthDate: String? = nil, nationality: String? = nil, language: String? = nil, address: String? = nil, city: String? = nil, province: String? = nil, country: String? = nil, verificationStatus: String? = nil, createdAt: String? = nil, bitcoin: BitcoinPublicDto? = nil, boutiques: [BoutiqueDto]? = nil) {
        self.walletId = walletId
        self.fullName = fullName
        self.role = role
        self.profilePhoto = profilePhoto
        self.profilePhotoUrl = profilePhotoUrl
        self.coverPhoto = coverPhoto
        self.coverPhotoUrl = coverPhotoUrl
        self.profession = profession
        self.activityDescription = activityDescription
        self.birthDate = birthDate
        self.nationality = nationality
        self.language = language
        self.address = address
        self.city = city
        self.province = province
        self.country = country
        self.verificationStatus = verificationStatus
        self.createdAt = createdAt
        self.bitcoin = bitcoin
        self.boutiques = boutiques
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        walletId = try c.req(.walletId, String.self)
        fullName = try c.req(.fullName, String.self)
        role = c.lv(.role, String.self)
        profilePhoto = c.lv(.profilePhoto, String.self)
        profilePhotoUrl = c.lv(.profilePhotoUrl, String.self)
        coverPhoto = c.lv(.coverPhoto, String.self)
        coverPhotoUrl = c.lv(.coverPhotoUrl, String.self)
        profession = c.lv(.profession, String.self)
        activityDescription = c.lv(.activityDescription, String.self)
        birthDate = c.lv(.birthDate, String.self)
        nationality = c.lv(.nationality, String.self)
        language = c.lv(.language, String.self)
        address = c.lv(.address, String.self)
        city = c.lv(.city, String.self)
        province = c.lv(.province, String.self)
        country = c.lv(.country, String.self)
        verificationStatus = c.lv(.verificationStatus, String.self)
        createdAt = c.lv(.createdAt, String.self)
        bitcoin = c.lv(.bitcoin, BitcoinPublicDto.self)
        boutiques = c.lv(.boutiques, [BoutiqueDto].self)
    }
}

struct PublicProfileResponse: Codable, Hashable {
    var success: Bool
    var found: Bool
    var profile: PublicProfileDto?
    var error: String?

    enum CodingKeys: String, CodingKey {
        case success
        case found
        case profile
        case error
    }

    init(success: Bool, found: Bool = false, profile: PublicProfileDto? = nil, error: String? = nil) {
        self.success = success
        self.found = found
        self.profile = profile
        self.error = error
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        success = try c.req(.success, Bool.self)
        found = c.lv(.found, Bool.self) ?? false
        profile = c.lv(.profile, PublicProfileDto.self)
        error = c.lv(.error, String.self)
    }
}

struct PhoneContact: Codable, Hashable {
    var name: String
    var phone: String
    var normalizedPhone: String
    var lastNineDigits: String
    var isCashPayUser: Bool
    var publicProfile: PublicProfileDto?

    enum CodingKeys: String, CodingKey {
        case name
        case phone
        case normalizedPhone
        case lastNineDigits
        case isCashPayUser
        case publicProfile
    }

    init(name: String, phone: String, normalizedPhone: String, lastNineDigits: String, isCashPayUser: Bool = false, publicProfile: PublicProfileDto? = nil) {
        self.name = name
        self.phone = phone
        self.normalizedPhone = normalizedPhone
        self.lastNineDigits = lastNineDigits
        self.isCashPayUser = isCashPayUser
        self.publicProfile = publicProfile
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        name = try c.req(.name, String.self)
        phone = try c.req(.phone, String.self)
        normalizedPhone = try c.req(.normalizedPhone, String.self)
        lastNineDigits = try c.req(.lastNineDigits, String.self)
        isCashPayUser = c.lv(.isCashPayUser, Bool.self) ?? false
        publicProfile = c.lv(.publicProfile, PublicProfileDto.self)
    }
}
