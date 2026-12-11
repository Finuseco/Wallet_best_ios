import SwiftUI
import AVKit

/// Bannière publiée depuis l'application Admin (route /api/v1/banners, identique à Android).
struct AppBanner: Identifiable, Decodable, Equatable {
    let id: Int
    let placement: String
    let title: String?
    let message: String?
    let mediaType: String?
    let imageUrl: String?
    let videoUrl: String?
    let linkUrl: String?
    let versionName: String?
    let versionCode: Int?
    let forceUpdate: Bool?
    let dismissible: Bool?
    let repeatHours: Int?

    enum CodingKeys: String, CodingKey {
        case id, placement, title, message, dismissible
        case mediaType = "media_type", videoUrl = "video_url", imageUrl = "image_url", linkUrl = "link_url", versionName = "version_name"
        case versionCode = "version_code", forceUpdate = "force_update", repeatHours = "repeat_hours"
    }
}

@MainActor
final class BannerStore: ObservableObject {
    @Published var banners: [AppBanner] = []
    private let defaults = UserDefaults.standard

    private static var popupHandled = false   // une seule fois par ouverture de l'application (à la connexion)
    private static let ttl: TimeInterval = 600

    /// Cache disque (10 min) + ETag : un seul appel réseau partagé, rien si les données sont fraîches.
    func load() async {
        let code = Int(Bundle.main.object(forInfoDictionaryKey: "CFBundleVersion") as? String ?? "0") ?? 0
        struct Resp: Decodable { let banners: [AppBanner] }
        let now = Date().timeIntervalSince1970
        let cached = defaults.data(forKey: "banner.cache.body")
        func decode(_ d: Data?) -> [AppBanner]? { d.flatMap { try? JSONDecoder().decode(Resp.self, from: $0).banners } }
        if let c = decode(cached), now - defaults.double(forKey: "banner.cache.at") < Self.ttl,
           defaults.integer(forKey: "banner.cache.vc") == code { banners = c; pickPopup(); return }
        guard let url = URL(string: "https://app.cashpay-all.com/api/v1/banners?platform=ios&version_code=\(code)") else { return }
        var req = URLRequest(url: url, timeoutInterval: 6)
        if cached != nil, let tag = defaults.string(forKey: "banner.cache.etag") { req.setValue(tag, forHTTPHeaderField: "If-None-Match") }
        do {
            let (data, resp) = try await URLSession.shared.data(for: req)
            let http = resp as? HTTPURLResponse
            if http?.statusCode == 304, let c = decode(cached) { banners = c; defaults.set(now, forKey: "banner.cache.at") }
            else if http?.statusCode == 200, let list = decode(data) {
                banners = list
                defaults.set(data, forKey: "banner.cache.body"); defaults.set(now, forKey: "banner.cache.at")
                defaults.set(code, forKey: "banner.cache.vc")
                defaults.set(http?.value(forHTTPHeaderField: "ETag"), forKey: "banner.cache.etag")
            } else { banners = decode(cached) ?? [] }
        } catch { banners = decode(cached) ?? [] }
        pickPopup()
    }

    @Published var popup: AppBanner?
    private var popupQueue: [AppBanner] = []
    private func pickPopup() {
        guard !Self.popupHandled, !banners.isEmpty else { return }
        Self.popupHandled = true
        let now = Date().timeIntervalSince1970
        popupQueue = banners.filter { $0.placement == "popup" }.filter { b in
            let last = defaults.double(forKey: "banner.popup.\(b.id)")
            guard last > 0 else { return true }
            let hours = Double(b.repeatHours ?? 24)
            return hours > 0 && now - last >= hours * 3600
        }
        showNextPopup(after: 0)
    }
    /// Les pop-up défilent l'un après l'autre : le suivant apparaît 1,5 s après la fermeture du précédent.
    private func showNextPopup(after delay: Double) {
        guard !popupQueue.isEmpty else { return }
        Task { @MainActor in
            if delay > 0 { try? await Task.sleep(nanoseconds: UInt64(delay * 1_000_000_000)) }
            guard self.popup == nil, !self.popupQueue.isEmpty else { return }
            let next = self.popupQueue.removeFirst()
            // Marqué dès l'affichage : fermer l'app avec le pop-up ouvert ne le fait pas revenir à chaque session.
            self.defaults.set(Date().timeIntervalSince1970, forKey: "banner.popup.\(next.id)")
            self.popup = next
        }
    }

    var update: AppBanner? {
        guard let b = banners.first(where: { $0.placement == "update" }) else { return nil }
        if b.forceUpdate != true, defaults.integer(forKey: "banner.upd_skip") == (b.versionCode ?? -1) { return nil }
        return b
    }
    var agentBelowList: [AppBanner] { banners.filter { $0.placement == "agent_below" } }

    func markPopupSeen(_ b: AppBanner) { popup = nil; showNextPopup(after: 1.5) }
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

/// Photo ou vidéo : la vidéo démarre seule, en boucle et sans son.
struct LoopingVideo: UIViewRepresentable {
    let url: URL
    func makeUIView(context: Context) -> PlayerUIView { PlayerUIView(url: url) }
    func updateUIView(_ uiView: PlayerUIView, context: Context) {}
    static func dismantleUIView(_ uiView: PlayerUIView, coordinator: ()) { uiView.stop() }

    final class PlayerUIView: UIView {
        private let player: AVQueuePlayer
        private let looper: AVPlayerLooper
        override static var layerClass: AnyClass { AVPlayerLayer.self }
        init(url: URL) {
            let item = AVPlayerItem(url: url)
            player = AVQueuePlayer()
            looper = AVPlayerLooper(player: player, templateItem: item)
            super.init(frame: .zero)
            player.isMuted = true
            let layer = self.layer as! AVPlayerLayer
            layer.player = player; layer.videoGravity = .resizeAspectFill
            player.play()
        }
        required init?(coder: NSCoder) { fatalError() }
        func stop() { player.pause(); looper.disableLooping() }
    }
}

struct BannerMediaView: View {
    let banner: AppBanner
    var fill: Bool
    var body: some View {
        if banner.mediaType == "video", let u = URL(string: banner.videoUrl ?? "") {
            LoopingVideo(url: u)
        } else {
            AsyncImage(url: URL(string: banner.imageUrl ?? "")) { phase in
                switch phase {
                case .success(let img): if fill { img.resizable().scaledToFill() } else { img.resizable().scaledToFit() }
                default: Color.gray.opacity(0.12)
                }
            }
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

/// Bande défilante : 1 bannière fixe, 2 ou plus défilent seules toutes les 5 secondes.
struct BannerCarousel: View {
    let list: [AppBanner]
    let store: BannerStore
    @State private var index = 0
    private let timer = Timer.publish(every: 5, on: .main, in: .common).autoconnect()
    var body: some View {
        if list.count == 1 {
            ImageBannerView(banner: list[0], store: store)
        } else if list.count > 1 {
            Color.clear.aspectRatio(2, contentMode: .fit)
                .overlay(
                    TabView(selection: $index) {
                        ForEach(Array(list.enumerated()), id: \.element.id) { i, b in
                            BannerMediaView(banner: b, fill: true).clipped().contentShape(Rectangle())
                                .onTapGesture { store.open(b) }.tag(i)
                        }
                    }
                    .tabViewStyle(.page(indexDisplayMode: .always))
                )
                .clipShape(RoundedRectangle(cornerRadius: 22))
                .shadow(color: .black.opacity(0.12), radius: 8, y: 4)
                .onReceive(timer) { _ in withAnimation { index = (index + 1) % list.count } }
        }
    }
}

struct ImageBannerView: View {
    let banner: AppBanner
    let store: BannerStore
    var body: some View {
        Group {
            if banner.mediaType == "video" {
                BannerMediaView(banner: banner, fill: true).aspectRatio(2, contentMode: .fit)
            } else {
                BannerMediaView(banner: banner, fill: false)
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
                BannerMediaView(banner: banner, fill: true)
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
