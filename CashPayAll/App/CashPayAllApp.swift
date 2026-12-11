import SwiftUI

@main
struct CashPayAllApp: App {
    var body: some Scene {
        WindowGroup {
            RootView().onOpenURL { GoogleAuth.handle($0) }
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
        default: flow
        }
    }

    /// Parcours réel : Splash -> Connexion -> OTP -> Installation du profil -> PIN -> Tableau de bord.
    @ViewBuilder
    private var flow: some View {
        switch authVM.uiState.authStep {
        case .identification: LoginScreen(viewModel: authVM)
        case .otpChannelSelect, .otpVerification: OtpScreen(viewModel: authVM)
        case .profileInstallation: InstallingProfileView(progress: authVM.uiState.installProgressPercent,
                                                         text: authVM.uiState.installStageText)
        case .pinEntry: PinScreen(viewModel: authVM)
        case .completed:
            dashboard(.client, name: authVM.uiState.installedUserProfile?.firstName)
        case .registerForm, .registerSuccess:
            ComingSoonView(title: "Inscription", onBack: { authVM.resetToLogin() })
        }
    }

    @ViewBuilder
    private func dashboard(_ mode: DashboardMode, name: String? = nil) -> some View {
        DashboardView(
            mode: mode,
            firstName: name ?? (mode == .agent ? "Christenvie" : "Patrick"),
            avatarURL: nil,
            balance: mode == .agent ? "16 315,00 $" : "320,60 $",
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

struct InstallingProfileView: View {
    let progress: Int
    let text: String
    var body: some View {
        ZStack {
            DashboardPalette.headerTop.ignoresSafeArea()
            VStack(spacing: 18) {
                ProgressView(value: Double(progress), total: 100).tint(.white).padding(.horizontal, 40)
                Text("\(progress) %").font(.mulish(22, .bold)).foregroundColor(.white)
                Text(text).font(.mulish(13)).foregroundColor(.white.opacity(0.85))
                    .multilineTextAlignment(.center).padding(.horizontal, 32)
            }
        }
    }
}

struct ComingSoonView: View {
    let title: String
    let onBack: () -> Void
    var body: some View {
        VStack(spacing: 16) {
            Text(title).font(.mulish(22, .bold)).foregroundColor(Toofan.mainDark)
            Text("Cet écran est en cours de portage depuis Android.").font(.mulish(14)).foregroundColor(Toofan.bodyText)
            Button("Retour", action: onBack)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity).background(Toofan.bg)
    }
}
