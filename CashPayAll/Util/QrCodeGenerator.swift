import UIKit
import CoreImage
import CoreImage.CIFilterBuiltins

extension UIColor {
    /// Équivalent de android.graphics.Color.parseColor("#RRGGBB").
    convenience init(hexRGB: UInt32) {
        self.init(red: CGFloat((hexRGB >> 16) & 0xFF) / 255,
                  green: CGFloat((hexRGB >> 8) & 0xFF) / 255,
                  blue: CGFloat(hexRGB & 0xFF) / 255,
                  alpha: 1)
    }
}

/// Port de util/QrCodeGenerator.kt (ZXing -> CIFilter qrCodeGenerator / CIDetector).
enum QrCodeGenerator {

    /// Génère un QR code standard (correction M, couleur #0B1B3D sur fond blanc), de `size` x `size` pixels.
    static func generateQrBitmap(content: String, size: Int = 300) -> UIImage {
        let text = content.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? "CASHPAY-PAYMENT" : content
        let filter = CIFilter.qrCodeGenerator()
        filter.message = Data(text.utf8)
        filter.correctionLevel = "M"
        let dark = CIColor(color: UIColor(hexRGB: 0x0B1B3D))
        let white = CIColor(color: .white)

        if let output = filter.outputImage {
            let colored = CIFilter.falseColor()
            colored.inputImage = output
            colored.color0 = dark
            colored.color1 = white
            if let img = colored.outputImage {
                let extent = img.extent
                let scale = CGFloat(size) / extent.width
                let scaled = img.transformed(by: CGAffineTransform(scaleX: scale, y: scale))
                let ctx = CIContext()
                if let cg = ctx.createCGImage(scaled, from: scaled.extent) {
                    // Rendu sans interpolation, taille exacte en pixels (scale 1).
                    let format = UIGraphicsImageRendererFormat()
                    format.scale = 1
                    let renderer = UIGraphicsImageRenderer(size: CGSize(width: size, height: size), format: format)
                    return renderer.image { r in
                        r.cgContext.interpolationQuality = .none
                        UIColor.white.setFill()
                        r.fill(CGRect(x: 0, y: 0, width: size, height: size))
                        // Le contexte UIKit est inversé par rapport à CGImage.
                        r.cgContext.translateBy(x: 0, y: CGFloat(size))
                        r.cgContext.scaleBy(x: 1, y: -1)
                        r.cgContext.draw(cg, in: CGRect(x: 0, y: 0, width: size, height: size))
                    }
                }
            }
        }
        // Fallback : bitmap blanc.
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        return UIGraphicsImageRenderer(size: CGSize(width: size, height: size), format: format).image { r in
            UIColor.white.setFill()
            r.fill(CGRect(x: 0, y: 0, width: size, height: size))
        }
    }

    /// Décode un QR code depuis une image (scan/import). Retourne nil si rien n'est trouvé.
    static func decodeQrBitmap(_ bitmap: UIImage) -> String? {
        guard let ci = CIImage(image: bitmap) else { return nil }
        let detector = CIDetector(ofType: CIDetectorTypeQRCode, context: nil,
                                  options: [CIDetectorAccuracy: CIDetectorAccuracyHigh])
        let features = detector?.features(in: ci) ?? []
        for f in features {
            if let qr = f as? CIQRCodeFeature, let msg = qr.messageString { return msg }
        }
        return nil
    }
}
