import SwiftUI
import UIKit

/// Les images du projet sont des fichiers dans Resources/Images (pas de catalogue d'assets) :
/// `Image(bundle: "nom")` ne les trouve pas. Ce chargeur les cherche dans le bundle (png, jpg, jpeg, pdf).
enum BundleImageLoader {
    private static var cache: [String: UIImage] = [:]
    static func load(_ name: String) -> UIImage? {
        if let c = cache[name] { return c }
        if let img = UIImage(named: name) { cache[name] = img; return img }
        for ext in ["png", "jpg", "jpeg", "webp"] {
            if let path = Bundle.main.path(forResource: name, ofType: ext) ?? Bundle.main.path(forResource: name, ofType: ext, inDirectory: "Images") ?? Bundle.main.path(forResource: name, ofType: ext, inDirectory: "Resources/Images"),
               let img = UIImage(contentsOfFile: path) {
                cache[name] = img
                return img
            }
        }
        return nil
    }
}

extension Image {
    init(bundle name: String) {
        if let ui = BundleImageLoader.load(name) { self.init(uiImage: ui) }
        else { self.init(systemName: "photo") }
    }
}
