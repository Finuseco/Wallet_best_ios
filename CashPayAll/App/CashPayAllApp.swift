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
    @StateObject private var authVM = AuthViewModel()

    var body: some View {
        // Mode captures d'écran (CI) : SCREENSHOT_SCREEN=login|dashboard_client|dashboard_agent
        let shot = ProcessInfo.processInfo.environment["SCREENSHOT_SCREEN"] ?? ""
        switch shot {
        case "login": LoginScreen(viewModel: authVM)
        case "pin": PinScreen(viewModel: authVM)
        case "dashboard_agent": dashboard(.agent)
        case "dashboard_client": dashboard(.client)
        default: dashboard(mode)
        }
    }

    @ViewBuilder
    private func dashboard(_ mode: DashboardMode) -> some View {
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
        .onTapGesture(count: 3) { self.mode = (self.mode == .client) ? .agent : .client } // aperçu uniquement
    }
}
