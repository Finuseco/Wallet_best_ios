import Foundation

// Port de data/model/CardsModels.kt (généré depuis les sources Kotlin, noms de types/propriétés/clés JSON identiques).
// Convention : propriété Kotlin nullable => Optional ; non-null avec valeur par défaut => valeur par défaut appliquée au décodage ;
// non-null sans défaut => requis. Décodage tolérant (Int/Double/String/Bool ambigus) via ModelSupport.

struct CardCatalogDto: Codable, Hashable {
    var brand: String
    var type: String
    var currency: String
    var name: String
    var price: Double
    var fee: Double
    var total: Double
    var available: Bool

    enum CodingKeys: String, CodingKey {
        case brand
        case type
        case currency
        case name
        case price
        case fee
        case total
        case available
    }

    init(brand: String = "", type: String = "", currency: String = "USD", name: String = "", price: Double = 0.0, fee: Double = 0.0, total: Double = 0.0, available: Bool = true) {
        self.brand = brand
        self.type = type
        self.currency = currency
        self.name = name
        self.price = price
        self.fee = fee
        self.total = total
        self.available = available
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        brand = c.lv(.brand, String.self) ?? ""
        type = c.lv(.type, String.self) ?? ""
        currency = c.lv(.currency, String.self) ?? "USD"
        name = c.lv(.name, String.self) ?? ""
        price = c.lv(.price, Double.self) ?? 0.0
        fee = c.lv(.fee, Double.self) ?? 0.0
        total = c.lv(.total, Double.self) ?? 0.0
        available = c.lv(.available, Bool.self) ?? true
    }
}

struct CardCatalogResponse: Codable, Hashable {
    var success: Bool
    var cards: [CardCatalogDto]
    var error: String?

    enum CodingKeys: String, CodingKey {
        case success
        case cards
        case error
    }

    init(success: Bool, cards: [CardCatalogDto] = [], error: String? = nil) {
        self.success = success
        self.cards = cards
        self.error = error
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        success = try c.req(.success, Bool.self)
        cards = c.lv(.cards, [CardCatalogDto].self) ?? []
        error = c.lv(.error, String.self)
    }
}

struct PurchaseCardRequest: Codable, Hashable {
    var brand: String
    var cardType: String
    var currency: String
    var pin: String

    enum CodingKeys: String, CodingKey {
        case brand
        case cardType = "card_type"
        case currency
        case pin
    }
}

struct CardDetailsResponse: Codable, Hashable {
    var success: Bool
    var card: CardInfoDto?
    var pan: String?
    var cvv: String?
    var expiry: String?
    var error: String?

    enum CodingKeys: String, CodingKey {
        case success
        case card
        case pan
        case cvv
        case expiry
        case error
    }

    init(success: Bool, card: CardInfoDto? = nil, pan: String? = nil, cvv: String? = nil, expiry: String? = nil, error: String? = nil) {
        self.success = success
        self.card = card
        self.pan = pan
        self.cvv = cvv
        self.expiry = expiry
        self.error = error
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        success = try c.req(.success, Bool.self)
        card = c.lv(.card, CardInfoDto.self)
        pan = c.lv(.pan, String.self)
        cvv = c.lv(.cvv, String.self)
        expiry = c.lv(.expiry, String.self)
        error = c.lv(.error, String.self)
    }
}

struct FundingConfigRequest: Codable, Hashable {
    var type: String
    var cpkSignature: String?
    var cpkPin: String?

    enum CodingKeys: String, CodingKey {
        case type
        case cpkSignature
        case cpkPin
    }
}

struct CardActionResponse: Codable, Hashable {
    var success: Bool
    var message: String?
    var error: String?
    var card: CardInfoDto?

    enum CodingKeys: String, CodingKey {
        case success
        case message
        case error
        case card
    }

    init(success: Bool, message: String? = nil, error: String? = nil, card: CardInfoDto? = nil) {
        self.success = success
        self.message = message
        self.error = error
        self.card = card
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        success = try c.req(.success, Bool.self)
        message = c.lv(.message, String.self)
        error = c.lv(.error, String.self)
        card = c.lv(.card, CardInfoDto.self)
    }
}
