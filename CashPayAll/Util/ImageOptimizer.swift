import UIKit
import ImageIO

/// Port de util/ImageOptimizer.kt.
struct OptimizedImage {
    let uri: URL
    let bitmap: UIImage?
    let base64DataUri: String
    let sizeKb: Int
}

enum ImageOptimizer {

    /// Redimensionne (côté max `maxDimension`), compresse en JPEG (`quality` 0-100) et encode en data URI base64.
    static func optimizeImageUri(
        uri: URL,
        maxDimension: Int = 1024,
        quality: Int = 80
    ) async -> OptimizedImage? {
        await Task.detached(priority: .userInitiated) { () -> OptimizedImage? in
            guard let source = CGImageSourceCreateWithURL(uri as CFURL, nil),
                  let props = CGImageSourceCopyPropertiesAtIndex(source, 0, nil) as? [CFString: Any],
                  let w = props[kCGImagePropertyPixelWidth] as? Int,
                  let h = props[kCGImagePropertyPixelHeight] as? Int,
                  w > 0, h > 0 else { return nil }

            // Décodage réduit (équivalent inSampleSize + createScaledBitmap), orientation EXIF appliquée.
            let opts: [CFString: Any] = [
                kCGImageSourceCreateThumbnailFromImageAlways: true,
                kCGImageSourceCreateThumbnailWithTransform: true,
                kCGImageSourceShouldCacheImmediately: true,
                kCGImageSourceThumbnailMaxPixelSize: maxDimension
            ]
            guard let cg = CGImageSourceCreateThumbnailAtIndex(source, 0, opts as CFDictionary) else { return nil }
            let image = UIImage(cgImage: cg, scale: 1, orientation: .up)
            guard let bytes = image.jpegData(compressionQuality: CGFloat(quality) / 100.0) else { return nil }
            let sizeKb = bytes.count / 1024
            let dataUri = "data:image/jpeg;base64," + bytes.base64EncodedString()
            return OptimizedImage(uri: uri, bitmap: image, base64DataUri: dataUri, sizeKb: sizeKb)
        }.value
    }

    /// Variante pour une UIImage déjà en mémoire (ex. PhotosPicker / caméra). Pas d'équivalent direct Kotlin.
    static func optimizeImage(
        _ image: UIImage,
        maxDimension: Int = 1024,
        quality: Int = 80
    ) -> OptimizedImage? {
        let maxEdge = max(image.size.width, image.size.height) * image.scale
        guard maxEdge > 0 else { return nil }
        let factor = min(1.0, CGFloat(maxDimension) / maxEdge)
        let tw = max(1, Int(image.size.width * image.scale * factor))
        let th = max(1, Int(image.size.height * image.scale * factor))
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        let scaled = UIGraphicsImageRenderer(size: CGSize(width: tw, height: th), format: format).image { _ in
            image.draw(in: CGRect(x: 0, y: 0, width: tw, height: th))
        }
        guard let bytes = scaled.jpegData(compressionQuality: CGFloat(quality) / 100.0) else { return nil }
        return OptimizedImage(uri: URL(fileURLWithPath: ""), bitmap: scaled,
                              base64DataUri: "data:image/jpeg;base64," + bytes.base64EncodedString(),
                              sizeKb: bytes.count / 1024)
    }
}
