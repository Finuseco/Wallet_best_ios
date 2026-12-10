import Foundation

// Port de data/model/WithdrawalModels.kt (généré depuis les sources Kotlin, noms de types/propriétés/clés JSON identiques).
// Convention : propriété Kotlin nullable => Optional ; non-null avec valeur par défaut => valeur par défaut appliquée au décodage ;
// non-null sans défaut => requis. Décodage tolérant (Int/Double/String/Bool ambigus) via ModelSupport.

struct WithdrawalPreviewDto: Codable, Hashable {
    var amount: Double
    var currency: String
    var fee: Double
    var total: Double
    var balance: Double
    var sufficient: Bool
    var missing: Double
    var canConfirm: Bool

    enum CodingKeys: String, CodingKey {
        case amount
        case currency
        case fee
        case total
        case balance
        case sufficient
        case missing
        case canConfirm
    }

    init(amount: Double = 0.0, currency: String = "USD", fee: Double = 0.0, total: Double = 0.0, balance: Double = 0.0, sufficient: Bool = false, missing: Double = 0.0, canConfirm: Bool = false) {
        self.amount = amount
        self.currency = currency
        self.fee = fee
        self.total = total
        self.balance = balance
        self.sufficient = sufficient
        self.missing = missing
        self.canConfirm = canConfirm
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        amount = c.lv(.amount, Double.self) ?? 0.0
        currency = c.lv(.currency, String.self) ?? "USD"
        fee = c.lv(.fee, Double.self) ?? 0.0
        total = c.lv(.total, Double.self) ?? 0.0
        balance = c.lv(.balance, Double.self) ?? 0.0
        sufficient = c.lv(.sufficient, Bool.self) ?? false
        missing = c.lv(.missing, Double.self) ?? 0.0
        canConfirm = c.lv(.canConfirm, Bool.self) ?? false
    }
}

struct WithdrawalPreviewResponse: Codable, Hashable {
    var success: Bool
    var preview: WithdrawalPreviewDto?
    var error: String?

    enum CodingKeys: String, CodingKey {
        case success
        case preview
        case error
    }

    init(success: Bool, preview: WithdrawalPreviewDto? = nil, error: String? = nil) {
        self.success = success
        self.preview = preview
        self.error = error
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        success = try c.req(.success, Bool.self)
        preview = c.lv(.preview, WithdrawalPreviewDto.self)
        error = c.lv(.error, String.self)
    }
}

struct WithdrawalConfirmRequest: Codable, Hashable {
    var method: String
    var agent: String
    var amount: Double
    var currency: String
    var pin: String

    enum CodingKeys: String, CodingKey {
        case method
        case agent
        case amount
        case currency
        case pin
    }
}

struct WithdrawalConfirmResponse: Codable, Hashable {
    var success: Bool
    var message: String?
    var error: String?

    enum CodingKeys: String, CodingKey {
        case success
        case message
        case error
    }

    init(success: Bool, message: String? = nil, error: String? = nil) {
        self.success = success
        self.message = message
        self.error = error
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        success = try c.req(.success, Bool.self)
        message = c.lv(.message, String.self)
        error = c.lv(.error, String.self)
    }
}
