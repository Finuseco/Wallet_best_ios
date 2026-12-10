import Foundation

// Port de data/model/ExchangeModels.kt (généré depuis les sources Kotlin, noms de types/propriétés/clés JSON identiques).
// Convention : propriété Kotlin nullable => Optional ; non-null avec valeur par défaut => valeur par défaut appliquée au décodage ;
// non-null sans défaut => requis. Décodage tolérant (Int/Double/String/Bool ambigus) via ModelSupport.

struct ExchangeRequest: Codable, Hashable {
    var amount: Double
    var fromCurrency: String
    var toCurrency: String
    var pin: String

    enum CodingKeys: String, CodingKey {
        case amount
        case fromCurrency
        case toCurrency
        case pin
    }
}

struct ExchangeResponse: Codable, Hashable {
    var success: Bool
    var reference: String?
    var transactionId: Int64?
    var amount: Double?
    var fromCurrency: String?
    var toCurrency: String?
    var rate: Double?
    var toAmount: Double?
    var fee: Double?
    var senderNewBalance: Double?
    var message: String?
    var error: String?

    enum CodingKeys: String, CodingKey {
        case success
        case reference
        case transactionId
        case amount
        case fromCurrency
        case toCurrency
        case rate
        case toAmount
        case fee
        case senderNewBalance
        case message
        case error
    }

    init(success: Bool, reference: String? = nil, transactionId: Int64? = nil, amount: Double? = nil, fromCurrency: String? = nil, toCurrency: String? = nil, rate: Double? = nil, toAmount: Double? = nil, fee: Double? = 0.0, senderNewBalance: Double? = nil, message: String? = nil, error: String? = nil) {
        self.success = success
        self.reference = reference
        self.transactionId = transactionId
        self.amount = amount
        self.fromCurrency = fromCurrency
        self.toCurrency = toCurrency
        self.rate = rate
        self.toAmount = toAmount
        self.fee = fee
        self.senderNewBalance = senderNewBalance
        self.message = message
        self.error = error
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        success = try c.req(.success, Bool.self)
        reference = c.lv(.reference, String.self)
        transactionId = c.lv(.transactionId, Int64.self)
        amount = c.lv(.amount, Double.self)
        fromCurrency = c.lv(.fromCurrency, String.self)
        toCurrency = c.lv(.toCurrency, String.self)
        rate = c.lv(.rate, Double.self)
        toAmount = c.lv(.toAmount, Double.self)
        fee = c.has(.fee) ? c.lv(.fee, Double.self) : 0.0
        senderNewBalance = c.lv(.senderNewBalance, Double.self)
        message = c.lv(.message, String.self)
        error = c.lv(.error, String.self)
    }
}

struct ExchangeRateItemDto: Codable, Hashable {
    var from: String?
    var to: String?
    var rate: Double?
    var pair: String?

    enum CodingKeys: String, CodingKey {
        case from
        case to
        case rate
        case pair
    }

    init(from: String? = nil, to: String? = nil, rate: Double? = nil, pair: String? = nil) {
        self.from = from
        self.to = to
        self.rate = rate
        self.pair = pair
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        from = c.lv(.from, String.self)
        to = c.lv(.to, String.self)
        rate = c.lv(.rate, Double.self)
        pair = c.lv(.pair, String.self)
    }
}

struct ExchangeRatesResponse: Codable, Hashable {
    var success: Bool
    var countryCode: String?
    var nationalCurrency: String?
    var rates: [String: Double]?
    var pairs: [ExchangeRateItemDto]?
    var message: String?
    var error: String?

    enum CodingKeys: String, CodingKey {
        case success
        case countryCode
        case nationalCurrency
        case rates
        case pairs
        case message
        case error
    }

    init(success: Bool = true, countryCode: String? = nil, nationalCurrency: String? = nil, rates: [String: Double]? = nil, pairs: [ExchangeRateItemDto]? = nil, message: String? = nil, error: String? = nil) {
        self.success = success
        self.countryCode = countryCode
        self.nationalCurrency = nationalCurrency
        self.rates = rates
        self.pairs = pairs
        self.message = message
        self.error = error
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        success = c.lv(.success, Bool.self) ?? true
        countryCode = c.lv(.countryCode, String.self)
        nationalCurrency = c.lv(.nationalCurrency, String.self)
        rates = c.lv(.rates, [String: Double].self)
        pairs = c.lv(.pairs, [ExchangeRateItemDto].self)
        message = c.lv(.message, String.self)
        error = c.lv(.error, String.self)
    }
}

struct RealtimeQuoteDto: Codable, Hashable {
    var fromAmount: Double?
    var fromCurrency: String?
    var toAmount: Double?
    var toCurrency: String?
    var rate: Double?
    var quoteId: String?

    enum CodingKeys: String, CodingKey {
        case fromAmount
        case fromCurrency
        case toAmount
        case toCurrency
        case rate
        case quoteId
    }

    init(fromAmount: Double? = nil, fromCurrency: String? = nil, toAmount: Double? = nil, toCurrency: String? = nil, rate: Double? = nil, quoteId: String? = nil) {
        self.fromAmount = fromAmount
        self.fromCurrency = fromCurrency
        self.toAmount = toAmount
        self.toCurrency = toCurrency
        self.rate = rate
        self.quoteId = quoteId
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        fromAmount = c.lv(.fromAmount, Double.self)
        fromCurrency = c.lv(.fromCurrency, String.self)
        toAmount = c.lv(.toAmount, Double.self)
        toCurrency = c.lv(.toCurrency, String.self)
        rate = c.lv(.rate, Double.self)
        quoteId = c.lv(.quoteId, String.self)
    }
}

struct RealtimeQuoteResponse: Codable, Hashable {
    var success: Bool
    var quote: RealtimeQuoteDto?
    var error: String?

    enum CodingKeys: String, CodingKey {
        case success
        case quote
        case error
    }

    init(success: Bool = true, quote: RealtimeQuoteDto? = nil, error: String? = nil) {
        self.success = success
        self.quote = quote
        self.error = error
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        success = c.lv(.success, Bool.self) ?? true
        quote = c.lv(.quote, RealtimeQuoteDto.self)
        error = c.lv(.error, String.self)
    }
}

struct ServerActionRateDbItem: Codable, Hashable {
    var fromCurrency: String?
    var toCurrency: String?
    var rate: Double?

    enum CodingKeys: String, CodingKey {
        case fromCurrency = "from_currency"
        case toCurrency = "to_currency"
        case rate
    }

    init(fromCurrency: String? = nil, toCurrency: String? = nil, rate: Double? = nil) {
        self.fromCurrency = fromCurrency
        self.toCurrency = toCurrency
        self.rate = rate
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        fromCurrency = c.lv(.fromCurrency, String.self)
        toCurrency = c.lv(.toCurrency, String.self)
        rate = c.lv(.rate, Double.self)
    }
}
