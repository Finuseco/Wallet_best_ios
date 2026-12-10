import Foundation
import Security

/// Stockage Keychain du jeton de session (remplace le champ `sessionToken` de la table Room auth_session).
final class SessionStore {
    static let shared = SessionStore()

    private let service = "com.aistudio.cashpay.session"
    private let account = "sessionToken"
    private let lock = NSLock()

    private init() {}

    private var baseQuery: [String: Any] {
        [kSecClass as String: kSecClassGenericPassword,
         kSecAttrService as String: service,
         kSecAttrAccount as String: account]
    }

    var token: String? {
        get { readToken() }
        set { if let newValue, !newValue.isEmpty { writeToken(newValue) } else { deleteToken() } }
    }

    private func readToken() -> String? {
        lock.lock(); defer { lock.unlock() }
        var q = baseQuery
        q[kSecReturnData as String] = true
        q[kSecMatchLimit as String] = kSecMatchLimitOne
        var out: AnyObject?
        guard SecItemCopyMatching(q as CFDictionary, &out) == errSecSuccess,
              let data = out as? Data else { return nil }
        return String(data: data, encoding: .utf8)
    }

    private func writeToken(_ value: String) {
        lock.lock(); defer { lock.unlock() }
        let data = Data(value.utf8)
        let status = SecItemUpdate(baseQuery as CFDictionary, [kSecValueData as String: data] as CFDictionary)
        if status == errSecItemNotFound {
            var add = baseQuery
            add[kSecValueData as String] = data
            add[kSecAttrAccessible as String] = kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly
            SecItemAdd(add as CFDictionary, nil)
        }
    }

    private func deleteToken() {
        lock.lock(); defer { lock.unlock() }
        SecItemDelete(baseQuery as CFDictionary)
    }
}
