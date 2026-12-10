import Foundation

// Port de data/model/WithdrawalWorkflowModels.kt (généré depuis les sources Kotlin, noms de types/propriétés/clés JSON identiques).
// Convention : propriété Kotlin nullable => Optional ; non-null avec valeur par défaut => valeur par défaut appliquée au décodage ;
// non-null sans défaut => requis. Décodage tolérant (Int/Double/String/Bool ambigus) via ModelSupport.

struct WithdrawActionRequest: Codable, Hashable {
    var operation: String
    var action: String
    var operationId: String?
    var agentWalletId: String?
    var clientWalletId: String?
    var phone: String?
    var identifier: String?
    var currency: String?
    var amount: Double?
    var pin: String?
    var channel: String?
    var otp: String?

    enum CodingKeys: String, CodingKey {
        case operation
        case action
        case operationId
        case agentWalletId
        case clientWalletId
        case phone
        case identifier
        case currency
        case amount
        case pin
        case channel
        case otp
    }
}

struct WithdrawActionResponse: Codable, Hashable {
    var success: Bool
    var operationId: String?
    var operation: String?
    var step: String?
    var nextStep: String?
    var target: TargetProfile?
    var amount: Double?
    var fee: Double?
    var totalDebit: Double?
    var currency: String?
    var balance: Double?
    var missingAmount: Double?
    var otpChannels: [String]?
    var otpSent: Bool?
    var destination: String?
    var reference: String?
    var commission: Double?
    var error: String?
    var preview: PreviewError?

    enum CodingKeys: String, CodingKey {
        case success
        case operationId
        case operation
        case step
        case nextStep
        case target
        case amount
        case fee
        case totalDebit
        case currency
        case balance
        case missingAmount
        case otpChannels
        case otpSent
        case destination
        case reference
        case commission
        case error
        case preview
    }

    init(success: Bool, operationId: String? = nil, operation: String? = nil, step: String? = nil, nextStep: String? = nil, target: TargetProfile? = nil, amount: Double? = nil, fee: Double? = nil, totalDebit: Double? = nil, currency: String? = nil, balance: Double? = nil, missingAmount: Double? = nil, otpChannels: [String]? = nil, otpSent: Bool? = nil, destination: String? = nil, reference: String? = nil, commission: Double? = nil, error: String? = nil, preview: PreviewError? = nil) {
        self.success = success
        self.operationId = operationId
        self.operation = operation
        self.step = step
        self.nextStep = nextStep
        self.target = target
        self.amount = amount
        self.fee = fee
        self.totalDebit = totalDebit
        self.currency = currency
        self.balance = balance
        self.missingAmount = missingAmount
        self.otpChannels = otpChannels
        self.otpSent = otpSent
        self.destination = destination
        self.reference = reference
        self.commission = commission
        self.error = error
        self.preview = preview
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        success = try c.req(.success, Bool.self)
        operationId = c.lv(.operationId, String.self)
        operation = c.lv(.operation, String.self)
        step = c.lv(.step, String.self)
        nextStep = c.lv(.nextStep, String.self)
        target = c.lv(.target, TargetProfile.self)
        amount = c.lv(.amount, Double.self)
        fee = c.lv(.fee, Double.self)
        totalDebit = c.lv(.totalDebit, Double.self)
        currency = c.lv(.currency, String.self)
        balance = c.lv(.balance, Double.self)
        missingAmount = c.lv(.missingAmount, Double.self)
        otpChannels = c.lv(.otpChannels, [String].self)
        otpSent = c.lv(.otpSent, Bool.self)
        destination = c.lv(.destination, String.self)
        reference = c.lv(.reference, String.self)
        commission = c.lv(.commission, Double.self)
        error = c.lv(.error, String.self)
        preview = c.lv(.preview, PreviewError.self)
    }
}

struct TargetProfile: Codable, Hashable {
    var userId: Int64?
    var walletId: String?
    var phone: String?
    var firstName: String?
    var fullName: String?
    var avatar: String?
    var boutiqueName: String?
    var role: String?
    var status: String?

    enum CodingKeys: String, CodingKey {
        case userId
        case walletId
        case phone
        case firstName
        case fullName
        case avatar
        case boutiqueName
        case role
        case status
    }

    init(userId: Int64? = nil, walletId: String? = nil, phone: String? = nil, firstName: String? = nil, fullName: String? = nil, avatar: String? = nil, boutiqueName: String? = nil, role: String? = nil, status: String? = nil) {
        self.userId = userId
        self.walletId = walletId
        self.phone = phone
        self.firstName = firstName
        self.fullName = fullName
        self.avatar = avatar
        self.boutiqueName = boutiqueName
        self.role = role
        self.status = status
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        userId = c.lv(.userId, Int64.self)
        walletId = c.lv(.walletId, String.self)
        phone = c.lv(.phone, String.self)
        firstName = c.lv(.firstName, String.self)
        fullName = c.lv(.fullName, String.self)
        avatar = c.lv(.avatar, String.self)
        boutiqueName = c.lv(.boutiqueName, String.self)
        role = c.lv(.role, String.self)
        status = c.lv(.status, String.self)
    }
}

struct PreviewError: Codable, Hashable {
    var amount: Double?
    var fee: Double?
    var totalDebit: Double?
    var balance: Double?
    var missingAmount: Double?
    var message: String?

    enum CodingKeys: String, CodingKey {
        case amount
        case fee
        case totalDebit
        case balance
        case missingAmount
        case message
    }

    init(amount: Double? = nil, fee: Double? = nil, totalDebit: Double? = nil, balance: Double? = nil, missingAmount: Double? = nil, message: String? = nil) {
        self.amount = amount
        self.fee = fee
        self.totalDebit = totalDebit
        self.balance = balance
        self.missingAmount = missingAmount
        self.message = message
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        amount = c.lv(.amount, Double.self)
        fee = c.lv(.fee, Double.self)
        totalDebit = c.lv(.totalDebit, Double.self)
        balance = c.lv(.balance, Double.self)
        missingAmount = c.lv(.missingAmount, Double.self)
        message = c.lv(.message, String.self)
    }
}
