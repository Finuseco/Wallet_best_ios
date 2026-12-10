import SwiftUI

@main
struct CashPayAllApp: App {
    var body: some Scene {
        WindowGroup {
            RootView()
        }
    }
}

/// Point d'entrée de navigation (équivalent de MainActivity.kt).
/// À brancher : Splash -> Login -> OTP -> PIN -> Dashboard.
/// Aperçu : bascule entre mode Client et mode Agent.
struct RootView: View {
    @State private var mode: DashboardMode = .client

    var body: some View {
        DashboardView(
            mode: mode,
            firstName: mode == .agent ? "Christenvie" : "Patrick",
            avatarURL: nil,
            balance: mode == .agent ? "16 315,00 FC" : "320,60 FC",
            accountNumber: mode == .agent ? "CD0100000002" : "CD0100000001",
            contacts: [
                .init(id: "1", name: "PATRICK MANKASA", photoURL: nil, ringColor: Toofan.green),
                .init(id: "2", name: "GARY ALI", photoURL: nil, ringColor: Toofan.yellow),
                .init(id: "3", name: "PAULIN LUMBALA", photoURL: nil, ringColor: Toofan.blue)
            ]
        )
        .onTapGesture(count: 3) { mode = (mode == .client) ? .agent : .client } // aperçu uniquement
    }
}
