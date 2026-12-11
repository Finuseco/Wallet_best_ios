import Foundation

/// Port de ApiClient.kt + CashPayApiService.kt (endpoints d'authentification).
/// Mêmes en-têtes que l'app Android : Cookie, cashpay-token et Authorization Bearer.
final class ApiClient {
    static let shared = ApiClient()

    let baseURL = URL(string: "https://app.cashpay-all.com/")!
    let session: URLSession
    let encoder = JSONEncoder()
    let decoder = JSONDecoder()

    var sessionToken: String?
    var tokenProvider: (() -> String?)?

    enum ApiError: LocalizedError {
        case http(Int, String?)
        case invalidResponse
        var errorDescription: String? {
            switch self {
            case .http(let code, let msg): return msg ?? "Erreur serveur (\(code))"
            case .invalidResponse: return "Réponse invalide du serveur"
            }
        }
    }

    private init() {
        let cfg = URLSessionConfiguration.default
        cfg.timeoutIntervalForRequest = 30
        cfg.httpCookieStorage = HTTPCookieStorage.shared
        session = URLSession(configuration: cfg)
    }

    // MARK: - Core

    func request<T: Decodable>(_ method: String, _ path: String,
                                       query: [String: String?] = [:],
                                       body: (any Encodable)? = nil) async throws -> T {
        var comps = URLComponents(url: baseURL.appendingPathComponent(path), resolvingAgainstBaseURL: false)!
        let items = query.compactMap { k, v in v.map { URLQueryItem(name: k, value: $0) } }
        if !items.isEmpty { comps.queryItems = items }

        var req = URLRequest(url: comps.url!)
        req.httpMethod = method
        req.setValue("application/json", forHTTPHeaderField: "Accept")
        req.setValue("CashPay-iOS/2.1", forHTTPHeaderField: "User-Agent")

        if let token = sessionToken ?? tokenProvider?() , !token.isEmpty {
            if sessionToken == nil { sessionToken = token }
            req.setValue("cashpay-token=\(token); token=\(token)", forHTTPHeaderField: "Cookie")
            req.setValue(token, forHTTPHeaderField: "cashpay-token")
            req.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }
        if let body {
            req.setValue("application/json", forHTTPHeaderField: "Content-Type")
            req.httpBody = try encoder.encode(AnyEncodable(body))
        }

        let (data, response) = try await session.data(for: req)
        guard let http = response as? HTTPURLResponse else { throw ApiError.invalidResponse }
        captureToken(from: http)

        // Comme Retrofit côté Android, on tente de décoder même les 4xx (corps {success:false,error}).
        if let decoded = try? decoder.decode(T.self, from: data) { return decoded }
        let msg = (try? JSONSerialization.jsonObject(with: data) as? [String: Any])?["error"] as? String
        throw ApiError.http(http.statusCode, msg)
    }

    func captureToken(from response: HTTPURLResponse) {
        let setCookie = response.value(forHTTPHeaderField: "Set-Cookie") ?? ""
        guard !setCookie.isEmpty else { return }
        if let r = setCookie.range(of: "cashpay-token=") {
            let value = setCookie[r.upperBound...].split(separator: ";").first.map(String.init) ?? ""
            if !value.isEmpty { sessionToken = value }
        }
    }

    /// En-têtes d'authentification (Cookie, cashpay-token, Bearer) pour les requêtes brutes / multipart.
    func authHeaders() -> [String: String] {
        var h = ["Accept": "application/json", "User-Agent": "CashPay-iOS/2.1"]
        if let token = sessionToken ?? tokenProvider?(), !token.isEmpty {
            if sessionToken == nil { sessionToken = token }
            h["Cookie"] = "cashpay-token=\(token); token=\(token)"
            h["cashpay-token"] = token
            h["Authorization"] = "Bearer \(token)"
        }
        return h
    }

    /// Requête brute (corps JSON optionnel) renvoyant les données telles quelles (équivalent de Response<ResponseBody>).
    func rawRequest(_ method: String, _ path: String, query: [String: String?] = [:],
                    body: (any Encodable)? = nil) async throws -> (Data, HTTPURLResponse) {
        var comps = URLComponents(url: baseURL.appendingPathComponent(path), resolvingAgainstBaseURL: false)!
        let items = query.compactMap { k, v in v.map { URLQueryItem(name: k, value: $0) } }
        if !items.isEmpty { comps.queryItems = items }
        var req = URLRequest(url: comps.url!)
        req.httpMethod = method
        authHeaders().forEach { req.setValue($1, forHTTPHeaderField: $0) }
        if let body {
            req.setValue("application/json", forHTTPHeaderField: "Content-Type")
            req.httpBody = try encoder.encode(AnyEncodable(body))
        }
        let (data, response) = try await session.data(for: req)
        guard let http = response as? HTTPURLResponse else { throw ApiError.invalidResponse }
        captureToken(from: http)
        return (data, http)
    }

    // MARK: - Auth endpoints

    func getCountries() async throws -> CountriesResponse { try await request("GET", "api/v1/countries") }
    func login(_ r: LoginRequest) async throws -> LoginResponse { try await request("POST", "api/v1/auth/login", body: r) }
    func googleLogin(_ r: GoogleLoginRequest) async throws -> LoginResponse { try await request("POST", "api/v1/auth/google", body: r) }
    func sendOtp(_ r: SendOtpRequest) async throws -> SendOtpResponse { try await request("POST", "api/v1/auth/otp/send", body: r) }
    func verifyOtp(_ r: VerifyOtpRequest) async throws -> VerifyOtpResponse { try await request("POST", "api/v1/auth/otp/verify", body: r) }
    func verifyPin(_ r: VerifyPinRequest) async throws -> VerifyPinResponse { try await request("POST", "api/v1/auth/pin/verify", body: r) }
    func getMe(phone: String) async throws -> MeResponse { try await request("GET", "api/v1/auth/me", query: ["phone": phone]) }
    /// Route unique /api/v1/auth/biometric : l'opération dépend du champ `action`.
    func biometric(_ r: BiometricRequest) async throws -> BiometricResponse {
        try await request("POST", "api/v1/auth/biometric", body: r)
    }

    func updateMe(phone: String, _ r: UpdateProfileRequest) async throws -> MeResponse {
        try await request("PATCH", "api/v1/auth/me", query: ["phone": phone], body: r)
    }
}

struct AnyEncodable: Encodable {
    let value: any Encodable
    init(_ value: any Encodable) { self.value = value }
    func encode(to encoder: Encoder) throws { try value.encode(to: encoder) }
}
