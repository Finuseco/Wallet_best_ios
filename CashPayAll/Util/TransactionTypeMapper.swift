import Foundation

/// Port de util/TransactionTypeMapper.kt.
/// `icon` (ImageVector Material) devient un nom de SF Symbol (`Image(systemName: info.icon)`).
struct TransactionTypeInfo {
    let code: String
    let translationKey: String
    let nameFr: String
    let shortName: String
    let description: String
    let nature: String // "P2P", "AGENT", "SERVICE", "LOAN", "B2B", "SECURITY", "INVESTMENT"
    let icon: String   // nom SF Symbol
    let isPersonToPerson: Bool
}

enum TransactionTypeMapper {

    // Correspondance icônes Material -> SF Symbols :
    // SwapHoriz -> arrow.left.arrow.right, CurrencyExchange -> arrow.triangle.2.circlepath, Storefront -> storefront,
    // AccountBalance -> building.columns, LocalAtm -> banknote, ReceiptLong -> doc.text, Lock -> lock.fill,
    // ConfirmationNumber -> ticket, Campaign -> megaphone, ShoppingBag -> bag, Shield -> shield,
    // Payments -> creditcard, Sms -> message, Chat -> bubble.left.and.bubble.right, Savings -> banknote.fill,
    // MonetizationOn -> dollarsign.circle, AccountBalanceWallet -> wallet.pass
    static let MAPPINGS: [String: TransactionTypeInfo] = [
        "TR": TransactionTypeInfo(
            code: "TR", translationKey: "transaction.transfer", nameFr: "Transfert", shortName: "Transfert",
            description: "Transfert d'argent entre utilisateurs CashPay", nature: "P2P",
            icon: "arrow.left.arrow.right", isPersonToPerson: true),
        "EXCHANGE": TransactionTypeInfo(
            code: "EXCHANGE", translationKey: "transaction.currency_exchange", nameFr: "Échange de devises",
            shortName: "Change", description: "Conversion d'une devise vers une autre", nature: "SERVICE",
            icon: "arrow.triangle.2.circlepath", isPersonToPerson: false),
        "DP_AGENT": TransactionTypeInfo(
            code: "DP_AGENT", translationKey: "transaction.agent_deposit", nameFr: "Dépôt via agent",
            shortName: "Dépôt", description: "Dépôt d'argent effectué via un agent CashPay", nature: "AGENT",
            icon: "storefront", isPersonToPerson: false),
        "DP": TransactionTypeInfo(
            code: "DP", translationKey: "transaction.agent_deposit", nameFr: "Dépôt via agent",
            shortName: "Dépôt", description: "Dépôt d'argent effectué auprès d'un agent ou point CashPay",
            nature: "AGENT", icon: "storefront", isPersonToPerson: false),
        "LR_AGENT": TransactionTypeInfo(
            code: "LR_AGENT", translationKey: "transaction.loan_repayment_agent",
            nameFr: "Remboursement de prêt via agent", shortName: "Remboursement de prêt",
            description: "Remboursement d'un prêt effectué par l'intermédiaire d'un agent", nature: "LOAN",
            icon: "building.columns", isPersonToPerson: false),
        "LR": TransactionTypeInfo(
            code: "LR", translationKey: "transaction.loan_repayment", nameFr: "Remboursement de prêt",
            shortName: "Remboursement", description: "Remboursement d'un prêt ou d'une échéance de prêt",
            nature: "LOAN", icon: "building.columns", isPersonToPerson: false),
        "WD": TransactionTypeInfo(
            code: "WD", translationKey: "transaction.cash_withdrawal", nameFr: "Retrait", shortName: "Retrait",
            description: "Retrait d'argent CashPay, notamment auprès d'un agent", nature: "AGENT",
            icon: "banknote", isPersonToPerson: false),
        "WD_AGENT": TransactionTypeInfo(
            code: "WD_AGENT", translationKey: "transaction.agent_withdrawal", nameFr: "Retrait via agent",
            shortName: "Retrait", description: "Retrait effectué avec intervention d'un agent CashPay",
            nature: "AGENT", icon: "banknote", isPersonToPerson: false),
        "FE": TransactionTypeInfo(
            code: "FE", translationKey: "transaction.fee", nameFr: "Frais de service", shortName: "Frais",
            description: "Frais facturés pour l'utilisation d'un service CashPay", nature: "SERVICE",
            icon: "doc.text", isPersonToPerson: false),
        "HSM_LOCK": TransactionTypeInfo(
            code: "HSM_LOCK", translationKey: "transaction.hsm_lock", nameFr: "Mise en coffre sécurisé",
            shortName: "Coffre sécurisé",
            description: "Opération de sécurisation ou de mise en coffre d'une clé/support matériel",
            nature: "SECURITY", icon: "lock.fill", isPersonToPerson: false),
        "AGENT_SUB": TransactionTypeInfo(
            code: "AGENT_SUB", translationKey: "transaction.agent_subscription", nameFr: "Abonnement agent",
            shortName: "Abonnement", description: "Souscription ou régularisation d'un abonnement agent",
            nature: "SERVICE", icon: "storefront", isPersonToPerson: false),
        "TICKET_BUY": TransactionTypeInfo(
            code: "TICKET_BUY", translationKey: "transaction.ticket_purchase", nameFr: "Achat de billet",
            shortName: "Billet", description: "Achat d'un ou plusieurs billets pour un événement",
            nature: "SERVICE", icon: "ticket", isPersonToPerson: false),
        "MKTG_FEE": TransactionTypeInfo(
            code: "MKTG_FEE", translationKey: "transaction.marketing_fee", nameFr: "Frais marketing",
            shortName: "Frais marketing",
            description: "Paiement associé à une campagne ou à une opération marketing", nature: "SERVICE",
            icon: "megaphone", isPersonToPerson: false),
        "POS_SALE": TransactionTypeInfo(
            code: "POS_SALE", translationKey: "transaction.pos_purchase", nameFr: "Achat marchand",
            shortName: "Achat", description: "Paiement d'un achat effectué auprès d'un marchand / boutique",
            nature: "SERVICE", icon: "bag", isPersonToPerson: false),
        "RW": TransactionTypeInfo(
            code: "RW", translationKey: "transaction.fund_recovery", nameFr: "Récupération de fonds",
            shortName: "Récupération",
            description: "Récupération de fonds à partir d'un mécanisme de sécurité / coffre",
            nature: "SECURITY", icon: "shield", isPersonToPerson: false),
        "LP": TransactionTypeInfo(
            code: "LP", translationKey: "transaction.loan_disbursement", nameFr: "Décaissement de prêt",
            shortName: "Décaissement", description: "Versement des fonds correspondant à un prêt approuvé",
            nature: "LOAN", icon: "creditcard", isPersonToPerson: false),
        "B2B_SMS": TransactionTypeInfo(
            code: "B2B_SMS", translationKey: "transaction.sms_service_purchase",
            nameFr: "Achat de services SMS", shortName: "Service SMS",
            description: "Achat de crédits ou services SMS pour un compte B2B", nature: "B2B",
            icon: "message", isPersonToPerson: false),
        "B2B_WHATSAPP": TransactionTypeInfo(
            code: "B2B_WHATSAPP", translationKey: "transaction.whatsapp_service_purchase",
            nameFr: "Achat de services WhatsApp", shortName: "Service WhatsApp",
            description: "Achat de services WhatsApp pour un compte B2B", nature: "B2B",
            icon: "bubble.left.and.bubble.right", isPersonToPerson: false),
        "DAT_SUBMIT": TransactionTypeInfo(
            code: "DAT_SUBMIT", translationKey: "transaction.term_deposit_subscription",
            nameFr: "Souscription à un dépôt à terme", shortName: "Dépôt à terme",
            description: "Souscription à un placement sous forme de dépôt à terme", nature: "INVESTMENT",
            icon: "banknote.fill", isPersonToPerson: false),
        "MLM_COMM_CLAIM": TransactionTypeInfo(
            code: "MLM_COMM_CLAIM", translationKey: "transaction.mlm_commission_claim",
            nameFr: "Réclamation de commission MLM", shortName: "Commission MLM",
            description: "Récupération ou bascule d'une commission provenant du système MLM",
            nature: "SERVICE", icon: "dollarsign.circle", isPersonToPerson: false)
    ]

    static func getTypeInfo(_ typeCode: String) -> TransactionTypeInfo {
        if let info = MAPPINGS[typeCode.uppercased()] { return info }
        return TransactionTypeInfo(
            code: typeCode, translationKey: "transaction.generic", nameFr: typeCode, shortName: typeCode,
            description: "Opération CashPay (\(typeCode))", nature: "SERVICE",
            icon: "wallet.pass", isPersonToPerson: false)
    }

    static func getDisplayTitle(_ typeCode: String, _ direction: String) -> String {
        let info = getTypeInfo(typeCode)
        let isIncoming = direction.lowercased() == "incoming"
        switch info.code {
        case "TR": return isIncoming ? "Transfert reçu" : "Transfert envoyé"
        case "DP_AGENT", "DP": return isIncoming ? "Dépôt reçu via agent" : "Dépôt via agent"
        case "WD", "WD_AGENT": return isIncoming ? "Retrait annulé" : "Retrait auprès d'un agent"
        case "LR", "LR_AGENT": return "Remboursement de prêt"
        case "LP": return "Décaissement de prêt"
        default: return info.nameFr
        }
    }
}
