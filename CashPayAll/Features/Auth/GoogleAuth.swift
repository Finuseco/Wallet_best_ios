import SwiftUI
import UIKit
#if canImport(GoogleSignIn)
import GoogleSignIn
#endif

/// Connexion Google : récupère un jeton d'identité que le serveur vérifie (api/v1/auth/google).
/// L'identifiant client iOS est lu dans Info.plist (GIDClientID, réglage GOOGLE_IOS_CLIENT_ID de project.yml).
enum GoogleAuth {
    struct GoogleError: LocalizedError { var errorDescription: String? }

    static var isConfigured: Bool {
        let id = (Bundle.main.object(forInfoDictionaryKey: "GIDClientID") as? String) ?? ""
        return !id.isEmpty && !id.hasPrefix("$(")
    }

    @MainActor
    static func idToken() async throws -> String {
        #if canImport(GoogleSignIn)
        guard let root = topViewController() else { throw GoogleError(errorDescription: "Écran introuvable.") }
        let result = try await GIDSignIn.sharedInstance.signIn(withPresenting: root)
        guard let token = result.user.idToken?.tokenString else {
            throw GoogleError(errorDescription: "Google n'a pas renvoyé de jeton.")
        }
        return token
        #else
        throw GoogleError(errorDescription: "Connexion Google indisponible.")
        #endif
    }

    @MainActor
    private static func topViewController() -> UIViewController? {
        let scene = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first
        var top = scene?.windows.first(where: { $0.isKeyWindow })?.rootViewController
        while let presented = top?.presentedViewController { top = presented }
        return top
    }

    static func handle(_ url: URL) {
        #if canImport(GoogleSignIn)
        _ = GIDSignIn.sharedInstance.handle(url)
        #endif
    }
}
