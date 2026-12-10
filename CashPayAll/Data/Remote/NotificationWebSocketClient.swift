import Foundation
import os

/// Port de data/remote/NotificationWebSocketClient.kt (OkHttp WebSocket -> URLSessionWebSocketTask).
/// Même API publique : `init(onNotificationReceived:)`, `connect(tokenOverride:)`, `disconnect()`.
/// Comme sur Android : pas de reconnexion automatique (l'appelant rappelle `connect`) ; le callback est
/// invoqué sur un thread d'arrière-plan (l'appelant doit repasser sur le MainActor si nécessaire).
final class NotificationWebSocketClient: NSObject, URLSessionWebSocketDelegate {
    private static let tag = Logger(subsystem: "com.cashpayall", category: "NotificationWS")
    private static let url = URL(string: "wss://app.cashpay-all.com/ws")!
    private static let pingInterval: UInt64 = 30 * 1_000_000_000   // pingInterval(30, SECONDS)

    private let onNotificationReceived: (NotificationDto) -> Void
    private let lock = NSLock()
    private var webSocket: URLSessionWebSocketTask?
    private var session: URLSession?
    private var pingTask: Task<Void, Never>?
    private let decoder = JSONDecoder()

    init(onNotificationReceived: @escaping (NotificationDto) -> Void) {
        self.onNotificationReceived = onNotificationReceived
        super.init()
    }

    func connect(tokenOverride: String? = nil) {
        let token = tokenOverride ?? ApiClient.shared.sessionToken
        guard let token, !token.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            Self.tag.debug("Pas de token de session actif, connexion WebSocket ignorée.")
            return
        }

        lock.lock()
        if webSocket != nil { lock.unlock(); return }

        var request = URLRequest(url: Self.url)
        request.setValue("cashpay-token=\(token)", forHTTPHeaderField: "Cookie")
        request.setValue(token, forHTTPHeaderField: "cashpay-token")
        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")

        let cfg = URLSessionConfiguration.default
        cfg.httpShouldSetCookies = false                    // conserver notre en-tête Cookie tel quel
        cfg.timeoutIntervalForRequest = 24 * 60 * 60        // readTimeout(0) : pas de délai de lecture
        let session = URLSession(configuration: cfg, delegate: self, delegateQueue: nil)
        let task = session.webSocketTask(with: request)
        self.session = session
        self.webSocket = task
        pingTask = Task { [weak self, weak task] in
            while !Task.isCancelled {
                try? await Task.sleep(nanoseconds: Self.pingInterval)
                guard !Task.isCancelled, let self, let task else { return }
                task.sendPing { [weak self] error in
                    if let error { self?.handleFailure(task, error) }
                }
            }
        }
        lock.unlock()

        task.resume()
        listen(task)
    }

    func disconnect() {
        lock.lock()
        let task = webSocket
        let session = self.session
        webSocket = nil
        self.session = nil
        pingTask?.cancel()
        pingTask = nil
        lock.unlock()

        task?.cancel(with: .normalClosure, reason: "User disconnected".data(using: .utf8))
        session?.finishTasksAndInvalidate()
    }

    // MARK: - Réception

    private func listen(_ task: URLSessionWebSocketTask) {
        task.receive { [weak self] result in
            guard let self else { return }
            switch result {
            case .failure(let error):
                self.handleFailure(task, error)
            case .success(let message):
                // OkHttp `onMessage(text)` : seuls les messages texte sont traités.
                if case .string(let text) = message { self.handleText(text) }
                self.listen(task)
            }
        }
    }

    private func handleText(_ text: String) {
        Self.tag.debug("Message WebSocket reçu: \(text, privacy: .private)")
        guard let data = text.data(using: .utf8) else { return }
        do {
            let notif = try decoder.decode(NotificationDto.self, from: data)
            onNotificationReceived(notif)
        } catch {
            Self.tag.warning("Erreur de parsing du message WebSocket: \(error.localizedDescription)")
        }
    }

    /// onFailure / onClosed : on libère la connexion (webSocket = null) si c'est bien la connexion courante.
    private func handleFailure(_ task: URLSessionWebSocketTask, _ error: Error) {
        Self.tag.warning("Notification WebSocket indisponible ou fermé: \(error.localizedDescription)")
        release(task)
    }

    private func release(_ task: URLSessionWebSocketTask) {
        lock.lock()
        guard webSocket === task else { lock.unlock(); return }
        let session = self.session
        webSocket = nil
        self.session = nil
        pingTask?.cancel()
        pingTask = nil
        lock.unlock()
        task.cancel(with: .goingAway, reason: nil)
        session?.finishTasksAndInvalidate()
    }

    // MARK: - URLSessionWebSocketDelegate

    func urlSession(_ session: URLSession, webSocketTask: URLSessionWebSocketTask,
                    didOpenWithProtocol proto: String?) {
        Self.tag.debug("WebSocket connecté avec succès")
    }

    func urlSession(_ session: URLSession, webSocketTask: URLSessionWebSocketTask,
                    didCloseWith closeCode: URLSessionWebSocketTask.CloseCode, reason: Data?) {
        let text = reason.flatMap { String(data: $0, encoding: .utf8) } ?? ""
        Self.tag.debug("WebSocket fermé: \(text)")
        release(webSocketTask)
    }
}
