import Foundation

// Port de data/local/Entities.kt (entités Room -> structs Codable persistées en JSON par LocalStore).
// Les types Long Kotlin deviennent Int64, Int reste Int, Double reste Double.

struct CountryEntity: Codable, Equatable, Hashable, Identifiable {
    var code: String // @PrimaryKey
    var name: String
    var dialCode: String
    var id: String { code }
}

struct UserProfileEntity: Codable, Equatable, Identifiable {
    var id: Int64 // @PrimaryKey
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
    var notificationsChannel: String?
    var assistantSettings: String?
    var availabilityStatus: String?
    var schedule: String?
    var representative: String?
    var verificationStatus: String?
    var tempPhotoExpiresAt: String?
    var isCryptoActive: Bool?
    var createdAt: String?
    var astroSign: String?
    var astroElement: String?
    var astroLuckyNumber: Int?
    var astroFavorableDay: String?
    var astroFinanceInsight: String?
    var balanceUsd: Double = 0.0
    var balanceCdf: Double = 0.0

    init(
        id: Int64,
        role: String? = nil, status: String? = nil, accountType: String? = nil,
        walletId: String? = nil, language: String? = nil, ussdLanguage: String? = nil,
        fullName: String? = nil, firstName: String? = nil, lastName: String? = nil,
        middleName: String? = nil, gender: String? = nil, maritalStatus: String? = nil,
        birthDate: String? = nil, birthPlace: String? = nil, nationality: String? = nil,
        email: String? = nil, phone: String? = nil, country: String? = nil,
        province: String? = nil, city: String? = nil, address: String? = nil,
        profession: String? = nil, activityDescription: String? = nil,
        incomePerMonth: String? = nil, profilePhoto: String? = nil,
        profilePhotoUrl: String? = nil, coverPhoto: String? = nil,
        coverPhotoUrl: String? = nil, signatureImage: String? = nil,
        googleId: String? = nil, zoomId: String? = nil,
        notificationsChannel: String? = nil, assistantSettings: String? = nil,
        availabilityStatus: String? = nil, schedule: String? = nil,
        representative: String? = nil, verificationStatus: String? = nil,
        tempPhotoExpiresAt: String? = nil, isCryptoActive: Bool? = nil,
        createdAt: String? = nil, astroSign: String? = nil, astroElement: String? = nil,
        astroLuckyNumber: Int? = nil, astroFavorableDay: String? = nil,
        astroFinanceInsight: String? = nil,
        balanceUsd: Double = 0.0, balanceCdf: Double = 0.0
    ) {
        self.id = id; self.role = role; self.status = status; self.accountType = accountType
        self.walletId = walletId; self.language = language; self.ussdLanguage = ussdLanguage
        self.fullName = fullName; self.firstName = firstName; self.lastName = lastName
        self.middleName = middleName; self.gender = gender; self.maritalStatus = maritalStatus
        self.birthDate = birthDate; self.birthPlace = birthPlace; self.nationality = nationality
        self.email = email; self.phone = phone; self.country = country
        self.province = province; self.city = city; self.address = address
        self.profession = profession; self.activityDescription = activityDescription
        self.incomePerMonth = incomePerMonth; self.profilePhoto = profilePhoto
        self.profilePhotoUrl = profilePhotoUrl; self.coverPhoto = coverPhoto
        self.coverPhotoUrl = coverPhotoUrl; self.signatureImage = signatureImage
        self.googleId = googleId; self.zoomId = zoomId
        self.notificationsChannel = notificationsChannel; self.assistantSettings = assistantSettings
        self.availabilityStatus = availabilityStatus; self.schedule = schedule
        self.representative = representative; self.verificationStatus = verificationStatus
        self.tempPhotoExpiresAt = tempPhotoExpiresAt; self.isCryptoActive = isCryptoActive
        self.createdAt = createdAt; self.astroSign = astroSign; self.astroElement = astroElement
        self.astroLuckyNumber = astroLuckyNumber; self.astroFavorableDay = astroFavorableDay
        self.astroFinanceInsight = astroFinanceInsight
        self.balanceUsd = balanceUsd; self.balanceCdf = balanceCdf
    }

    /// Équivalent de `copy(...)` Kotlin : `profile.copy { $0.role = "agent" }`.
    func copy(_ mutate: (inout UserProfileEntity) -> Void) -> UserProfileEntity {
        var c = self; mutate(&c); return c
    }

    // Décodage tolérant : les clés absentes prennent la valeur par défaut Kotlin.
    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = try c.decode(Int64.self, forKey: .id)
        role = try c.decodeIfPresent(String.self, forKey: .role)
        status = try c.decodeIfPresent(String.self, forKey: .status)
        accountType = try c.decodeIfPresent(String.self, forKey: .accountType)
        walletId = try c.decodeIfPresent(String.self, forKey: .walletId)
        language = try c.decodeIfPresent(String.self, forKey: .language)
        ussdLanguage = try c.decodeIfPresent(String.self, forKey: .ussdLanguage)
        fullName = try c.decodeIfPresent(String.self, forKey: .fullName)
        firstName = try c.decodeIfPresent(String.self, forKey: .firstName)
        lastName = try c.decodeIfPresent(String.self, forKey: .lastName)
        middleName = try c.decodeIfPresent(String.self, forKey: .middleName)
        gender = try c.decodeIfPresent(String.self, forKey: .gender)
        maritalStatus = try c.decodeIfPresent(String.self, forKey: .maritalStatus)
        birthDate = try c.decodeIfPresent(String.self, forKey: .birthDate)
        birthPlace = try c.decodeIfPresent(String.self, forKey: .birthPlace)
        nationality = try c.decodeIfPresent(String.self, forKey: .nationality)
        email = try c.decodeIfPresent(String.self, forKey: .email)
        phone = try c.decodeIfPresent(String.self, forKey: .phone)
        country = try c.decodeIfPresent(String.self, forKey: .country)
        province = try c.decodeIfPresent(String.self, forKey: .province)
        city = try c.decodeIfPresent(String.self, forKey: .city)
        address = try c.decodeIfPresent(String.self, forKey: .address)
        profession = try c.decodeIfPresent(String.self, forKey: .profession)
        activityDescription = try c.decodeIfPresent(String.self, forKey: .activityDescription)
        incomePerMonth = try c.decodeIfPresent(String.self, forKey: .incomePerMonth)
        profilePhoto = try c.decodeIfPresent(String.self, forKey: .profilePhoto)
        profilePhotoUrl = try c.decodeIfPresent(String.self, forKey: .profilePhotoUrl)
        coverPhoto = try c.decodeIfPresent(String.self, forKey: .coverPhoto)
        coverPhotoUrl = try c.decodeIfPresent(String.self, forKey: .coverPhotoUrl)
        signatureImage = try c.decodeIfPresent(String.self, forKey: .signatureImage)
        googleId = try c.decodeIfPresent(String.self, forKey: .googleId)
        zoomId = try c.decodeIfPresent(String.self, forKey: .zoomId)
        notificationsChannel = try c.decodeIfPresent(String.self, forKey: .notificationsChannel)
        assistantSettings = try c.decodeIfPresent(String.self, forKey: .assistantSettings)
        availabilityStatus = try c.decodeIfPresent(String.self, forKey: .availabilityStatus)
        schedule = try c.decodeIfPresent(String.self, forKey: .schedule)
        representative = try c.decodeIfPresent(String.self, forKey: .representative)
        verificationStatus = try c.decodeIfPresent(String.self, forKey: .verificationStatus)
        tempPhotoExpiresAt = try c.decodeIfPresent(String.self, forKey: .tempPhotoExpiresAt)
        isCryptoActive = try c.decodeIfPresent(Bool.self, forKey: .isCryptoActive)
        createdAt = try c.decodeIfPresent(String.self, forKey: .createdAt)
        astroSign = try c.decodeIfPresent(String.self, forKey: .astroSign)
        astroElement = try c.decodeIfPresent(String.self, forKey: .astroElement)
        astroLuckyNumber = try c.decodeIfPresent(Int.self, forKey: .astroLuckyNumber)
        astroFavorableDay = try c.decodeIfPresent(String.self, forKey: .astroFavorableDay)
        astroFinanceInsight = try c.decodeIfPresent(String.self, forKey: .astroFinanceInsight)
        balanceUsd = try c.decodeIfPresent(Double.self, forKey: .balanceUsd) ?? 0.0
        balanceCdf = try c.decodeIfPresent(Double.self, forKey: .balanceCdf) ?? 0.0
    }
}

struct SessionEntity: Codable, Equatable {
    var id: Int = 1 // @PrimaryKey
    var userId: Int64
    var walletId: String?
    var phone: String?
    var isAuthenticated: Bool = false
    var biometricEnabled: Bool = false
    /// Stocké dans le Keychain (SessionStore) ; jamais écrit dans le fichier JSON.
    var sessionToken: String? = nil
    /// System.currentTimeMillis()
    var lastLoginTimestamp: Int64 = Int64(Date().timeIntervalSince1970 * 1000)

    func copy(_ mutate: (inout SessionEntity) -> Void) -> SessionEntity {
        var c = self; mutate(&c); return c
    }
}

struct TransactionEntity: Codable, Equatable, Identifiable {
    var id: Int64 = 0 // @PrimaryKey(autoGenerate = true) : 0 => id attribué par LocalStore
    var title: String
    var recipient: String
    var amount: Double
    var currency: String = "USD"
    var type: String = "TR" // "TR", "DP", etc.
    var date: String
    var status: String = "completed"
    var reference: String
    var direction: String = "outgoing" // "incoming" or "outgoing"
    var displayKind: String = "person" // "person" or "service"
    var displayName: String = ""
    var displayAvatar: String? = nil
    var displayIcon: String? = nil
    var fee: Double = 0.0
    var createdAt: String = ""
    var otherUserFullName: String? = nil
    var otherUserProfilePhoto: String? = nil
    var description: String? = nil
    var senderWalletId: String? = nil
    var receiverWalletId: String? = nil

    func copy(_ mutate: (inout TransactionEntity) -> Void) -> TransactionEntity {
        var c = self; mutate(&c); return c
    }
}

struct NotificationEntity: Codable, Equatable, Identifiable {
    var id: Int64 // @PrimaryKey
    var title: String
    var description: String
    var timestamp: String
    var read: Bool
    /// "new_message", "missed_audio_call", "missed_video_call", "meeting_invite", "general",
    /// "game_invite", "pos_sale", "new_follower"
    var type: String
    var link: String? = nil

    func copy(_ mutate: (inout NotificationEntity) -> Void) -> NotificationEntity {
        var c = self; mutate(&c); return c
    }
}
