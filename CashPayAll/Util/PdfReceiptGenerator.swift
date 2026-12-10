import UIKit

/// Port de util/PdfReceiptGenerator.kt (PdfDocument -> UIGraphicsPDFRenderer, page A4 595x842 pt).
enum PdfReceiptGenerator {

    /// Génère le PDF dans le cache et retourne son URL (nil en cas d'échec).
    /// Sur Android la méthode ouvrait aussi le chooser de partage : ici l'appelant UI présente
    /// un `UIActivityViewController` / `ShareLink` avec l'URL retournée (voir `shareReceiptPdf`).
    static func generateAndShareReceiptPdf(transaction: TransactionEntity) -> URL? {
        guard let data = generateReceiptPdfData(transaction: transaction) else { return nil }
        let file = FileManager.default.temporaryDirectory
            .appendingPathComponent("recu_\(transaction.reference).pdf")
        do {
            try data.write(to: file, options: .atomic)
            return file
        } catch {
            print("PdfReceiptGenerator: \(error)")
            return nil
        }
    }

    /// Présente la feuille de partage système ("Partager le Reçu PDF CashPay").
    @MainActor
    static func shareReceiptPdf(_ file: URL) {
        let scene = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first
        guard var top = scene?.windows.first(where: { $0.isKeyWindow })?.rootViewController else { return }
        while let presented = top.presentedViewController { top = presented }
        let vc = UIActivityViewController(activityItems: [file], applicationActivities: nil)
        vc.popoverPresentationController?.sourceView = top.view
        vc.popoverPresentationController?.sourceRect = CGRect(x: top.view.bounds.midX, y: top.view.bounds.midY, width: 0, height: 0)
        top.present(vc, animated: true)
    }

    static func generateReceiptPdfData(transaction: TransactionEntity) -> Data? {
        let pageRect = CGRect(x: 0, y: 0, width: 595, height: 842)
        let renderer = UIGraphicsPDFRenderer(bounds: pageRect)

        let colHeader = UIColor(hexRGB: 0x0B1E36)
        let colDark = UIColor(hexRGB: 0x1E293B)
        let colValue = UIColor(hexRGB: 0x334155)
        let colMuted = UIColor(hexRGB: 0x64748B)
        let colLine = UIColor(hexRGB: 0xE2E8F0)
        let green = UIColor(hexRGB: 0x10B981)
        let red = UIColor(hexRGB: 0xEF4444)

        func bold(_ size: CGFloat) -> UIFont { UIFont.boldSystemFont(ofSize: size) }
        func regular(_ size: CGFloat) -> UIFont { UIFont.systemFont(ofSize: size) }

        let data = renderer.pdfData { ctx in
            ctx.beginPage()
            let cg = ctx.cgContext

            // Texte positionné par sa ligne de base (comme Canvas.drawText).
            func drawText(_ text: String, x: CGFloat, y: CGFloat, font: UIFont, color: UIColor) {
                let s = NSAttributedString(string: text, attributes: [.font: font, .foregroundColor: color])
                s.draw(at: CGPoint(x: x, y: y - font.ascender))
            }
            func fillRect(_ r: CGRect, _ c: UIColor) { c.setFill(); cg.fill(r) }
            func line(_ x1: CGFloat, _ y1: CGFloat, _ x2: CGFloat, _ y2: CGFloat, _ c: UIColor, _ w: CGFloat) {
                c.setStroke(); cg.setLineWidth(w)
                cg.move(to: CGPoint(x: x1, y: y1)); cg.addLine(to: CGPoint(x: x2, y: y2)); cg.strokePath()
            }

            // Top Header Banner
            fillRect(CGRect(x: 0, y: 0, width: 595, height: 130), colHeader)

            // Logo Emblem Badge
            green.setFill()
            UIBezierPath(roundedRect: CGRect(x: 40, y: 25, width: 55, height: 55), cornerRadius: 12).fill()
            drawText("CP", x: 53, y: 62, font: bold(20), color: .white)
            drawText("CashPay", x: 110, y: 55, font: bold(22), color: .white)
            drawText("REÇU OFFICIEL DE TRANSACTION • SECURE POS RECEIPT", x: 110, y: 78,
                     font: bold(11), color: UIColor(hexRGB: 0x34D399))

            // QR Code en haut à droite
            let qr = QrCodeGenerator.generateQrBitmap(content: transaction.reference, size: 85)
            qr.draw(in: CGRect(x: 465, y: 22, width: 85, height: 85))

            var y: CGFloat = 160

            let isCredit = transaction.direction.lowercased() == "incoming"
            let directionLabel = isCredit ? "CRÉDIT (+)" : "DÉBIT (-)"
            let typeLabel: String
            if transaction.type == "TR" {
                typeLabel = isCredit ? "Transfert Reçu" : "Transfert Envoyé"
            } else {
                typeLabel = isCredit ? "Dépôt Reçu" : "Retrait / Paiement Service"
            }

            drawText("Détails du Transfert / Facture", x: 40, y: y, font: bold(14), color: colDark)
            y += 18
            line(40, y, 555, y, colLine, 1.5)
            y += 25

            func drawRow(_ label: String, _ value: String, isBold: Bool = false, customColor: UIColor? = nil) {
                drawText(label, x: 40, y: y, font: regular(11), color: colMuted)
                drawText(value, x: 260, y: y, font: isBold ? bold(13) : regular(13), color: customColor ?? colValue)
                y += 24
            }

            let senderName = isCredit ? (transaction.otherUserFullName ?? transaction.recipient) : "Moi (Utilisateur CashPay)"
            let receiverName = isCredit ? "Moi (Utilisateur CashPay)" : (transaction.otherUserFullName ?? transaction.recipient)
            let intitule = transaction.displayName.trimmingCharacters(in: .whitespaces).isEmpty
                ? transaction.title : transaction.displayName

            drawRow("Référence :", transaction.reference, isBold: true)
            drawRow("Statut :", transaction.status.uppercased(), isBold: true, customColor: green)
            drawRow("Type d'Opération :", typeLabel)
            drawRow("Sens Financement :", directionLabel, customColor: isCredit ? green : red)
            drawRow("Intitulé / Service :", intitule)
            drawRow("Nom Expéditeur :", senderName, isBold: true)
            drawRow("Nom Destinataire :", receiverName, isBold: true)
            drawRow("Date & Heure :", transaction.date)

            y += 10
            line(40, y, 555, y, colLine, 1.5)
            y += 25

            fillRect(CGRect(x: 40, y: y, width: 515, height: 115), UIColor(hexRGB: 0xF8FAFC))

            var boxY = y + 30
            func f2(_ v: Double) -> String { String(format: "%.2f", v) }
            let amountStr = "\(isCredit ? "+" : "-")\(f2(transaction.amount)) \(transaction.currency)"
            let feeStr = "\(f2(transaction.fee)) \(transaction.currency)"
            let totalStr = "\(f2(transaction.amount + transaction.fee)) \(transaction.currency)"

            drawText("Montant principal :", x: 60, y: boxY, font: regular(11), color: colMuted)
            drawText(amountStr, x: 380, y: boxY, font: bold(15), color: isCredit ? green : colHeader)
            boxY += 26

            drawText("Frais de traitement :", x: 60, y: boxY, font: regular(11), color: colMuted)
            drawText(feeStr, x: 380, y: boxY, font: regular(13), color: colValue)
            boxY += 26

            drawText("Total Opération :", x: 60, y: boxY, font: bold(15), color: colDark)
            drawText(totalStr, x: 380, y: boxY, font: bold(16), color: green)

            // Footer
            fillRect(CGRect(x: 0, y: 770, width: 595, height: 72), colHeader)
            drawText("CashPay • Reçu Officiel de Paiement Sécurisé", x: 40, y: 802, font: bold(12), color: .white)
            drawText("Support: support@cashpay-all.com • www.cashpay-all.com", x: 40, y: 822,
                     font: regular(10), color: UIColor(hexRGB: 0x94A3B8))
        }
        return data
    }
}
