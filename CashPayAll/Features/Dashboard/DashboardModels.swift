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
    static let headerTop = Color(hex: 0x050B33)
    static let headerBubbleBlue = Color(hex: 0x0E4A7A, alpha: 0.55)
    static let headerBubbleRed = Color(hex: 0x6B2D4A, alpha: 0.55)
    static let cardGreenA = Color(hex: 0x0B7A55)
    static let cardGreenB = Color(hex: 0x12B886)
    static let agentBanner = Color(hex: 0x0B7A55)
    static let fab = Color(hex: 0xFF5A36)
}

extension ServiceTile {
    // Mode Client : grille 2 x 4
    static let client: [ServiceTile] = [
        .init(id: "transfer", title: "Envoyer\nTransfert", icon: "paperplane.fill", color: Color(hex: 0x0B5FFF)),
        .init(id: "withdraw", title: "Retrait\nEspèces", icon: "arrow.down.left", color: Color(hex: 0xFF6A00)),
        .init(id: "loans", title: "Crédit\n& Prêts", icon: "dollarsign.circle.fill", color: Color(hex: 0x00B07C)),
        .init(id: "scan", title: "Scanner\n& Payer", icon: "qrcode", color: Color(hex: 0x050B33)),
        .init(id: "deposit", title: "Dépôt\nRecharger", icon: "plus", color: Color(hex: 0x10B981)),
        .init(id: "bills", title: "Paiement\nFactures", icon: "doc.text.fill", color: Color(hex: 0x8B5CF6)),
        .init(id: "cards", title: "Mes\nCartes", icon: "creditcard.fill", color: Color(hex: 0xEC4899)),
        .init(id: "more", title: "Voir\nPlus", icon: "line.3.horizontal.decrease", color: Color(hex: 0x64748B))
    ]
    // Mode Agent : une rangée défilante de 6 tuiles
    static let agent: [ServiceTile] = [
        .init(id: "agentServices", title: "Services\nAgent", icon: "headphones", color: Color(hex: 0x0B7A55)),
        .init(id: "withdraw", title: "Retrait\nEspèces", icon: "arrow.down.left", color: Color(hex: 0xF59E0B)),
        .init(id: "loans", title: "Crédit\n& Prêts", icon: "dollarsign.circle.fill", color: Color(hex: 0x00C48C)),
        .init(id: "transfer", title: "Money\nTransfer", icon: "paperplane.fill", color: Color(hex: 0x2563EB)),
        .init(id: "payment", title: "Make a\nPayment", icon: "creditcard", color: Color(hex: 0xEAB308)),
        .init(id: "subs", title: "Services\n& Abonne…", icon: "gearshape.fill", color: Color(hex: 0x8B5CF6))
    ]
}
