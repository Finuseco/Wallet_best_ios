import Foundation

// Port de data/model/AgentModels.kt (généré depuis les sources Kotlin, noms de types/propriétés/clés JSON identiques).
// Convention : propriété Kotlin nullable => Optional ; non-null avec valeur par défaut => valeur par défaut appliquée au décodage ;
// non-null sans défaut => requis. Décodage tolérant (Int/Double/String/Bool ambigus) via ModelSupport.

struct AgentDepositClientDto: Codable, Hashable {
    var userId: Int64?
    var walletId: String?
    var phone: String?
    var firstName: String?
    var fullName: String?
    var role: String?
    var status: String?
    var profilePhotoUrl: String?

    enum CodingKeys: String, CodingKey {
        case userId
        case walletId
        case phone
        case firstName
        case fullName
        case role
        case status
        case profilePhotoUrl
    }

    init(userId: Int64? = nil, walletId: String? = nil, phone: String? = nil, firstName: String? = nil, fullName: String? = nil, role: String? = nil, status: String? = nil, profilePhotoUrl: String? = nil) {
        self.userId = userId
        self.walletId = walletId
        self.phone = phone
        self.firstName = firstName
        self.fullName = fullName
        self.role = role
        self.status = status
        self.profilePhotoUrl = profilePhotoUrl
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        userId = c.lv(.userId, Int64.self)
        walletId = c.lv(.walletId, String.self)
        phone = c.lv(.phone, String.self)
        firstName = c.lv(.firstName, String.self)
        fullName = c.lv(.fullName, String.self)
        role = c.lv(.role, String.self)
        status = c.lv(.status, String.self)
        profilePhotoUrl = c.lv(.profilePhotoUrl, String.self)
    }
}

struct AgentDepositDetailDto: Codable, Hashable {
    var transactionId: JSONValue?
    var clientWalletId: String?
    var clientName: String?
    var depositAmount: Double?
    var depositedAmount: Double?
    var currency: String?
    var agentFee: Double?
    var totalDebitAgent: Double?
    var totalDebited: Double?
    var agentBalanceBefore: Double?
    var agentBalanceAfter: Double?
    var agentRemainingBalance: Double?
    var clientRemainingBalance: Double?
    var completedAt: String?

    enum CodingKeys: String, CodingKey {
        case transactionId
        case clientWalletId
        case clientName
        case depositAmount
        case depositedAmount
        case currency
        case agentFee
        case totalDebitAgent
        case totalDebited
        case agentBalanceBefore
        case agentBalanceAfter
        case agentRemainingBalance
        case clientRemainingBalance
        case completedAt
    }

    init(transactionId: JSONValue? = nil, clientWalletId: String? = nil, clientName: String? = nil, depositAmount: Double? = nil, depositedAmount: Double? = nil, currency: String? = nil, agentFee: Double? = 0.0, totalDebitAgent: Double? = nil, totalDebited: Double? = nil, agentBalanceBefore: Double? = nil, agentBalanceAfter: Double? = nil, agentRemainingBalance: Double? = nil, clientRemainingBalance: Double? = nil, completedAt: String? = nil) {
        self.transactionId = transactionId
        self.clientWalletId = clientWalletId
        self.clientName = clientName
        self.depositAmount = depositAmount
        self.depositedAmount = depositedAmount
        self.currency = currency
        self.agentFee = agentFee
        self.totalDebitAgent = totalDebitAgent
        self.totalDebited = totalDebited
        self.agentBalanceBefore = agentBalanceBefore
        self.agentBalanceAfter = agentBalanceAfter
        self.agentRemainingBalance = agentRemainingBalance
        self.clientRemainingBalance = clientRemainingBalance
        self.completedAt = completedAt
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        transactionId = c.lv(.transactionId, JSONValue.self)
        clientWalletId = c.lv(.clientWalletId, String.self)
        clientName = c.lv(.clientName, String.self)
        depositAmount = c.lv(.depositAmount, Double.self)
        depositedAmount = c.lv(.depositedAmount, Double.self)
        currency = c.lv(.currency, String.self)
        agentFee = c.has(.agentFee) ? c.lv(.agentFee, Double.self) : 0.0
        totalDebitAgent = c.lv(.totalDebitAgent, Double.self)
        totalDebited = c.lv(.totalDebited, Double.self)
        agentBalanceBefore = c.lv(.agentBalanceBefore, Double.self)
        agentBalanceAfter = c.lv(.agentBalanceAfter, Double.self)
        agentRemainingBalance = c.lv(.agentRemainingBalance, Double.self)
        clientRemainingBalance = c.lv(.clientRemainingBalance, Double.self)
        completedAt = c.lv(.completedAt, String.self)
    }
}

struct AgentDepositPreviewDto: Codable, Hashable {
    var amount: Double?
    var fee: Double?
    var totalDebit: Double?
    var balance: Double?
    var missingAmount: Double?
    var currency: String?
    var message: String?

    enum CodingKeys: String, CodingKey {
        case amount
        case fee
        case totalDebit
        case balance
        case missingAmount
        case currency
        case message
    }

    init(amount: Double? = nil, fee: Double? = 0.0, totalDebit: Double? = nil, balance: Double? = nil, missingAmount: Double? = nil, currency: String? = nil, message: String? = nil) {
        self.amount = amount
        self.fee = fee
        self.totalDebit = totalDebit
        self.balance = balance
        self.missingAmount = missingAmount
        self.currency = currency
        self.message = message
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        amount = c.lv(.amount, Double.self)
        fee = c.has(.fee) ? c.lv(.fee, Double.self) : 0.0
        totalDebit = c.lv(.totalDebit, Double.self)
        balance = c.lv(.balance, Double.self)
        missingAmount = c.lv(.missingAmount, Double.self)
        currency = c.lv(.currency, String.self)
        message = c.lv(.message, String.self)
    }
}

struct AgentDepositRequest: Codable, Hashable {
    var step: String
    var clientWalletId: String?
    var phone: String?
    var currency: String?
    var amount: Double?
    var pin: String?
    var clientRef: String?

    enum CodingKeys: String, CodingKey {
        case step
        case clientWalletId
        case phone
        case currency
        case amount
        case pin
        case clientRef
    }
}

struct AgentDepositResponse: Codable, Hashable {
    var success: Bool
    var step: String?
    var nextStep: String?
    var status: String?
    var operation: String?
    var client: AgentDepositClientDto?
    var agentBalances: [String: Double]?
    var deposit: AgentDepositDetailDto?
    var amount: Double?
    var fee: Double?
    var totalDebit: Double?
    var balance: Double?
    var currency: String?
    var reference: String?
    var transactionId: JSONValue?
    var commission: Double?
    var message: String?
    var error: String?
    var preview: AgentDepositPreviewDto?

    enum CodingKeys: String, CodingKey {
        case success
        case step
        case nextStep
        case status
        case operation
        case client
        case agentBalances
        case deposit
        case amount
        case fee
        case totalDebit
        case balance
        case currency
        case reference
        case transactionId
        case commission
        case message
        case error
        case preview
    }

    init(success: Bool = false, step: String? = nil, nextStep: String? = nil, status: String? = nil, operation: String? = nil, client: AgentDepositClientDto? = nil, agentBalances: [String: Double]? = nil, deposit: AgentDepositDetailDto? = nil, amount: Double? = nil, fee: Double? = 0.0, totalDebit: Double? = nil, balance: Double? = nil, currency: String? = nil, reference: String? = nil, transactionId: JSONValue? = nil, commission: Double? = 0.0, message: String? = nil, error: String? = nil, preview: AgentDepositPreviewDto? = nil) {
        self.success = success
        self.step = step
        self.nextStep = nextStep
        self.status = status
        self.operation = operation
        self.client = client
        self.agentBalances = agentBalances
        self.deposit = deposit
        self.amount = amount
        self.fee = fee
        self.totalDebit = totalDebit
        self.balance = balance
        self.currency = currency
        self.reference = reference
        self.transactionId = transactionId
        self.commission = commission
        self.message = message
        self.error = error
        self.preview = preview
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        success = c.lv(.success, Bool.self) ?? false
        step = c.lv(.step, String.self)
        nextStep = c.lv(.nextStep, String.self)
        status = c.lv(.status, String.self)
        operation = c.lv(.operation, String.self)
        client = c.lv(.client, AgentDepositClientDto.self)
        agentBalances = c.lv(.agentBalances, [String: Double].self)
        deposit = c.lv(.deposit, AgentDepositDetailDto.self)
        amount = c.lv(.amount, Double.self)
        fee = c.has(.fee) ? c.lv(.fee, Double.self) : 0.0
        totalDebit = c.lv(.totalDebit, Double.self)
        balance = c.lv(.balance, Double.self)
        currency = c.lv(.currency, String.self)
        reference = c.lv(.reference, String.self)
        transactionId = c.lv(.transactionId, JSONValue.self)
        commission = c.has(.commission) ? c.lv(.commission, Double.self) : 0.0
        message = c.lv(.message, String.self)
        error = c.lv(.error, String.self)
        preview = c.lv(.preview, AgentDepositPreviewDto.self)
    }
}

struct AgentWithdrawRequest: Codable, Hashable {
    var operation: String = "client_withdraw"
    var clientRef: String
    var amount: Double
    var currency: String
    var authMethod: String = "pin"
    var authCode: String
    var agentPin: String?

    enum CodingKeys: String, CodingKey {
        case operation
        case clientRef
        case amount
        case currency
        case authMethod
        case authCode
        case agentPin
    }
}

struct AgentWithdrawResponse: Codable, Hashable {
    var success: Bool
    var message: String?
    var reference: String?
    var transactionId: Int64?
    var fee: Double?
    var totalDebit: Double?
    var commission: Double?
    var error: String?

    enum CodingKeys: String, CodingKey {
        case success
        case message
        case reference
        case transactionId
        case fee
        case totalDebit
        case commission
        case error
    }

    init(success: Bool = false, message: String? = nil, reference: String? = nil, transactionId: Int64? = nil, fee: Double? = 0.0, totalDebit: Double? = 0.0, commission: Double? = 0.0, error: String? = nil) {
        self.success = success
        self.message = message
        self.reference = reference
        self.transactionId = transactionId
        self.fee = fee
        self.totalDebit = totalDebit
        self.commission = commission
        self.error = error
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        success = c.lv(.success, Bool.self) ?? false
        message = c.lv(.message, String.self)
        reference = c.lv(.reference, String.self)
        transactionId = c.lv(.transactionId, Int64.self)
        fee = c.has(.fee) ? c.lv(.fee, Double.self) : 0.0
        totalDebit = c.has(.totalDebit) ? c.lv(.totalDebit, Double.self) : 0.0
        commission = c.has(.commission) ? c.lv(.commission, Double.self) : 0.0
        error = c.lv(.error, String.self)
    }
}

struct AgentLoanRepaymentRequest: Codable, Hashable {
    var clientRef: String
    var currency: String
    var amount: Double
    var pin: String

    enum CodingKeys: String, CodingKey {
        case clientRef
        case currency
        case amount
        case pin
    }
}

struct AgentLoanRepaymentResponse: Codable, Hashable {
    var success: Bool
    var paid: Double?
    var commission: Double?
    var remaining: Double?
    var currency: String?
    var reference: String?
    var message: String?
    var error: String?

    enum CodingKeys: String, CodingKey {
        case success
        case paid
        case commission
        case remaining
        case currency
        case reference
        case message
        case error
    }

    init(success: Bool = false, paid: Double? = 0.0, commission: Double? = 0.0, remaining: Double? = 0.0, currency: String? = "USD", reference: String? = nil, message: String? = nil, error: String? = nil) {
        self.success = success
        self.paid = paid
        self.commission = commission
        self.remaining = remaining
        self.currency = currency
        self.reference = reference
        self.message = message
        self.error = error
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        success = c.lv(.success, Bool.self) ?? false
        paid = c.has(.paid) ? c.lv(.paid, Double.self) : 0.0
        commission = c.has(.commission) ? c.lv(.commission, Double.self) : 0.0
        remaining = c.has(.remaining) ? c.lv(.remaining, Double.self) : 0.0
        currency = c.has(.currency) ? c.lv(.currency, String.self) : "USD"
        reference = c.lv(.reference, String.self)
        message = c.lv(.message, String.self)
        error = c.lv(.error, String.self)
    }
}

struct AgentLoanTargetResponse: Codable, Hashable {
    var success: Bool
    var client: AgentClientInfo?
    var loan: AgentLoanInfo?
    var error: String?

    enum CodingKeys: String, CodingKey {
        case success
        case client
        case loan
        case error
    }

    init(success: Bool = false, client: AgentClientInfo? = nil, loan: AgentLoanInfo? = nil, error: String? = nil) {
        self.success = success
        self.client = client
        self.loan = loan
        self.error = error
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        success = c.lv(.success, Bool.self) ?? false
        client = c.lv(.client, AgentClientInfo.self)
        loan = c.lv(.loan, AgentLoanInfo.self)
        error = c.lv(.error, String.self)
    }
}

struct AgentClientInfo: Codable, Hashable, Identifiable {
    var id: Int64?
    var name: String?
    var phone: String?
    var walletId: String?

    enum CodingKeys: String, CodingKey {
        case id
        case name
        case phone
        case walletId
    }

    init(id: Int64? = nil, name: String? = nil, phone: String? = nil, walletId: String? = nil) {
        self.id = id
        self.name = name
        self.phone = phone
        self.walletId = walletId
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = c.lv(.id, Int64.self)
        name = c.lv(.name, String.self)
        phone = c.lv(.phone, String.self)
        walletId = c.lv(.walletId, String.self)
    }
}

struct AgentLoanInfo: Codable, Hashable, Identifiable {
    var id: Int64?
    var currency: String?
    var remainingBalance: Double?
    var amount: Double?

    enum CodingKeys: String, CodingKey {
        case id
        case currency
        case remainingBalance
        case amount
    }

    init(id: Int64? = nil, currency: String? = "USD", remainingBalance: Double? = 0.0, amount: Double? = 0.0) {
        self.id = id
        self.currency = currency
        self.remainingBalance = remainingBalance
        self.amount = amount
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = c.lv(.id, Int64.self)
        currency = c.has(.currency) ? c.lv(.currency, String.self) : "USD"
        remainingBalance = c.has(.remainingBalance) ? c.lv(.remainingBalance, Double.self) : 0.0
        amount = c.has(.amount) ? c.lv(.amount, Double.self) : 0.0
    }
}

struct AgentCommissionTransferRequest: Codable, Hashable {
    var currency: String
    var amount: Double
    var pin: String

    enum CodingKeys: String, CodingKey {
        case currency
        case amount
        case pin
    }
}

struct AgentCommissionTransferResponse: Codable, Hashable {
    var success: Bool
    var operation: String?
    var reference: String?
    var transactionId: Int64?
    var amount: Double?
    var currency: String?
    var remainingCommission: Double?
    var newMainBalance: Double?
    var message: String?
    var error: String?

    enum CodingKeys: String, CodingKey {
        case success
        case operation
        case reference
        case transactionId
        case amount
        case currency
        case remainingCommission
        case newMainBalance
        case message
        case error
    }

    init(success: Bool = false, operation: String? = nil, reference: String? = nil, transactionId: Int64? = nil, amount: Double? = 0.0, currency: String? = "USD", remainingCommission: Double? = 0.0, newMainBalance: Double? = 0.0, message: String? = nil, error: String? = nil) {
        self.success = success
        self.operation = operation
        self.reference = reference
        self.transactionId = transactionId
        self.amount = amount
        self.currency = currency
        self.remainingCommission = remainingCommission
        self.newMainBalance = newMainBalance
        self.message = message
        self.error = error
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        success = c.lv(.success, Bool.self) ?? false
        operation = c.lv(.operation, String.self)
        reference = c.lv(.reference, String.self)
        transactionId = c.lv(.transactionId, Int64.self)
        amount = c.has(.amount) ? c.lv(.amount, Double.self) : 0.0
        currency = c.has(.currency) ? c.lv(.currency, String.self) : "USD"
        remainingCommission = c.has(.remainingCommission) ? c.lv(.remainingCommission, Double.self) : 0.0
        newMainBalance = c.has(.newMainBalance) ? c.lv(.newMainBalance, Double.self) : 0.0
        message = c.lv(.message, String.self)
        error = c.lv(.error, String.self)
    }
}

struct AgentCommissionsResponse: Codable, Hashable {
    var success: Bool
    var balances: [String: Double]?
    var commissionBalance: [String: Double]?
    var error: String?

    enum CodingKeys: String, CodingKey {
        case success
        case balances
        case commissionBalance
        case error
    }

    init(success: Bool = false, balances: [String: Double]? = nil, commissionBalance: [String: Double]? = nil, error: String? = nil) {
        self.success = success
        self.balances = balances
        self.commissionBalance = commissionBalance
        self.error = error
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        success = c.lv(.success, Bool.self) ?? false
        balances = c.lv(.balances, [String: Double].self)
        commissionBalance = c.lv(.commissionBalance, [String: Double].self)
        error = c.lv(.error, String.self)
    }
}

struct AgentOperationRecord: Codable, Hashable, Identifiable {
    var id: String
    var type: String
    var title: String
    var clientRef: String?
    var amount: Double
    var currency: String
    var commission: Double
    var reference: String?
    var date: String
    var status: String

    enum CodingKeys: String, CodingKey {
        case id
        case type
        case title
        case clientRef
        case amount
        case currency
        case commission
        case reference
        case date
        case status
    }

    init(id: String = UUID().uuidString.lowercased(), type: String, title: String, clientRef: String? = nil, amount: Double, currency: String, commission: Double = 0.0, reference: String? = nil, date: String = "", status: String = "Complété") {
        self.id = id
        self.type = type
        self.title = title
        self.clientRef = clientRef
        self.amount = amount
        self.currency = currency
        self.commission = commission
        self.reference = reference
        self.date = date
        self.status = status
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = c.lv(.id, String.self) ?? UUID().uuidString.lowercased()
        type = try c.req(.type, String.self)
        title = try c.req(.title, String.self)
        clientRef = c.lv(.clientRef, String.self)
        amount = try c.req(.amount, Double.self)
        currency = try c.req(.currency, String.self)
        commission = c.lv(.commission, Double.self) ?? 0.0
        reference = c.lv(.reference, String.self)
        date = c.lv(.date, String.self) ?? ""
        status = c.lv(.status, String.self) ?? "Complété"
    }
}

struct AgentProvinceItem: Codable, Hashable {
    var code: String
    var name: String

    enum CodingKeys: String, CodingKey {
        case code
        case name
    }

    init(code: String, name: String) {
        self.code = code
        self.name = name
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        code = try c.req(.code, String.self)
        name = try c.req(.name, String.self)
    }
}

struct AgentCountryOptionDto: Codable, Hashable {
    var code: String?
    var name: String?
    var dialCode: String?
    var currencyCode: String?

    enum CodingKeys: String, CodingKey {
        case code
        case name
        case dialCode = "dial_code"
        case currencyCode = "currency_code"
    }

    init(code: String? = nil, name: String? = nil, dialCode: String? = nil, currencyCode: String? = nil) {
        self.code = code
        self.name = name
        self.dialCode = dialCode
        self.currencyCode = currencyCode
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        code = c.lv(.code, String.self)
        name = c.lv(.name, String.self)
        dialCode = c.lv(.dialCode, String.self)
        currencyCode = c.lv(.currencyCode, String.self)
    }
}

struct AgentProvinceOptionDto: Codable, Hashable {
    var code: String?
    var name: String?

    enum CodingKeys: String, CodingKey {
        case code
        case name
    }

    init(code: String? = nil, name: String? = nil) {
        self.code = code
        self.name = name
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        code = c.lv(.code, String.self)
        name = c.lv(.name, String.self)
    }
}

struct AgentCustomerOptionsMap: Codable, Hashable {
    var accountType: [JSONValue]?
    var gender: [JSONValue]?
    var maritalStatus: [JSONValue]?
    var language: [JSONValue]?
    var ussdLanguage: [JSONValue]?
    var idType: [JSONValue]?
    var representativeRelation: [JSONValue]?

    enum CodingKeys: String, CodingKey {
        case accountType = "account_type"
        case gender
        case maritalStatus = "marital_status"
        case language
        case ussdLanguage = "ussd_language"
        case idType = "id_type"
        case representativeRelation = "representative_relation"
    }

    init(accountType: [JSONValue]? = [], gender: [JSONValue]? = [], maritalStatus: [JSONValue]? = [], language: [JSONValue]? = [], ussdLanguage: [JSONValue]? = [], idType: [JSONValue]? = [], representativeRelation: [JSONValue]? = []) {
        self.accountType = accountType
        self.gender = gender
        self.maritalStatus = maritalStatus
        self.language = language
        self.ussdLanguage = ussdLanguage
        self.idType = idType
        self.representativeRelation = representativeRelation
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        accountType = c.has(.accountType) ? c.lv(.accountType, [JSONValue].self) : []
        gender = c.has(.gender) ? c.lv(.gender, [JSONValue].self) : []
        maritalStatus = c.has(.maritalStatus) ? c.lv(.maritalStatus, [JSONValue].self) : []
        language = c.has(.language) ? c.lv(.language, [JSONValue].self) : []
        ussdLanguage = c.has(.ussdLanguage) ? c.lv(.ussdLanguage, [JSONValue].self) : []
        idType = c.has(.idType) ? c.lv(.idType, [JSONValue].self) : []
        representativeRelation = c.has(.representativeRelation) ? c.lv(.representativeRelation, [JSONValue].self) : []
    }
}

struct AgentCustomerOptionsResponse: Codable, Hashable {
    var success: Bool?
    var country: AgentCountryOptionDto?
    var provinces: [JSONValue]?
    var accountType: [JSONValue]?
    var options: AgentCustomerOptionsMap?
    var error: String?

    enum CodingKeys: String, CodingKey {
        case success
        case country
        case provinces
        case accountType = "account_type"
        case options
        case error
    }

    init(success: Bool? = true, country: AgentCountryOptionDto? = nil, provinces: [JSONValue]? = [], accountType: [JSONValue]? = nil, options: AgentCustomerOptionsMap? = nil, error: String? = nil) {
        self.success = success
        self.country = country
        self.provinces = provinces
        self.accountType = accountType
        self.options = options
        self.error = error
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        success = c.has(.success) ? c.lv(.success, Bool.self) : true
        country = c.lv(.country, AgentCountryOptionDto.self)
        provinces = c.has(.provinces) ? c.lv(.provinces, [JSONValue].self) : []
        accountType = c.lv(.accountType, [JSONValue].self)
        options = c.lv(.options, AgentCustomerOptionsMap.self)
        error = c.lv(.error, String.self)
    }
}

extension AgentCustomerOptionsResponse {
    func getNormalizedProvinces() -> [AgentProvinceItem] {
        let raw = provinces ?? []
        func nonBlank(_ s: String?) -> Bool {
            guard let s else { return false }
            return !s.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        }
        return raw.compactMap { item -> AgentProvinceItem? in
            switch item {
            case .object(let m):
                func str(_ k: String) -> String? {
                    guard let v = m[k], v != .null else { return nil }
                    return v.stringValue
                }
                let n = str("name") ?? str("label") ?? str("value")
                let c = str("code") ?? str("id") ?? n
                if let n, nonBlank(n) { return AgentProvinceItem(code: c ?? n, name: n) }
                return nil
            case .string(let s):
                return nonBlank(s) ? AgentProvinceItem(code: s, name: s) : nil
            default:
                return nil
            }
        }
    }

    func getAccountTypes() -> [String] {
        func opt(_ v: JSONValue) -> String? {
            let s = v.asOptionString()
            return s.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? nil : s
        }
        let rootList = accountType?.compactMap(opt)
        let mapList = options?.accountType?.compactMap(opt)
        let combined = (rootList ?? mapList ?? []).filter { !$0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
        return combined.isEmpty ? ["national", "diaspora", "business"] : combined
    }
}

struct AgentCustomerRepresentativeDto: Codable, Hashable {
    var name: String
    var contact: String
    var relation: String

    enum CodingKeys: String, CodingKey {
        case name
        case contact
        case relation
    }
}

struct AgentRegisterCustomerRequest: Codable, Hashable {
    var accountType: String = "national"
    var firstName: String
    var lastName: String
    var fullName: String?
    var phone: String
    var province: String
    var country: String?
    var countryCode: String?
    var email: String?
    var middleName: String?
    var gender: String?
    var maritalStatus: String?
    var birthDate: String?
    var birthPlace: String?
    var city: String?
    var address: String?
    var idType: String?
    var idNumber: String?
    var idIssuedDate: String?
    var idExpiryDate: String?
    var profession: String?
    var nationality: String?
    var incomePerMonth: Double?
    var language: String? = "fr"
    var ussdLanguage: String? = "fr"
    var companyName: String?
    var activityDescription: String?
    var profilePhoto: String?
    var idFrontImage: String?
    var idBackImage: String?
    var signatureImage: String?
    var representative: AgentCustomerRepresentativeDto?

    enum CodingKeys: String, CodingKey {
        case accountType = "account_type"
        case firstName = "first_name"
        case lastName = "last_name"
        case fullName = "full_name"
        case phone
        case province
        case country
        case countryCode = "country_code"
        case email
        case middleName = "middle_name"
        case gender
        case maritalStatus = "marital_status"
        case birthDate = "birth_date"
        case birthPlace = "birth_place"
        case city
        case address
        case idType = "id_type"
        case idNumber = "id_number"
        case idIssuedDate = "id_issued_date"
        case idExpiryDate = "id_expiry_date"
        case profession
        case nationality
        case incomePerMonth = "income_per_month"
        case language
        case ussdLanguage = "ussd_language"
        case companyName = "company_name"
        case activityDescription = "activity_description"
        case profilePhoto = "profile_photo"
        case idFrontImage = "id_front_image"
        case idBackImage = "id_back_image"
        case signatureImage = "signature_image"
        case representative
    }
}

struct AgentCreatedCustomerDto: Codable, Hashable, Identifiable {
    var id: Int64?
    var idWallet: String?
    var fullName: String?
    var firstName: String?
    var lastName: String?
    var avatar: String?
    var phone: String?
    var country: String?
    var countryCode: String?
    var province: String?
    var createdAt: String?

    enum CodingKeys: String, CodingKey {
        case id
        case idWallet = "id_wallet"
        case fullName = "full_name"
        case firstName = "first_name"
        case lastName = "last_name"
        case avatar
        case phone
        case country
        case countryCode
        case province
        case createdAt = "created_at"
    }

    init(id: Int64? = nil, idWallet: String? = nil, fullName: String? = nil, firstName: String? = nil, lastName: String? = nil, avatar: String? = nil, phone: String? = nil, country: String? = nil, countryCode: String? = nil, province: String? = nil, createdAt: String? = nil) {
        self.id = id
        self.idWallet = idWallet
        self.fullName = fullName
        self.firstName = firstName
        self.lastName = lastName
        self.avatar = avatar
        self.phone = phone
        self.country = country
        self.countryCode = countryCode
        self.province = province
        self.createdAt = createdAt
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = c.lv(.id, Int64.self)
        idWallet = c.lv(.idWallet, String.self)
        fullName = c.lv(.fullName, String.self)
        firstName = c.lv(.firstName, String.self)
        lastName = c.lv(.lastName, String.self)
        avatar = c.lv(.avatar, String.self)
        phone = c.lv(.phone, String.self)
        country = c.lv(.country, String.self)
        countryCode = c.lv(.countryCode, String.self)
        province = c.lv(.province, String.self)
        createdAt = c.lv(.createdAt, String.self)
    }
}

struct AgentCustomerReferralDto: Codable, Hashable {
    var enabled: Bool?
    var referrerId: Int64?
    var referrerIdWallet: String?
    var status: String?

    enum CodingKeys: String, CodingKey {
        case enabled
        case referrerId = "referrer_id"
        case referrerIdWallet = "referrer_id_wallet"
        case status
    }

    init(enabled: Bool? = true, referrerId: Int64? = nil, referrerIdWallet: String? = nil, status: String? = "Pending Deposit") {
        self.enabled = enabled
        self.referrerId = referrerId
        self.referrerIdWallet = referrerIdWallet
        self.status = status
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        enabled = c.has(.enabled) ? c.lv(.enabled, Bool.self) : true
        referrerId = c.lv(.referrerId, Int64.self)
        referrerIdWallet = c.lv(.referrerIdWallet, String.self)
        status = c.has(.status) ? c.lv(.status, String.self) : "Pending Deposit"
    }
}

struct AgentCustomerCreatedByDto: Codable, Hashable, Identifiable {
    var id: Int64?
    var idWallet: String?
    var fullName: String?

    enum CodingKeys: String, CodingKey {
        case id
        case idWallet = "id_wallet"
        case fullName = "full_name"
    }

    init(id: Int64? = nil, idWallet: String? = nil, fullName: String? = nil) {
        self.id = id
        self.idWallet = idWallet
        self.fullName = fullName
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = c.lv(.id, Int64.self)
        idWallet = c.lv(.idWallet, String.self)
        fullName = c.lv(.fullName, String.self)
    }
}

struct AgentRegisterCustomerResponse: Codable, Hashable {
    var success: Bool
    var code: String?
    var message: String?
    var error: String?
    var customer: AgentCreatedCustomerDto?
    var referral: AgentCustomerReferralDto?
    var createdBy: AgentCustomerCreatedByDto?
    var temporaryPassword: String?
    var tempPassword: String?
    var pin: String?

    enum CodingKeys: String, CodingKey {
        case success
        case code
        case message
        case error
        case customer
        case referral
        case createdBy = "created_by"
        case temporaryPassword = "temporary_password"
        case tempPassword = "temp_password"
        case pin
    }

    init(success: Bool = true, code: String? = nil, message: String? = nil, error: String? = nil, customer: AgentCreatedCustomerDto? = nil, referral: AgentCustomerReferralDto? = nil, createdBy: AgentCustomerCreatedByDto? = nil, temporaryPassword: String? = nil, tempPassword: String? = nil, pin: String? = nil) {
        self.success = success
        self.code = code
        self.message = message
        self.error = error
        self.customer = customer
        self.referral = referral
        self.createdBy = createdBy
        self.temporaryPassword = temporaryPassword
        self.tempPassword = tempPassword
        self.pin = pin
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        success = c.lv(.success, Bool.self) ?? true
        code = c.lv(.code, String.self)
        message = c.lv(.message, String.self)
        error = c.lv(.error, String.self)
        customer = c.lv(.customer, AgentCreatedCustomerDto.self)
        referral = c.lv(.referral, AgentCustomerReferralDto.self)
        createdBy = c.lv(.createdBy, AgentCustomerCreatedByDto.self)
        temporaryPassword = c.lv(.temporaryPassword, String.self)
        tempPassword = c.lv(.tempPassword, String.self)
        pin = c.lv(.pin, String.self)
    }
}

struct AgentCustomerItemDto: Codable, Hashable, Identifiable {
    var id: Int64?
    var idWallet: String?
    var fullName: String?
    var firstName: String?
    var lastName: String?
    var avatar: String?
    var phone: String?
    var country: String?
    var province: String?
    var createdAt: String?
    var referral: AgentCustomerReferralDto?

    enum CodingKeys: String, CodingKey {
        case id
        case idWallet = "id_wallet"
        case fullName = "full_name"
        case firstName = "first_name"
        case lastName = "last_name"
        case avatar
        case phone
        case country
        case province
        case createdAt = "created_at"
        case referral
    }

    init(id: Int64? = nil, idWallet: String? = nil, fullName: String? = nil, firstName: String? = nil, lastName: String? = nil, avatar: String? = nil, phone: String? = nil, country: String? = nil, province: String? = nil, createdAt: String? = nil, referral: AgentCustomerReferralDto? = nil) {
        self.id = id
        self.idWallet = idWallet
        self.fullName = fullName
        self.firstName = firstName
        self.lastName = lastName
        self.avatar = avatar
        self.phone = phone
        self.country = country
        self.province = province
        self.createdAt = createdAt
        self.referral = referral
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = c.lv(.id, Int64.self)
        idWallet = c.lv(.idWallet, String.self)
        fullName = c.lv(.fullName, String.self)
        firstName = c.lv(.firstName, String.self)
        lastName = c.lv(.lastName, String.self)
        avatar = c.lv(.avatar, String.self)
        phone = c.lv(.phone, String.self)
        country = c.lv(.country, String.self)
        province = c.lv(.province, String.self)
        createdAt = c.lv(.createdAt, String.self)
        referral = c.lv(.referral, AgentCustomerReferralDto.self)
    }
}

struct AgentCustomerListResponse: Codable, Hashable {
    var success: Bool
    var count: Int?
    var customers: [AgentCustomerItemDto]
    var error: String?

    enum CodingKeys: String, CodingKey {
        case success
        case count
        case customers
        case error
    }

    init(success: Bool = false, count: Int? = 0, customers: [AgentCustomerItemDto] = [], error: String? = nil) {
        self.success = success
        self.count = count
        self.customers = customers
        self.error = error
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        success = c.lv(.success, Bool.self) ?? false
        count = c.has(.count) ? c.lv(.count, Int.self) : 0
        customers = c.lv(.customers, [AgentCustomerItemDto].self) ?? []
        error = c.lv(.error, String.self)
    }
}
