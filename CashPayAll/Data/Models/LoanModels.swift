import Foundation

// Port de data/model/LoanModels.kt (généré depuis les sources Kotlin, noms de types/propriétés/clés JSON identiques).
// Convention : propriété Kotlin nullable => Optional ; non-null avec valeur par défaut => valeur par défaut appliquée au décodage ;
// non-null sans défaut => requis. Décodage tolérant (Int/Double/String/Bool ambigus) via ModelSupport.

struct LoanDto: Codable, Hashable, Identifiable {
    var id: Int64
    var amount: Double
    var initialAmount: Double
    var principalAmount: Double?
    var totalRepayment: Double?
    var repaidAmount: Double
    var remainingBalance: Double
    var currency: String
    var status: String?
    var startDate: String?
    var endDate: String?
    var isFinished: Bool
    var schedule: [LoanInstallmentDto]
    var installments: [LoanInstallmentDto]
    var repayments: [LoanRepaymentDto]

    enum CodingKeys: String, CodingKey {
        case id
        case amount
        case initialAmount
        case principalAmount
        case totalRepayment
        case repaidAmount
        case remainingBalance
        case currency
        case status
        case startDate
        case endDate
        case isFinished
        case schedule
        case installments
        case repayments
    }

    init(id: Int64 = 0, amount: Double = 0.0, initialAmount: Double = 0.0, principalAmount: Double? = nil, totalRepayment: Double? = nil, repaidAmount: Double = 0.0, remainingBalance: Double = 0.0, currency: String = "USD", status: String? = "APPROVED", startDate: String? = nil, endDate: String? = nil, isFinished: Bool = false, schedule: [LoanInstallmentDto] = [], installments: [LoanInstallmentDto] = [], repayments: [LoanRepaymentDto] = []) {
        self.id = id
        self.amount = amount
        self.initialAmount = initialAmount
        self.principalAmount = principalAmount
        self.totalRepayment = totalRepayment
        self.repaidAmount = repaidAmount
        self.remainingBalance = remainingBalance
        self.currency = currency
        self.status = status
        self.startDate = startDate
        self.endDate = endDate
        self.isFinished = isFinished
        self.schedule = schedule
        self.installments = installments
        self.repayments = repayments
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = c.lv(.id, Int64.self) ?? 0
        amount = c.lv(.amount, Double.self) ?? 0.0
        initialAmount = c.lv(.initialAmount, Double.self) ?? 0.0
        principalAmount = c.lv(.principalAmount, Double.self)
        totalRepayment = c.lv(.totalRepayment, Double.self)
        repaidAmount = c.lv(.repaidAmount, Double.self) ?? 0.0
        remainingBalance = c.lv(.remainingBalance, Double.self) ?? 0.0
        currency = c.lv(.currency, String.self) ?? "USD"
        status = c.has(.status) ? c.lv(.status, String.self) : "APPROVED"
        startDate = c.lv(.startDate, String.self)
        endDate = c.lv(.endDate, String.self)
        isFinished = c.lv(.isFinished, Bool.self) ?? false
        schedule = c.lv(.schedule, [LoanInstallmentDto].self) ?? []
        installments = c.lv(.installments, [LoanInstallmentDto].self) ?? []
        repayments = c.lv(.repayments, [LoanRepaymentDto].self) ?? []
    }
}

struct LoanInstallmentDto: Codable, Hashable, Identifiable {
    var id: Int64
    var number: Int
    var amount: Double
    var status: String?
    var dueDate: String?

    enum CodingKeys: String, CodingKey {
        case id
        case number
        case amount
        case status
        case dueDate
    }

    init(id: Int64 = 0, number: Int = 1, amount: Double = 0.0, status: String? = "PENDING", dueDate: String? = nil) {
        self.id = id
        self.number = number
        self.amount = amount
        self.status = status
        self.dueDate = dueDate
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = c.lv(.id, Int64.self) ?? 0
        number = c.lv(.number, Int.self) ?? 1
        amount = c.lv(.amount, Double.self) ?? 0.0
        status = c.has(.status) ? c.lv(.status, String.self) : "PENDING"
        dueDate = c.lv(.dueDate, String.self)
    }
}

struct LoanRepaymentDto: Codable, Hashable, Identifiable {
    var id: Int64
    var amount: Double
    var date: String?

    enum CodingKeys: String, CodingKey {
        case id
        case amount
        case date
    }

    init(id: Int64 = 0, amount: Double = 0.0, date: String? = nil) {
        self.id = id
        self.amount = amount
        self.date = date
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = c.lv(.id, Int64.self) ?? 0
        amount = c.lv(.amount, Double.self) ?? 0.0
        date = c.lv(.date, String.self)
    }
}

struct LoanOfferDto: Codable, Hashable {
    var eligible: Bool
    var reason: String?
    var interestRate: Double?
    var guaranteeRate: Double?
    var balance: Double
    var currency: String
    var durations: [Int]

    enum CodingKeys: String, CodingKey {
        case eligible
        case reason
        case interestRate
        case guaranteeRate
        case balance
        case currency
        case durations
    }

    init(eligible: Bool = true, reason: String? = nil, interestRate: Double? = 0.0, guaranteeRate: Double? = 0.0, balance: Double = 0.0, currency: String = "USD", durations: [Int] = [1, 3, 6, 12]) {
        self.eligible = eligible
        self.reason = reason
        self.interestRate = interestRate
        self.guaranteeRate = guaranteeRate
        self.balance = balance
        self.currency = currency
        self.durations = durations
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        eligible = c.lv(.eligible, Bool.self) ?? true
        reason = c.lv(.reason, String.self)
        interestRate = c.has(.interestRate) ? c.lv(.interestRate, Double.self) : 0.0
        guaranteeRate = c.has(.guaranteeRate) ? c.lv(.guaranteeRate, Double.self) : 0.0
        balance = c.lv(.balance, Double.self) ?? 0.0
        currency = c.lv(.currency, String.self) ?? "USD"
        durations = c.lv(.durations, [Int].self) ?? [1, 3, 6, 12]
    }
}

struct LoanOfferResponse: Codable, Hashable {
    var success: Bool
    var offer: LoanOfferDto?
    var message: String?
    var error: String?

    enum CodingKeys: String, CodingKey {
        case success
        case offer
        case message
        case error
    }

    init(success: Bool = false, offer: LoanOfferDto? = nil, message: String? = nil, error: String? = nil) {
        self.success = success
        self.offer = offer
        self.message = message
        self.error = error
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        success = c.lv(.success, Bool.self) ?? false
        offer = c.lv(.offer, LoanOfferDto.self)
        message = c.lv(.message, String.self)
        error = c.lv(.error, String.self)
    }
}

struct LoanCurrentResponse: Codable, Hashable {
    var success: Bool
    var loan: LoanDto?
    var message: String?
    var error: String?

    enum CodingKeys: String, CodingKey {
        case success
        case loan
        case message
        case error
    }

    init(success: Bool = false, loan: LoanDto? = nil, message: String? = nil, error: String? = nil) {
        self.success = success
        self.loan = loan
        self.message = message
        self.error = error
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        success = c.lv(.success, Bool.self) ?? false
        loan = c.lv(.loan, LoanDto.self)
        message = c.lv(.message, String.self)
        error = c.lv(.error, String.self)
    }
}

struct LoanHistoryResponse: Codable, Hashable {
    var success: Bool
    var loans: [LoanDto]
    var message: String?
    var error: String?

    enum CodingKeys: String, CodingKey {
        case success
        case loans
        case message
        case error
    }

    init(success: Bool = false, loans: [LoanDto] = [], message: String? = nil, error: String? = nil) {
        self.success = success
        self.loans = loans
        self.message = message
        self.error = error
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        success = c.lv(.success, Bool.self) ?? false
        loans = c.lv(.loans, [LoanDto].self) ?? []
        message = c.lv(.message, String.self)
        error = c.lv(.error, String.self)
    }
}

struct LoanRequest: Codable, Hashable {
    var amount: Double
    var currency: String
    var durationMonths: Int
    var repaymentFrequency: String = "monthly"
    var installmentCount: Int

    enum CodingKeys: String, CodingKey {
        case amount
        case currency
        case durationMonths
        case repaymentFrequency
        case installmentCount
    }
}

struct LoanRequestResponse: Codable, Hashable {
    var success: Bool
    var loan: LoanDto?
    var message: String?
    var error: String?

    enum CodingKeys: String, CodingKey {
        case success
        case loan
        case message
        case error
    }

    init(success: Bool = false, loan: LoanDto? = nil, message: String? = nil, error: String? = nil) {
        self.success = success
        self.loan = loan
        self.message = message
        self.error = error
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        success = c.lv(.success, Bool.self) ?? false
        loan = c.lv(.loan, LoanDto.self)
        message = c.lv(.message, String.self)
        error = c.lv(.error, String.self)
    }
}

struct LoanRepayRequest: Codable, Hashable {
    var loanId: Int64
    var amount: Double

    enum CodingKeys: String, CodingKey {
        case loanId
        case amount
    }
}

struct LoanRepayResponse: Codable, Hashable {
    var success: Bool
    var debtBefore: Double?
    var debtAfter: Double?
    var remainingBalance: Double?
    var message: String?
    var error: String?

    enum CodingKeys: String, CodingKey {
        case success
        case debtBefore
        case debtAfter
        case remainingBalance
        case message
        case error
    }

    init(success: Bool = false, debtBefore: Double? = nil, debtAfter: Double? = nil, remainingBalance: Double? = nil, message: String? = nil, error: String? = nil) {
        self.success = success
        self.debtBefore = debtBefore
        self.debtAfter = debtAfter
        self.remainingBalance = remainingBalance
        self.message = message
        self.error = error
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        success = c.lv(.success, Bool.self) ?? false
        debtBefore = c.lv(.debtBefore, Double.self)
        debtAfter = c.lv(.debtAfter, Double.self)
        remainingBalance = c.lv(.remainingBalance, Double.self)
        message = c.lv(.message, String.self)
        error = c.lv(.error, String.self)
    }
}

struct LoanRepayInstallmentRequest: Codable, Hashable {
    var loanId: Int64
    var installmentId: Int64

    enum CodingKeys: String, CodingKey {
        case loanId
        case installmentId
    }
}

struct LoanRepayInstallmentResponse: Codable, Hashable {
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

struct ClientInfo: Codable, Hashable {
    var userId: String
    var walletId: String
    var fullName: String
    var avatar: String?

    enum CodingKeys: String, CodingKey {
        case userId
        case walletId
        case fullName
        case avatar
    }

    init(userId: String = "", walletId: String = "", fullName: String = "", avatar: String? = nil) {
        self.userId = userId
        self.walletId = walletId
        self.fullName = fullName
        self.avatar = avatar
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        userId = c.lv(.userId, String.self) ?? ""
        walletId = c.lv(.walletId, String.self) ?? ""
        fullName = c.lv(.fullName, String.self) ?? ""
        avatar = c.lv(.avatar, String.self)
    }
}

struct LoanInfo: Codable, Hashable, Identifiable {
    var id: String
    var currency: String
    var remainingBalance: Double

    enum CodingKeys: String, CodingKey {
        case id
        case currency
        case remainingBalance
    }

    init(id: String = "", currency: String = "USD", remainingBalance: Double = 0.0) {
        self.id = id
        self.currency = currency
        self.remainingBalance = remainingBalance
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = c.lv(.id, String.self) ?? ""
        currency = c.lv(.currency, String.self) ?? "USD"
        remainingBalance = c.lv(.remainingBalance, Double.self) ?? 0.0
    }
}

struct AgentRepaymentRequest: Codable, Hashable {
    var action: String
    var operationId: String?
    var clientRef: String?
    var clientWalletId: String?
    var amount: Double?
    var currency: String?
    var pin: String?

    enum CodingKeys: String, CodingKey {
        case action
        case operationId
        case clientRef
        case clientWalletId
        case amount
        case currency
        case pin
    }
}

struct AgentRepaymentResponse: Codable, Hashable {
    var success: Bool
    var operationId: String?
    var step: String?
    var client: ClientInfo?
    var loan: LoanInfo?
    var amount: Double?
    var debtBefore: Double?
    var debtAfter: Double?
    var debtRemaining: Double?
    var reference: String?
    var error: String?

    enum CodingKeys: String, CodingKey {
        case success
        case operationId
        case step
        case client
        case loan
        case amount
        case debtBefore
        case debtAfter
        case debtRemaining
        case reference
        case error
    }

    init(success: Bool = false, operationId: String? = nil, step: String? = nil, client: ClientInfo? = nil, loan: LoanInfo? = nil, amount: Double? = nil, debtBefore: Double? = nil, debtAfter: Double? = nil, debtRemaining: Double? = nil, reference: String? = nil, error: String? = nil) {
        self.success = success
        self.operationId = operationId
        self.step = step
        self.client = client
        self.loan = loan
        self.amount = amount
        self.debtBefore = debtBefore
        self.debtAfter = debtAfter
        self.debtRemaining = debtRemaining
        self.reference = reference
        self.error = error
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        success = c.lv(.success, Bool.self) ?? false
        operationId = c.lv(.operationId, String.self)
        step = c.lv(.step, String.self)
        client = c.lv(.client, ClientInfo.self)
        loan = c.lv(.loan, LoanInfo.self)
        amount = c.lv(.amount, Double.self)
        debtBefore = c.lv(.debtBefore, Double.self)
        debtAfter = c.lv(.debtAfter, Double.self)
        debtRemaining = c.lv(.debtRemaining, Double.self)
        reference = c.lv(.reference, String.self)
        error = c.lv(.error, String.self)
    }
}

// Aliases for compatibility
typealias Loan = LoanDto
typealias Installment = LoanInstallmentDto
typealias Repayment = LoanRepaymentDto
typealias RepayRequest = LoanRepayRequest
typealias RepayInstallmentRequest = LoanRepayInstallmentRequest
