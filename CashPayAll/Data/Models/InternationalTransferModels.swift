import Foundation

// Port de data/model/InternationalTransferModels.kt (généré depuis les sources Kotlin, noms de types/propriétés/clés JSON identiques).
// Convention : propriété Kotlin nullable => Optional ; non-null avec valeur par défaut => valeur par défaut appliquée au décodage ;
// non-null sans défaut => requis. Décodage tolérant (Int/Double/String/Bool ambigus) via ModelSupport.

struct InternationalTransferClaimDto: Codable, Hashable, Identifiable {
    var id: Int64
    var provider: String
    var trackingNumber: String
    var expectedAmount: Double
    var expectedCurrency: String
    var senderCountry: String
    var receiveInCurrency: String
    var status: String
    var userDocumentId: Int64?
    var rejectionReason: String?
    var createdAt: String?
    var updatedAt: String?

    enum CodingKeys: String, CodingKey {
        case id
        case provider
        case trackingNumber
        case expectedAmount
        case expectedCurrency
        case senderCountry
        case receiveInCurrency
        case status
        case userDocumentId
        case rejectionReason
        case createdAt
        case updatedAt
    }

    init(id: Int64, provider: String, trackingNumber: String, expectedAmount: Double, expectedCurrency: String, senderCountry: String, receiveInCurrency: String, status: String, userDocumentId: Int64? = nil, rejectionReason: String? = nil, createdAt: String? = nil, updatedAt: String? = nil) {
        self.id = id
        self.provider = provider
        self.trackingNumber = trackingNumber
        self.expectedAmount = expectedAmount
        self.expectedCurrency = expectedCurrency
        self.senderCountry = senderCountry
        self.receiveInCurrency = receiveInCurrency
        self.status = status
        self.userDocumentId = userDocumentId
        self.rejectionReason = rejectionReason
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = try c.req(.id, Int64.self)
        provider = try c.req(.provider, String.self)
        trackingNumber = try c.req(.trackingNumber, String.self)
        expectedAmount = try c.req(.expectedAmount, Double.self)
        expectedCurrency = try c.req(.expectedCurrency, String.self)
        senderCountry = try c.req(.senderCountry, String.self)
        receiveInCurrency = try c.req(.receiveInCurrency, String.self)
        status = try c.req(.status, String.self)
        userDocumentId = c.lv(.userDocumentId, Int64.self)
        rejectionReason = c.lv(.rejectionReason, String.self)
        createdAt = c.lv(.createdAt, String.self)
        updatedAt = c.lv(.updatedAt, String.self)
    }
}

/// Équivalent de `replaceFirstChar { it.uppercase() }` (Kotlin).
func replaceFirstCharUppercase(_ s: String) -> String {
    guard let f = s.first else { return s }
    return String(f).uppercased() + String(s.dropFirst())
}

extension InternationalTransferClaimDto {
    var providerDisplayName: String {
        switch provider.lowercased().trimmingCharacters(in: .whitespacesAndNewlines) {
        case "western_union", "westernunion", "wu": return "Western Union"
        case "moneygram", "money_gram", "mg": return "MoneyGram"
        case "ria": return "Ria"
        default: return replaceFirstCharUppercase(provider.replacingOccurrences(of: "_", with: " "))
        }
    }

    var statusDisplayName: String {
        switch status.lowercased().trimmingCharacters(in: .whitespacesAndNewlines) {
        case "pending": return "En attente"
        case "processing": return "En cours de traitement"
        case "approved": return "Approuvée"
        case "processing_payment": return "Paiement en cours"
        case "completed": return "Terminée"
        case "rejected": return "Rejetée"
        case "failed": return "Échec"
        default: return replaceFirstCharUppercase(status.replacingOccurrences(of: "_", with: " "))
        }
    }

    var isPendingOrProcessing: Bool {
        ["pending", "processing", "approved", "processing_payment"]
            .contains(status.lowercased().trimmingCharacters(in: .whitespacesAndNewlines))
    }

    var isTerminal: Bool {
        ["completed", "rejected", "failed"]
            .contains(status.lowercased().trimmingCharacters(in: .whitespacesAndNewlines))
    }
}

struct CreateClaimRequest: Codable, Hashable {
    var provider: String
    var trackingNumber: String
    var expectedAmount: Double
    var expectedCurrency: String
    var senderCountry: String
    var receiveInCurrency: String

    enum CodingKeys: String, CodingKey {
        case provider
        case trackingNumber
        case expectedAmount
        case expectedCurrency
        case senderCountry
        case receiveInCurrency
    }
}

struct CreateClaimResponse: Codable, Hashable {
    var success: Bool
    var message: String?
    var claim: InternationalTransferClaimDto?
    var error: String?

    enum CodingKeys: String, CodingKey {
        case success
        case message
        case claim
        case error
    }

    init(success: Bool, message: String? = nil, claim: InternationalTransferClaimDto? = nil, error: String? = nil) {
        self.success = success
        self.message = message
        self.claim = claim
        self.error = error
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        success = try c.req(.success, Bool.self)
        message = c.lv(.message, String.self)
        claim = c.lv(.claim, InternationalTransferClaimDto.self)
        error = c.lv(.error, String.self)
    }
}

struct ClaimsListResponse: Codable, Hashable {
    var success: Bool
    var count: Int?
    var claims: [InternationalTransferClaimDto]
    var error: String?

    enum CodingKeys: String, CodingKey {
        case success
        case count
        case claims
        case error
    }

    init(success: Bool, count: Int? = nil, claims: [InternationalTransferClaimDto] = [], error: String? = nil) {
        self.success = success
        self.count = count
        self.claims = claims
        self.error = error
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        success = try c.req(.success, Bool.self)
        count = c.lv(.count, Int.self)
        claims = c.lv(.claims, [InternationalTransferClaimDto].self) ?? []
        error = c.lv(.error, String.self)
    }
}

struct ClaimDetailResponse: Codable, Hashable {
    var success: Bool
    var claim: InternationalTransferClaimDto?
    var error: String?

    enum CodingKeys: String, CodingKey {
        case success
        case claim
        case error
    }

    init(success: Bool, claim: InternationalTransferClaimDto? = nil, error: String? = nil) {
        self.success = success
        self.claim = claim
        self.error = error
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        success = try c.req(.success, Bool.self)
        claim = c.lv(.claim, InternationalTransferClaimDto.self)
        error = c.lv(.error, String.self)
    }
}
