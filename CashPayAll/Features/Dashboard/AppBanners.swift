import SwiftUI

/// Bannière publiée depuis l'application Admin (route /api/v1/banners, identique à Android).
struct AppBanner: Identifiable, Decodable, Equatable {
    let id: Int
    let placement: String
    let title: String?
    let message: String?
    let imageUrl: String?
    let linkUrl: String?
    let versionName: String?
    let versionCode: Int?
    let forceUpdate: Bool?
    let dismissible: Bool?
    let repeatHours: Int?

    enum CodingKeys: String, CodingKey {
        case id, placement, title, message, dismissible
        case imageUrl = "image_url", linkUrl = "link_url", versionName = "version_name"
        case versionCode = "version_code", forceUpdate = "force_update", repeatHours = "repeat_hours"
    }
}

@MainActor
final class BannerStore: ObservableObject {
    @Published var banners: [AppBanner] = []
    private let defaults = UserDefaults.standard

    func load() async {
        let code = Int(Bundle.main.object(forInfoDictionaryKey: "CFBundleVersion") as? String ?? "0") ?? 0
        guard let url = URL(string: "https://app.cashpay-all.com/api/v1/banners?platform=ios&version_code=\(code)") else { return }
        struct Resp: Decodable { let banners: [AppBanner] }
        do {
            let (data, _) = try await URLSession.shared.data(from: url)
            banners = try JSONDecoder().decode(Resp.self, from: data).banners
        } catch { banners = [] }
    }

    var update: AppBanner? {
        guard let b = banners.first(where: { $0.placement == "update" }) else { return nil }
        if b.forceUpdate != true, defaults.integer(forKey: "banner.upd_skip") == (b.versionCode ?? -1) { return nil }
        return b
    }
    var agentBelow: AppBanner? { banners.first { $0.placement == "agent_below" } }

    /// Premier pop-up jamais vu, ou dont l'intervalle de réaffichage est écoulé.
    var popup: AppBanner? {
        banners.filter { $0.placement == "popup" }.first { b in
            let last = defaults.double(forKey: "banner.popup.\(b.id)")
            guard last > 0 else { return true }
            let hours = Double(b.repeatHours ?? 24)
            return hours > 0 && Date().timeIntervalSince1970 - last >= hours * 3600
        }
    }
    func markPopupSeen(_ b: AppBanner) {
        defaults.set(Date().timeIntervalSince1970, forKey: "banner.popup.\(b.id)")
        objectWillChange.send()
    }
    func skipUpdate(_ b: AppBanner) {
        defaults.set(b.versionCode ?? 0, forKey: "banner.upd_skip")
        objectWillChange.send()
    }
    func open(_ b: AppBanner) {
        guard let s = b.linkUrl, let url = URL(string: s) else { return }
        UIApplication.shared.open(url)
        if let api = URL(string: "https://app.cashpay-all.com/api/v1/banners") {
            var r = URLRequest(url: api); r.httpMethod = "POST"
            r.setValue("application/json", forHTTPHeaderField: "Content-Type")
            r.httpBody = "{\"id\":\(b.id)}".data(using: .utf8)
            URLSession.shared.dataTask(with: r).resume()
        }
    }
}

struct UpdateBannerView: View {
    let banner: AppBanner
    let store: BannerStore
    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: "arrow.down.circle.fill").font(.system(size: 26)).foregroundColor(.white)
            VStack(alignment: .leading, spacing: 2) {
                Text(((banner.title?.isEmpty == false) ? banner.title! : "Mise à jour disponible") + (banner.versionName.map { " \($0)" } ?? ""))
                    .font(.mulish(13, .bold)).foregroundColor(.white)
                if let m = banner.message, !m.isEmpty { Text(m).font(.mulish(11)).foregroundColor(.white.opacity(0.92)).lineLimit(2) }
            }
            Spacer(minLength: 4)
            Text("Mettre à jour").font(.mulish(12, .bold)).foregroundColor(Color(red: 0.09, green: 0.64, blue: 0.29))
                .padding(.horizontal, 12).frame(height: 32).background(Capsule().fill(.white))
            if banner.forceUpdate != true {
                Button { store.skipUpdate(banner) } label: {
                    Image(systemName: "xmark").font(.system(size: 13, weight: .bold)).foregroundColor(.white)
                }
            }
        }
        .padding(14)
        .background(RoundedRectangle(cornerRadius: 22).fill(Color(red: 0.09, green: 0.64, blue: 0.29)))
        .onTapGesture { store.open(banner) }
    }
}

struct ImageBannerView: View {
    let banner: AppBanner
    let store: BannerStore
    var body: some View {
        AsyncImage(url: URL(string: banner.imageUrl ?? "")) { phase in
            switch phase {
            case .success(let img): img.resizable().scaledToFit()
            default: Color.clear.frame(height: 0)
            }
        }
        .frame(maxWidth: .infinity)
        .clipShape(RoundedRectangle(cornerRadius: 22))
        .shadow(color: .black.opacity(0.12), radius: 8, y: 4)
        .onTapGesture { store.open(banner) }
    }
}

/// Annonce pop-up carrée avec croix de fermeture ; réaffichée selon l'intervalle défini à la publication.
struct PopupBannerOverlay: View {
    let banner: AppBanner
    let store: BannerStore
    var body: some View {
        ZStack {
            Color.black.opacity(0.55).ignoresSafeArea()
                .onTapGesture { if banner.dismissible != false { store.markPopupSeen(banner) } }
            VStack(spacing: 0) {
                AsyncImage(url: URL(string: banner.imageUrl ?? "")) { phase in
                    switch phase {
                    case .success(let img): img.resizable().scaledToFill()
                    default: Rectangle().fill(Color.gray.opacity(0.15))
                    }
                }
                .aspectRatio(1, contentMode: .fit).clipped()
                .onTapGesture { store.open(banner); store.markPopupSeen(banner) }
                if (banner.title ?? "") != "" || (banner.message ?? "") != "" {
                    VStack(alignment: .leading, spacing: 4) {
                        if let t = banner.title, !t.isEmpty { Text(t).font(.mulish(15, .bold)).foregroundColor(Toofan.mainDark) }
                        if let m = banner.message, !m.isEmpty { Text(m).font(.mulish(12)).foregroundColor(.gray) }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading).padding(14).background(Color.white)
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: 22))
            .overlay(alignment: .topTrailing) {
                if banner.dismissible != false {
                    Button { store.markPopupSeen(banner) } label: {
                        Image(systemName: "xmark").font(.system(size: 14, weight: .bold)).foregroundColor(.white)
                            .frame(width: 32, height: 32).background(Circle().fill(.black.opacity(0.55)))
                    }.padding(10)
                }
            }
            .padding(.horizontal, 28)
        }
    }
}
