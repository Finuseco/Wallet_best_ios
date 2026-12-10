import Foundation
import LocalAuthentication
import Security

/// Équivalent iOS de BiometricPrompt + Android Keystore.
/// - La clé privée P-256 est créée dans la Secure Enclave et protégée par Face ID / Touch ID.
/// - Seule la clé publique et la signature d'un défi sont envoyées au serveur.
/// - Aucune donnée biométrique ni PIN n'est transmis.
final class BiometricAuthService {
    static let shared = BiometricAuthService()

    enum BioError: LocalizedError {
        case unavailable, notRegistered, keyFailure(String), server(String)
        var errorDescription: String? {
            switch self {
            case .unavailable: return "Biométrie indisponible sur cet appareil."
            case .notRegistered: return "Aucun appareil biométrique enregistré."
            case .keyFailure(let m): return "Erreur de clé : \(m)"
            case .server(let m): return m
            }
        }
    }

    private let credentialKey = "cashpay.biometric.credentialId"
    private let keyTag = Data("com.aistudio.cashpay.biometric.key".utf8)
    private let api = ApiClient.shared

    var isRegistered: Bool { storedCredentialId != nil }

    private var storedCredentialId: String? {
        get { UserDefaults.standard.string(forKey: credentialKey) }
        set { UserDefaults.standard.set(newValue, forKey: credentialKey) }
    }

    static var isBiometryAvailable: Bool {
        var err: NSError?
        return LAContext().canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &err)
    }

    // MARK: - Enregistrement (session CashPay requise)

    /// register + confirm-registration.
    func registerDevice(deviceName: String = "CashPay iOS") async throws {
        guard Self.isBiometryAvailable else { throw BioError.unavailable }
        deleteKey()
        let credentialId = UUID().uuidString.lowercased()
        let privateKey = try createKey()
        let publicB64 = try exportPublicKeySPKI(privateKey)

        let reg = try await api.biometric(.init(action: "register", credentialId: credentialId,
                                                publicKey: publicB64, deviceName: deviceName))
        try check(reg)
        storedCredentialId = credentialId

        // La confirmation signe le défi associé à l'enregistrement.
        let challenge = try await fetchChallenge(credentialId: credentialId, fallback: reg.challenge)
        let signature = try sign(challenge, reason: "Confirmer l'enregistrement biométrique")
        let conf = try await api.biometric(.init(action: "confirm-registration",
                                                 credentialId: credentialId, signature: signature))
        try check(conf)
    }

    // MARK: - Connexion

    /// challenge -> signature (Face ID / Touch ID) -> verify. Retourne le jeton si renvoyé.
    @discardableResult
    func authenticate() async throws -> String? {
        guard let credentialId = storedCredentialId else { throw BioError.notRegistered }
        let challenge = try await fetchChallenge(credentialId: credentialId, fallback: nil)
        let signature = try sign(challenge, reason: "Se connecter à CashPay All")
        let res = try await api.biometric(.init(action: "verify", credentialId: credentialId, signature: signature))
        try check(res)
        // Le serveur pose le cookie `cashpay-token` (capturé par ApiClient) ; token éventuel dans le corps.
        if let token = res.token, !token.isEmpty { api.sessionToken = token }
        return api.sessionToken
    }

    // MARK: - Révocation

    func revoke() async throws {
        guard let credentialId = storedCredentialId else { throw BioError.notRegistered }
        let res = try await api.biometric(.init(action: "revoke", credentialId: credentialId))
        try check(res)
        deleteKey()
        storedCredentialId = nil
    }

    // MARK: - Helpers réseau

    private func fetchChallenge(credentialId: String, fallback: String?) async throws -> String {
        if let fallback, !fallback.isEmpty { return fallback }
        let res = try await api.biometric(.init(action: "challenge", credentialId: credentialId))
        try check(res)
        guard let c = res.challenge, !c.isEmpty else { throw BioError.server("Défi manquant dans la réponse.") }
        return c
    }

    private func check(_ r: BiometricResponse) throws {
        if r.success == false { throw BioError.server(r.message ?? r.error ?? "Vérification biométrique échouée") }
    }

    // MARK: - Clés (Secure Enclave)

    private func createKey() throws -> SecKey {
        var cfErr: Unmanaged<CFError>?
        guard let access = SecAccessControlCreateWithFlags(
            nil, kSecAttrAccessibleWhenPasscodeSetThisDeviceOnly,
            [.privateKeyUsage, .biometryCurrentSet], &cfErr) else {
            throw BioError.keyFailure(cfErr?.takeRetainedValue().localizedDescription ?? "access control")
        }
        let attrs: [String: Any] = [
            kSecAttrKeyType as String: kSecAttrKeyTypeECSECPrimeRandom,
            kSecAttrKeySizeInBits as String: 256,
            kSecAttrTokenID as String: kSecAttrTokenIDSecureEnclave,
            kSecPrivateKeyAttrs as String: [
                kSecAttrIsPermanent as String: true,
                kSecAttrApplicationTag as String: keyTag,
                kSecAttrAccessControl as String: access
            ]
        ]
        guard let key = SecKeyCreateRandomKey(attrs as CFDictionary, &cfErr) else {
            throw BioError.keyFailure(cfErr?.takeRetainedValue().localizedDescription ?? "création")
        }
        return key
    }

    private func loadKey(reason: String) throws -> SecKey {
        let ctx = LAContext()
        ctx.localizedReason = reason
        let query: [String: Any] = [
            kSecClass as String: kSecClassKey,
            kSecAttrApplicationTag as String: keyTag,
            kSecAttrKeyType as String: kSecAttrKeyTypeECSECPrimeRandom,
            kSecReturnRef as String: true,
            kSecUseAuthenticationContext as String: ctx
        ]
        var item: CFTypeRef?
        let status = SecItemCopyMatching(query as CFDictionary, &item)
        guard status == errSecSuccess, let key = item else {
            throw BioError.keyFailure("clé introuvable (\(status)) — ré-enregistrez l'appareil")
        }
        return (key as! SecKey)
    }

    private func deleteKey() {
        SecItemDelete([kSecClass as String: kSecClassKey,
                       kSecAttrApplicationTag as String: keyTag] as CFDictionary)
    }

    /// Clé publique au format SPKI/DER en base64 (lisible par Node `crypto.createPublicKey`).
    private func exportPublicKeySPKI(_ privateKey: SecKey) throws -> String {
        guard let pub = SecKeyCopyPublicKey(privateKey),
              let raw = SecKeyCopyExternalRepresentation(pub, nil) as Data? else {
            throw BioError.keyFailure("export clé publique")
        }
        // En-tête ASN.1 SubjectPublicKeyInfo pour EC P-256 (prime256v1).
        let header: [UInt8] = [0x30, 0x59, 0x30, 0x13, 0x06, 0x07, 0x2A, 0x86, 0x48, 0xCE, 0x3D, 0x02, 0x01,
                               0x06, 0x08, 0x2A, 0x86, 0x48, 0xCE, 0x3D, 0x03, 0x01, 0x07, 0x03, 0x42, 0x00]
        return (Data(header) + raw).base64EncodedString()
    }

    /// ECDSA P-256 / SHA-256, signature DER en base64, sur les octets UTF-8 du défi.
    /// Le prompt Face ID / Touch ID s'affiche ici.
    private func sign(_ challenge: String, reason: String) throws -> String {
        let key = try loadKey(reason: reason)
        var cfErr: Unmanaged<CFError>?
        guard let sig = SecKeyCreateSignature(key, .ecdsaSignatureMessageX962SHA256,
                                              Data(challenge.utf8) as CFData, &cfErr) as Data? else {
            throw BioError.keyFailure(cfErr?.takeRetainedValue().localizedDescription ?? "signature")
        }
        return sig.base64EncodedString()
    }
}
