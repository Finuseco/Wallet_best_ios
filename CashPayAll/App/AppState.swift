import SwiftUI

/// État global de session partagé par tous les écrans (contrat commun entre modules).
@MainActor
final class AppState: ObservableObject {
    @Published var userId: Int64?
    @Published var phone: String?
    @Published var walletId: String?
    @Published var profile: UserProfileDto?
    @Published var isAuthenticated = false
    /// Mode du tableau de bord : .agent si profile.role / accountType indique un agent.
    @Published var mode: DashboardMode = .client

    var isAgent: Bool { mode == .agent }

    func signOut() {
        ApiClient.shared.sessionToken = nil
        SessionStore.shared.token = nil
        userId = nil; phone = nil; walletId = nil; profile = nil
        isAuthenticated = false; mode = .client
    }
}
