import Foundation

// Port de data/remote/CashPayApiService.kt (suite de ApiClient.swift).
//
// Conventions (identiques à celles de ApiClient.swift) :
//  - une méthode async par fonction Retrofit, même nom ;
//  - paramètre @Body  -> argument non étiqueté `_ request` ;
//  - paramètres @Path / @Query -> arguments étiquetés avec le nom Kotlin ;
//  - `Response<T>` -> `T` (levée de ApiError si le corps n'est pas décodable, comme pour les 4xx) ;
//  - `Response<ResponseBody>` -> `(Data, HTTPURLResponse)` via `rawRequest`.
//
// DÉJÀ PORTÉS dans ApiClient.swift (ne pas dupliquer ici) :
//   getCountries, login, sendOtp, verifyOtp, verifyPin, getMe, updateMe
//   (+ `biometric`, route iOS-only /api/v1/auth/biometric).
//
// Note : CashPayApiService.kt ne contient aucun endpoint multipart ; aucun upload n'est donc nécessaire ici.

extension ApiClient {

    // MARK: - Auth (suite)

    func register(_ request: RegisterRequest) async throws -> RegisterResponse {
        try await self.request("POST", "api/v1/auth/register", body: request)
    }

    // MARK: - Wallet / transferts / échange / transactions

    func getWallet(userId: Int64) async throws -> WalletResponse {
        try await self.request("GET", "api/v1/wallet", query: ["userId": String(userId)])
    }

    func getTransfersMeta(userId: Int64) async throws -> TransfersMetaResponse {
        try await self.request("GET", "api/v1/transfers", query: ["userId": String(userId)])
    }

    func transfer(_ request: TransferRequest) async throws -> TransferResponse {
        try await self.request("POST", "api/v1/transfers", body: request)
    }

    func exchange(_ request: ExchangeRequest) async throws -> ExchangeResponse {
        try await self.request("POST", "api/v1/exchange", body: request)
    }

    func getTransactions(userId: Int64, limit: Int? = 50, offset: Int? = 0,
                         from: String? = nil, to: String? = nil,
                         direction: String? = nil) async throws -> TransactionsResponse {
        try await self.request("GET", "api/v1/transactions", query: [
            "userId": String(userId),
            "limit": limit.map { String($0) },
            "offset": offset.map { String($0) },
            "from": from,
            "to": to,
            "direction": direction
        ])
    }

    // MARK: - Notifications

    func getNotifications(limit: Int? = 20) async throws -> NotificationsResponse {
        try await self.request("GET", "api/v1/notifications", query: ["limit": limit.map { String($0) }])
    }

    func markNotificationRead(id: Int64) async throws -> MarkReadResponse {
        try await self.request("POST", "api/v1/notifications/\(id)/read")
    }

    func markAllNotificationsRead() async throws -> MarkReadAllResponse {
        try await self.request("POST", "api/v1/notifications/read-all")
    }

    // MARK: - Cards API

    func getCardCatalog() async throws -> CardCatalogResponse {
        try await self.request("GET", "api/v1/cards/catalog")
    }

    /// `Response<ResponseBody>` côté Android : corps brut (tableau JSON ou objet {cards|data:[...]}).
    func getUserCards() async throws -> (Data, HTTPURLResponse) {
        try await rawRequest("GET", "api/v1/cards")
    }

    func purchaseCard(_ request: PurchaseCardRequest) async throws -> CardActionResponse {
        try await self.request("POST", "api/v1/cards/purchase", body: request)
    }

    func activateCard(id: String) async throws -> CardActionResponse {
        try await self.request("POST", "api/v1/cards/\(id)/activate")
    }

    func freezeCard(id: String) async throws -> CardActionResponse {
        try await self.request("POST", "api/v1/cards/\(id)/freeze")
    }

    func unfreezeCard(id: String) async throws -> CardActionResponse {
        try await self.request("POST", "api/v1/cards/\(id)/unfreeze")
    }

    /// Corps : {"pin": "1234"}
    func changeCardPin(id: String, _ request: [String: String]) async throws -> CardActionResponse {
        try await self.request("POST", "api/v1/cards/\(id)/pin", body: request)
    }

    func terminateCard(id: String) async throws -> CardActionResponse {
        try await self.request("POST", "api/v1/cards/\(id)/terminate")
    }

    func updateCardFunding(id: String, _ request: FundingConfigRequest) async throws -> CardActionResponse {
        try await self.request("POST", "api/v1/cards/\(id)/funding", body: request)
    }

    /// Corps : {"pin": "1234"}
    func revealCardDetails(id: String, _ request: [String: String]) async throws -> CardDetailsResponse {
        try await self.request("POST", "api/v1/cards/\(id)/reveal", body: request)
    }

    // MARK: - Profils publics

    func searchProfileByPhone(phone: String) async throws -> PublicProfileResponse {
        try await self.request("GET", "api/v1/profile/by-phone", query: ["phone": phone])
    }

    func searchProfileByWallet(walletId: String) async throws -> PublicProfileResponse {
        try await self.request("GET", "api/v1/profile/by-wallet", query: ["walletId": walletId])
    }

    /// Paramètre Kotlin `query` envoyé sous la clé `q`.
    func searchProfile(query: String) async throws -> PublicProfileResponse {
        try await self.request("GET", "api/v1/profile/search", query: ["q": query])
    }

    // MARK: - Retraits

    func previewWithdrawal(method: String, amount: Double, currency: String,
                           `operator`: String? = nil) async throws -> WithdrawalPreviewResponse {
        try await self.request("GET", "api/v1/withdrawals", query: [
            "method": method,
            "amount": "\(amount)",
            "currency": currency,
            "operator": `operator`
        ])
    }

    func confirmWithdrawal(_ request: WithdrawalConfirmRequest) async throws -> WithdrawalConfirmResponse {
        try await self.request("POST", "api/v1/withdrawals", body: request)
    }

    // MARK: - Loans API

    func getLoanOffer(currency: String) async throws -> LoanOfferResponse {
        try await self.request("GET", "api/v1/loans/offer", query: ["currency": currency])
    }

    func getLoanCurrent() async throws -> LoanCurrentResponse {
        try await self.request("GET", "api/v1/loans/current")
    }

    func getLoanHistory() async throws -> LoanHistoryResponse {
        try await self.request("GET", "api/v1/loans/history")
    }

    func requestLoan(_ request: LoanRequest) async throws -> LoanRequestResponse {
        try await self.request("POST", "api/v1/loans/request", body: request)
    }

    func repayLoan(_ request: LoanRepayRequest) async throws -> LoanRepayResponse {
        try await self.request("POST", "api/v1/loans/repay", body: request)
    }

    func repayLoanInstallment(_ request: LoanRepayInstallmentRequest) async throws -> LoanRepayInstallmentResponse {
        try await self.request("POST", "api/v1/loans/repay-installment", body: request)
    }

    // MARK: - Forgot PIN & activation agent

    func forgotPinRequest(_ request: ForgotPinRequestDto) async throws -> ForgotPinRequestResponse {
        try await self.request("POST", "api/v1/auth/forgot-pin/request", body: request)
    }

    func forgotPinVerify(_ request: ForgotPinVerifyDto) async throws -> ForgotPinVerifyResponse {
        try await self.request("POST", "api/v1/auth/forgot-pin/verify", body: request)
    }

    func forgotPinReset(_ request: ForgotPinResetDto) async throws -> ForgotPinResetResponse {
        try await self.request("POST", "api/v1/auth/forgot-pin/reset", body: request)
    }

    func activateAgent(_ request: ActivateAgentRequest) async throws -> ActivateAgentResponse {
        try await self.request("POST", "api/v1/agent/activate", body: request)
    }

    // MARK: - Agent

    func agentDeposit(_ request: AgentDepositRequest) async throws -> AgentDepositResponse {
        try await self.request("POST", "api/v1/agent/deposit", body: request)
    }

    func withdrawAction(_ request: WithdrawActionRequest) async throws -> WithdrawActionResponse {
        try await self.request("POST", "api/v1/agent/withdraw", body: request)
    }

    func agentWithdraw(_ request: AgentWithdrawRequest) async throws -> AgentWithdrawResponse {
        try await self.request("POST", "api/v1/agent/withdraw", body: request)
    }

    func getAgentLoanTarget(clientRef: String) async throws -> AgentLoanTargetResponse {
        try await self.request("GET", "api/v1/agent/loan-target", query: ["clientRef": clientRef])
    }

    func agentLoanRepay(_ request: AgentLoanRepaymentRequest) async throws -> AgentLoanRepaymentResponse {
        try await self.request("POST", "api/v1/agent/loan-repay", body: request)
    }

    func getAgentCommissions() async throws -> AgentCommissionsResponse {
        try await self.request("GET", "api/v1/agent/commissions")
    }

    func transferAgentCommission(_ request: AgentCommissionTransferRequest) async throws -> AgentCommissionTransferResponse {
        try await self.request("POST", "api/v1/agent/commissions/transfer", body: request)
    }

    // MARK: - Shopping Agent API

    func getShoppingProducts() async throws -> ShoppingContextResponse {
        try await self.request("GET", "api/v1/shopping/products")
    }

    func publishProduct(_ request: PublishProductRequest) async throws -> ProductResponse {
        try await self.request("POST", "api/v1/shopping/products", body: request)
    }

    func getProduct(productId: String) async throws -> ProductResponse {
        try await self.request("GET", "api/v1/shopping/products/\(productId)")
    }

    func updateProduct(productId: String, _ request: PublishProductRequest) async throws -> ProductResponse {
        try await self.request("PUT", "api/v1/shopping/products/\(productId)", body: request)
    }

    func deleteProduct(productId: String) async throws -> GenericShoppingResponse {
        try await self.request("DELETE", "api/v1/shopping/products/\(productId)")
    }

    func getProductReference(productId: String) async throws -> ProductReferenceResponse {
        try await self.request("GET", "api/v1/shopping/products/\(productId)/reference")
    }

    func getShoppingBoutiques() async throws -> BoutiquesResponse {
        try await self.request("GET", "api/v1/shopping/boutiques")
    }

    func createBoutique(_ request: CreateBoutiqueRequest) async throws -> BoutiqueResponse {
        try await self.request("POST", "api/v1/shopping/boutiques", body: request)
    }

    func getBoutique(boutiqueId: String) async throws -> BoutiqueResponse {
        try await self.request("GET", "api/v1/shopping/boutiques/\(boutiqueId)")
    }

    func updateBoutique(boutiqueId: String, _ request: CreateBoutiqueRequest) async throws -> BoutiqueResponse {
        try await self.request("PUT", "api/v1/shopping/boutiques/\(boutiqueId)", body: request)
    }

    func deleteBoutique(boutiqueId: String) async throws -> GenericShoppingResponse {
        try await self.request("DELETE", "api/v1/shopping/boutiques/\(boutiqueId)")
    }

    // MARK: - Public shopping catalog API

    func getPublicUserProducts(userId: String, storeId: String? = nil) async throws -> PublicCatalogResponse {
        try await self.request("GET", "api/public/shopping/user/\(userId)/products", query: ["storeId": storeId])
    }

    // MARK: - Deposit API (MaxiCash Gateway)

    func depositMobileMoney(_ request: DepositMobileMoneyRequest) async throws -> DepositMobileMoneyResponse {
        try await self.request("POST", "api/v1/deposit", body: request)
    }

    func depositCard(_ request: DepositGatewayRequest) async throws -> DepositGatewayResponse {
        try await self.request("POST", "api/v1/deposit/card", body: request)
    }

    func depositPayPal(_ request: DepositGatewayRequest) async throws -> DepositGatewayResponse {
        try await self.request("POST", "api/v1/deposit/paypal", body: request)
    }

    // MARK: - Rates / exchange rates API

    func getExchangeRates(countryCode: String? = nil) async throws -> ExchangeRatesResponse {
        try await self.request("GET", "api/v1/rates", query: ["countryCode": countryCode])
    }

    // MARK: - Agent customer onboarding

    func getAgentCustomerOptions(country: String? = nil,
                                 countryCode: String? = nil) async throws -> AgentCustomerOptionsResponse {
        try await self.request("GET", "api/v1/agents/customers/options",
                               query: ["country": country, "countryCode": countryCode])
    }

    func registerAgentCustomer(_ request: AgentRegisterCustomerRequest) async throws -> AgentRegisterCustomerResponse {
        try await self.request("POST", "api/v1/agents/customers/register", body: request)
    }

    func getAgentCustomers() async throws -> AgentCustomerListResponse {
        try await self.request("GET", "api/v1/agents/customers")
    }

    // MARK: - International transfer claims (section client)

    func createInternationalClaim(_ request: CreateClaimRequest) async throws -> CreateClaimResponse {
        try await self.request("POST", "api/v1/international-transfer/claims", body: request)
    }

    func getInternationalClaims() async throws -> ClaimsListResponse {
        try await self.request("GET", "api/v1/international-transfer/claims")
    }

    func getInternationalClaimDetail(id: Int64) async throws -> ClaimDetailResponse {
        try await self.request("GET", "api/v1/international-transfer/claims/\(id)")
    }
}
