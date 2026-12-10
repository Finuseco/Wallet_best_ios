import Foundation

// Documentation : "CashPay All — Biometric Authentication API v1".
// La forme exacte des réponses est "indicative" : tous les champs sont optionnels.

struct BiometricRequest: Codable {
    let action: String            // register | confirm-registration | challenge | verify | revoke
    var credentialId: String?
    var publicKey: String?
    var deviceName: String?
    var signature: String?
}

struct BiometricResponse: Codable {
    var success: Bool?
    var message: String?
    var error: String?
    var challenge: String?        // ATTENTION : nom du champ à confirmer sur le serveur
    var token: String?
}
