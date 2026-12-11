import SwiftUI

struct DashboardView: View {
    var mode: DashboardMode
    var firstName: String
    var avatarURL: URL?
    var balance: String
    var accountNumber: String
    var agentCommissions: String = "—"
    var contacts: [RecentContact] = []
    var onTile: (ServiceTile) -> Void = { _ in }

    @State private var balanceHidden = false
    @State private var tab = 0
    @StateObject private var banners = BannerStore()

    var body: some View {
        ZStack(alignment: .bottom) {
            Toofan.bg.ignoresSafeArea()
            ScrollView(showsIndicators: false) {
                VStack(spacing: 0) {
                    ZStack(alignment: .top) {
                        HeaderBackground().frame(height: 330)
                        VStack(spacing: 24) {
                            DashboardHeader(firstName: firstName, avatarURL: avatarURL)
                            BalanceCard(title: "Solde Devise Nationale", balance: balance,
                                        accountNumber: accountNumber, hidden: $balanceHidden)
                        }
                        .padding(.horizontal, 20)
                        .padding(.top, 56)
                    }
                    PageDots(count: 4, selected: 0).padding(.top, 10)

                    if let u = banners.update {
                        UpdateBannerView(banner: u, store: banners).padding(.horizontal, 20).padding(.top, 12)
                    }

                    if mode == .agent {
                        AgentBanner(commissions: agentCommissions).padding(.horizontal, 20).padding(.top, 16)
                        if let b = banners.agentBelow { ImageBannerView(banner: b, store: banners).padding(.horizontal, 20).padding(.top, 12) }
                        agentTiles.padding(.top, 16)
                    } else {
                        if let b = banners.agentBelow { ImageBannerView(banner: b, store: banners).padding(.horizontal, 20).padding(.top, 16) }
                        clientGrid.padding(.horizontal, 20).padding(.top, 16)
                    }

                    SectionHeader(title: "Contacts récents").padding(.horizontal, 20).padding(.top, 24)
                    RecentContactsRow(contacts: contacts).padding(.top, 8)

                    SectionHeader(title: "Transactions").padding(.horizontal, 20).padding(.top, 20)
                    Spacer().frame(height: 130)
                }
            }
            .ignoresSafeArea(edges: .top)

            FloatingCapsuleBottomBar(selected: $tab)

            if let p = banners.popup { PopupBannerOverlay(banner: p, store: banners).transition(.opacity) }
        }
        .task { await banners.load() }
    }

    private var clientGrid: some View {
        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 4), spacing: 8) {
            ForEach(ServiceTile.client) { t in
                ServiceTileView(tile: t, compact: false).onTapGesture { onTile(t) }
            }
        }
    }

    private var agentTiles: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 6) {
                ForEach(ServiceTile.agent) { t in
                    ServiceTileView(tile: t, compact: true).onTapGesture { onTile(t) }
                }
            }
            .padding(.horizontal, 12)
        }
    }
}

// MARK: - Header

private struct HeaderBackground: View {
    var body: some View {
        ZStack {
            DashboardPalette.headerTop
            Circle().fill(DashboardPalette.headerBubbleBlue).frame(width: 300).offset(x: -120, y: -30)
            Circle().fill(DashboardPalette.headerBubbleRed).frame(width: 320).offset(x: 190, y: -60)
        }
        .clipShape(UnevenRoundedRectangle(bottomLeadingRadius: 40, bottomTrailingRadius: 40))
        .clipped()
    }
}

private struct DashboardHeader: View {
    let firstName: String
    let avatarURL: URL?

    var body: some View {
        HStack(spacing: 12) {
            AvatarView(url: avatarURL, name: firstName, ring: Color(hex: 0x22D3EE), size: 50)
            VStack(alignment: .leading, spacing: 2) {
                Text("Bienvenue").font(.mulish(13)).foregroundColor(.white.opacity(0.75))
                HStack(spacing: 6) {
                    Text(firstName).font(.mulish(20, .bold)).foregroundColor(.white).lineLimit(1)
                    Image(systemName: "checkmark.seal.fill").foregroundColor(Color(hex: 0x3B82F6))
                }
            }
            Spacer(minLength: 4)
            HStack(spacing: 8) {
                Text("🇫🇷 FR").font(.mulish(14, .bold)).foregroundColor(.white)
                    .padding(.horizontal, 12).frame(height: 40)
                    .background(Capsule().fill(.white.opacity(0.15)))
                CircleIconButton(system: "bell.fill", badge: "2")
                CircleIconButton(system: "gearshape.fill", badge: nil)
            }
        }
    }
}

private struct CircleIconButton: View {
    let system: String
    let badge: String?
    var body: some View {
        ZStack(alignment: .topTrailing) {
            Image(systemName: system).foregroundColor(.white)
                .frame(width: 40, height: 40).background(Circle().fill(.white.opacity(0.15)))
            if let badge {
                Text(badge).font(.mulish(9, .bold)).foregroundColor(.white)
                    .frame(width: 16, height: 16).background(Circle().fill(Toofan.error)).offset(x: 2, y: -2)
            }
        }
    }
}

struct AvatarView: View {
    let url: URL?
    let name: String
    var ring: Color
    var size: CGFloat

    var body: some View {
        AsyncImage(url: url) { phase in
            switch phase {
            case .success(let img): img.resizable().scaledToFill()
            default:
                ZStack { Color(hex: 0xF1F5F9); Text(String(name.prefix(1))).font(.mulish(size * 0.4, .bold)).foregroundColor(Toofan.bodyText) }
            }
        }
        .frame(width: size - 6, height: size - 6).clipShape(Circle())
        .padding(3).overlay(Circle().stroke(ring, lineWidth: 2.5))
    }
}

// MARK: - Balance card

private struct BalanceCard: View {
    let title: String
    let balance: String
    let accountNumber: String
    @Binding var hidden: Bool

    var body: some View {
        ZStack(alignment: .bottomTrailing) {
            Image(systemName: "wallet.pass.fill").resizable().scaledToFit()
                .frame(width: 120).foregroundColor(.white.opacity(0.12)).offset(x: -20, y: -50)
            VStack(alignment: .leading, spacing: 0) {
                HStack(spacing: 10) {
                    Text(title).font(.mulish(15, .semibold)).foregroundColor(.white)
                    Button { hidden.toggle() } label: {
                        Image(systemName: hidden ? "eye.slash" : "eye").foregroundColor(.white)
                    }
                }
                Spacer()
                Text(hidden ? "••••••" : balance).font(.mulish(26, .bold)).foregroundColor(.white)
                Spacer()
                HStack {
                    Text("N° de compte CP : \(accountNumber)").font(.mulish(11)).foregroundColor(.white.opacity(0.9))
                    Spacer()
                    Button { UIPasteboard.general.string = accountNumber } label: {
                        Image(systemName: "doc.on.doc").foregroundColor(.white)
                    }
                }
            }
            .padding(22)
        }
        .frame(height: 180)
        .background(LinearGradient(colors: [DashboardPalette.cardGreenA, DashboardPalette.cardGreenB],
                                   startPoint: .topLeading, endPoint: .bottomTrailing))
        .clipShape(RoundedRectangle(cornerRadius: 24))
        .shadow(color: .black.opacity(0.15), radius: 10, y: 6)
    }
}

private struct PageDots: View {
    let count: Int; let selected: Int
    var body: some View {
        HStack(spacing: 8) {
            ForEach(0..<count, id: \.self) { i in
                Capsule().fill(i == selected ? Toofan.green : Toofan.grey1)
                    .frame(width: i == selected ? 40 : 12, height: 8)
            }
        }
    }
}

// MARK: - Agent banner, tiles

private struct AgentBanner: View {
    let commissions: String
    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: "headphones").foregroundColor(.white)
                .frame(width: 52, height: 52).background(Circle().fill(.white.opacity(0.18)))
            VStack(alignment: .leading, spacing: 4) {
                Text("Espace Agent CashPay Agréé").font(.mulish(14, .bold)).foregroundColor(.white)
                Text("Commissions : \(commissions)").font(.mulish(11)).foregroundColor(.white.opacity(0.85))
            }
            Spacer(minLength: 4)
            Text("Gérer").font(.mulish(15, .bold)).foregroundColor(DashboardPalette.agentBanner)
                .padding(.horizontal, 22).frame(height: 44).background(Capsule().fill(.white))
        }
        .padding(16)
        .background(RoundedRectangle(cornerRadius: 22).fill(DashboardPalette.agentBanner))
        .shadow(color: .black.opacity(0.12), radius: 8, y: 4)
    }
}

private struct ServiceTileView: View {
    let tile: ServiceTile
    let compact: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Image(systemName: tile.icon).font(.system(size: compact ? 16 : 15, weight: .bold)).foregroundColor(.white)
                .frame(width: compact ? 20 : 26, height: compact ? 20 : 26)
                .background(compact ? AnyView(Color.clear) : AnyView(RoundedRectangle(cornerRadius: 7).fill(.white.opacity(0.22))))
            Spacer(minLength: 0)
            Text(tile.title).font(.mulish(11, .bold)).foregroundColor(.white)
                .lineLimit(3).minimumScaleFactor(0.8)
        }
        .padding(8)
        .frame(width: compact ? 56 : nil, height: 74, alignment: .topLeading)
        .frame(maxWidth: compact ? 56 : .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: compact ? 22 : 18).fill(tile.color))
    }
}

// MARK: - Sections

private struct SectionHeader: View {
    let title: String
    var body: some View {
        HStack {
            Text(title).font(.mulish(18, .bold)).foregroundColor(Toofan.mainDark)
            Spacer()
            Text("Voir tout").font(.mulish(14, .semibold)).foregroundColor(Toofan.linkPink)
        }
    }
}

private struct RecentContactsRow: View {
    let contacts: [RecentContact]
    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(alignment: .top, spacing: 16) {
                ForEach(contacts) { c in
                    VStack(spacing: 6) {
                        AvatarView(url: c.photoURL, name: c.name, ring: c.ringColor, size: 60)
                            .overlay(alignment: .bottomTrailing) {
                                Circle().fill(Toofan.green).frame(width: 18, height: 18)
                                    .overlay(Circle().stroke(.white, lineWidth: 2))
                            }
                        Text(c.name).font(.mulish(11)).foregroundColor(Toofan.mainDark)
                            .multilineTextAlignment(.center).lineLimit(2).frame(width: 66)
                    }
                }
                ActionCircle(system: "plus", fill: Color(hex: 0x60A5FA), label: "Ajouter")
                ActionCircle(system: "person.fill", fill: Toofan.mainDark, label: "Contacts")
            }
            .padding(.horizontal, 20)
        }
    }
}

private struct ActionCircle: View {
    let system: String; let fill: Color; let label: String
    var body: some View {
        VStack(spacing: 10) {
            Image(systemName: system).font(.system(size: 26, weight: .semibold)).foregroundColor(.white)
                .frame(width: 60, height: 60).background(Circle().fill(fill))
            Text(label).font(.mulish(12)).foregroundColor(Toofan.mainDark)
        }.frame(width: 66)
    }
}
