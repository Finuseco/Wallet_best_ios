import Foundation

// Port de data/model/DepositModels.kt (généré depuis les sources Kotlin, noms de types/propriétés/clés JSON identiques).
// Convention : propriété Kotlin nullable => Optional ; non-null avec valeur par défaut => valeur par défaut appliquée au décodage ;
// non-null sans défaut => requis. Décodage tolérant (Int/Double/String/Bool ambigus) via ModelSupport.

struct DepositMobileMoneyRequest: Codable, Hashable {
    var method: String = "mobile_money"
    var amount: Double
    var currency: String = "USD"
    var `operator`: String
    var phoneNumber: String
    var countryCode: String = "CD"

    enum CodingKeys: String, CodingKey {
        case method
        case amount
        case currency
        case `operator`
        case phoneNumber
        case countryCode
    }
}

struct DepositMobileMoneyResponse: Codable, Hashable {
    var success: Bool
    var status: String?
    var reference: String?
    var message: String?
    var error: String?

    enum CodingKeys: String, CodingKey {
        case success
        case status
        case reference
        case message
        case error
    }

    init(success: Bool, status: String? = nil, reference: String? = nil, message: String? = nil, error: String? = nil) {
        self.success = success
        self.status = status
        self.reference = reference
        self.message = message
        self.error = error
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        success = try c.req(.success, Bool.self)
        status = c.lv(.status, String.self)
        reference = c.lv(.reference, String.self)
        message = c.lv(.message, String.self)
        error = c.lv(.error, String.self)
    }
}

struct DepositGatewayRequest: Codable, Hashable {
    var amount: Double
    var currency: String = "USD"

    enum CodingKeys: String, CodingKey {
        case amount
        case currency
    }
}

struct DepositGatewayResponse: Codable, Hashable {
    var success: Bool
    var status: String?
    var reference: String?
    var paymentUrl: String?
    var error: String?

    enum CodingKeys: String, CodingKey {
        case success
        case status
        case reference
        case paymentUrl
        case error
    }

    init(success: Bool, status: String? = nil, reference: String? = nil, paymentUrl: String? = nil, error: String? = nil) {
        self.success = success
        self.status = status
        self.reference = reference
        self.paymentUrl = paymentUrl
        self.error = error
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        success = try c.req(.success, Bool.self)
        status = c.lv(.status, String.self)
        reference = c.lv(.reference, String.self)
        paymentUrl = c.lv(.paymentUrl, String.self)
        error = c.lv(.error, String.self)
    }
}

enum MobileMoneyOperator: CaseIterable, Hashable {
    case MPESA, ORANGE_MONEY, AFRIMONEY, AIRTEL_MONEY, MTN_MOMO

    var code: String {
        switch self {
        case .MPESA: return "mpesa"
        case .ORANGE_MONEY: return "orange_money"
        case .AFRIMONEY: return "afrimoney"
        case .AIRTEL_MONEY: return "airtel_money"
        case .MTN_MOMO: return "mtn_momo"
        }
    }

    var displayName: String {
        switch self {
        case .MPESA: return "M-Pesa"
        case .ORANGE_MONEY: return "Orange Money"
        case .AFRIMONEY: return "Afrimoney"
        case .AIRTEL_MONEY: return "Airtel Money"
        case .MTN_MOMO: return "MTN MoMo"
        }
    }

    /// Équivalent de `enum.name` Kotlin.
    var name: String {
        switch self {
        case .MPESA: return "MPESA"
        case .ORANGE_MONEY: return "ORANGE_MONEY"
        case .AFRIMONEY: return "AFRIMONEY"
        case .AIRTEL_MONEY: return "AIRTEL_MONEY"
        case .MTN_MOMO: return "MTN_MOMO"
        }
    }

    static func getOperatorsForCountry(_ countryCode: String?) -> [MobileMoneyOperator] {
        [.MPESA, .ORANGE_MONEY, .AFRIMONEY, .AIRTEL_MONEY, .MTN_MOMO]
    }
}
