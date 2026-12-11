import SwiftUI

/// Mode d'affichage du tableau de bord (maquettes Client / Agent).
enum DashboardMode { case client, agent }

struct ServiceTile: Identifiable {
    let id: String
    let title: String
    let icon: String          // SF Symbol
    let color: Color
}

struct RecentContact: Identifiable {
    let id: String
    let name: String
    let photoURL: URL?
    let ringColor: Color
}

enum DashboardPalette {
    static let headerTop = Color(hex: 0x4A2A9E)
    static let headerBubbleBlue = Color(hex: 0xA66BE0, alpha: 0.25)
    static let headerBubbleRed = Color(hex: 0x4A8BF5, alpha: 0.22)
    static let cardGreenA = Color(hex: 0x5B5BE6)   // nom conservé, dégradé violet/indigo
    static let cardGreenB = Color(hex: 0xB04ADF)
    static let agentBanner = Color(hex: 0x4A2A9E)
    static let fab = Color(hex: 0x8B3FE8)
}

extension ServiceTile {
    // Mode Client : grille 2 x 4
    static let client: [ServiceTile] = [
        .init(id: "transfer", title: "Envoyer\nTransfert", icon: "paperplane.fill", color: Toofan.brandViolet),
        .init(id: "withdraw", title: "Retrait\nEspèces", icon: "arrow.down.left", color: Toofan.brandIndigo),
        .init(id: "loans", title: "Crédit\n& Prêts", icon: "dollarsign.circle.fill", color: Toofan.brandMagenta),
        .init(id: "scan", title: "PayScan\nPanier/POS", icon: "qrcode", color: Toofan.brandSky),
        .init(id: "deposit", title: "Dépôt\nRecharger", icon: "plus", color: Toofan.brandOrchid),
        .init(id: "bills", title: "Paiement\nFactures", icon: "doc.text.fill", color: Toofan.brandDeepViolet),
        .init(id: "cards", title: "Mes\nCartes", icon: "creditcard.fill", color: Toofan.brandIndigo),
        .init(id: "more", title: "Voir\nPlus", icon: "line.3.horizontal.decrease", color: Toofan.brandViolet)
    ]
    // Mode Agent : une rangée défilante de 6 tuiles
    static let agent: [ServiceTile] = [
        .init(id: "agentServices", title: "Services\nAgent", icon: "headphones", color: Toofan.brandDeepViolet),
        .init(id: "withdraw", title: "Retrait\nEspèces", icon: "arrow.down.left", color: Toofan.brandIndigo),
        .init(id: "loans", title: "Crédit\n& Prêts", icon: "dollarsign.circle.fill", color: Toofan.brandMagenta),
        .init(id: "transfer", title: "Money\nTransfer", icon: "paperplane.fill", color: Toofan.brandViolet),
        .init(id: "payment", title: "Make a\nPayment", icon: "creditcard", color: Toofan.brandOrchid),
        .init(id: "subs", title: "Services\n& Abonne…", icon: "gearshape.fill", color: Toofan.brandViolet)
    ]
}
