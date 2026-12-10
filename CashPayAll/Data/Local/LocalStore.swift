import Foundation
import Combine

/// Port de CashPayDao.kt + CashPayDatabase.kt (Room) : stockage Codable JSON dans Application Support,
/// thread-safe. Les `Flow<...>` Kotlin deviennent des `AnyPublisher<..., Never>` (valeur courante émise
/// à l'abonnement, puis à chaque modification) ; les `suspend fun` deviennent des `async`.
/// Le jeton de session est conservé dans le Keychain via `SessionStore`.
final class LocalStore {
    static let shared = LocalStore()

    private struct Snapshot: Codable {
        var countries: [CountryEntity] = []
        var userProfile: [UserProfileEntity] = []
        var session: SessionEntity?
        var transactions: [TransactionEntity] = []
        var notifications: [NotificationEntity] = []
        var nextTransactionId: Int64 = 1
    }

    private let lock = NSLock()
    private var data = Snapshot()
    private let fileURL: URL
    private let sessionStore = SessionStore.shared

    private let countriesSubject = CurrentValueSubject<[CountryEntity], Never>([])
    private let profileSubject = CurrentValueSubject<UserProfileEntity?, Never>(nil)
    private let sessionSubject = CurrentValueSubject<SessionEntity?, Never>(nil)
    private let transactionsSubject = CurrentValueSubject<[TransactionEntity], Never>([])
    private let notificationsSubject = CurrentValueSubject<[NotificationEntity], Never>([])

    init(fileName: String = "cashpay_database.json") {
        let fm = FileManager.default
        let dir = (try? fm.url(for: .applicationSupportDirectory, in: .userDomainMask,
                               appropriateFor: nil, create: true)) ?? fm.temporaryDirectory
        fileURL = dir.appendingPathComponent(fileName)
        if let raw = try? Data(contentsOf: fileURL),
           let snap = try? JSONDecoder().decode(Snapshot.self, from: raw) {
            data = snap
        }
        publishAll()
    }

    // MARK: - Interne

    private func sync<T>(_ body: () -> T) -> T {
        lock.lock(); defer { lock.unlock() }
        return body()
    }

    /// Doit être appelé sous verrou. Écrit le fichier (sans jeton) et publie les tables.
    private func commitLocked() {
        var toWrite = data
        toWrite.session?.sessionToken = nil
        if let raw = try? JSONEncoder().encode(toWrite) {
            try? raw.write(to: fileURL, options: [.atomic, .completeFileProtectionUntilFirstUserAuthentication])
        }
        publishAllLocked()
    }

    private func sessionLocked() -> SessionEntity? {
        guard var s = data.session, s.id == 1 else { return nil }
        s.sessionToken = sessionStore.token
        return s
    }

    private func sortedCountries() -> [CountryEntity] { data.countries.sorted { $0.name < $1.name } }
    private func sortedTransactions() -> [TransactionEntity] { data.transactions.sorted { $0.id > $1.id } }
    private func sortedNotifications() -> [NotificationEntity] { data.notifications.sorted { $0.id > $1.id } }
    private func firstProfile() -> UserProfileEntity? { data.userProfile.min { $0.id < $1.id } }

    private func publishAll() { lock.lock(); publishAllLocked(); lock.unlock() }

    private func publishAllLocked() {
        countriesSubject.send(sortedCountries())
        profileSubject.send(firstProfile())
        sessionSubject.send(sessionLocked())
        transactionsSubject.send(sortedTransactions())
        notificationsSubject.send(sortedNotifications())
    }

    // MARK: - Countries

    /// SELECT * FROM countries ORDER BY name ASC
    func getAllCountries() -> AnyPublisher<[CountryEntity], Never> { countriesSubject.eraseToAnyPublisher() }

    func insertCountries(_ countries: [CountryEntity]) async {
        sync {
            for c in countries {
                if let i = data.countries.firstIndex(where: { $0.code == c.code }) { data.countries[i] = c }
                else { data.countries.append(c) }
            }
            commitLocked()
        }
    }

    func getCountryCount() async -> Int { sync { data.countries.count } }

    // MARK: - Profile

    func getUserProfile() -> AnyPublisher<UserProfileEntity?, Never> { profileSubject.eraseToAnyPublisher() }

    func getUserProfileOnce() async -> UserProfileEntity? { sync { firstProfile() } }

    func insertUserProfile(_ profile: UserProfileEntity) async {
        sync {
            if let i = data.userProfile.firstIndex(where: { $0.id == profile.id }) { data.userProfile[i] = profile }
            else { data.userProfile.append(profile) }
            commitLocked()
        }
    }

    func updateUserProfile(_ profile: UserProfileEntity) async {
        sync {
            if let i = data.userProfile.firstIndex(where: { $0.id == profile.id }) {
                data.userProfile[i] = profile
                commitLocked()
            }
        }
    }

    func clearUserProfile() async {
        sync { data.userProfile.removeAll(); commitLocked() }
    }

    // MARK: - Session

    func getSession() -> AnyPublisher<SessionEntity?, Never> { sessionSubject.eraseToAnyPublisher() }

    func getSessionOnce() async -> SessionEntity? { sync { sessionLocked() } }

    func saveSession(_ session: SessionEntity) async {
        sync {
            var s = session
            s.id = 1
            sessionStore.token = s.sessionToken
            data.session = s
            commitLocked()
        }
    }

    func updateBiometric(_ enabled: Bool) async {
        sync {
            if data.session != nil {
                data.session?.biometricEnabled = enabled
                commitLocked()
            }
        }
    }

    func clearSession() async {
        sync {
            data.session = nil
            sessionStore.token = nil
            commitLocked()
        }
    }

    // MARK: - Transactions

    func getTransactions() -> AnyPublisher<[TransactionEntity], Never> { transactionsSubject.eraseToAnyPublisher() }

    private func upsertTransactionLocked(_ t: TransactionEntity) {
        var t = t
        if t.id == 0 { // autoGenerate
            t.id = max(data.nextTransactionId, (data.transactions.map { $0.id }.max() ?? 0) + 1)
        }
        data.nextTransactionId = max(data.nextTransactionId, t.id + 1)
        if let i = data.transactions.firstIndex(where: { $0.id == t.id }) { data.transactions[i] = t }
        else { data.transactions.append(t) }
    }

    func insertTransaction(_ transaction: TransactionEntity) async {
        sync { upsertTransactionLocked(transaction); commitLocked() }
    }

    func insertTransactions(_ transactions: [TransactionEntity]) async {
        sync { transactions.forEach { upsertTransactionLocked($0) }; commitLocked() }
    }

    func clearTransactions() async {
        sync { data.transactions.removeAll(); commitLocked() }
    }

    // MARK: - Notifications

    func getNotifications() -> AnyPublisher<[NotificationEntity], Never> { notificationsSubject.eraseToAnyPublisher() }

    private func upsertNotificationLocked(_ n: NotificationEntity) {
        if let i = data.notifications.firstIndex(where: { $0.id == n.id }) { data.notifications[i] = n }
        else { data.notifications.append(n) }
    }

    func insertNotification(_ notification: NotificationEntity) async {
        sync { upsertNotificationLocked(notification); commitLocked() }
    }

    func insertNotifications(_ notifications: [NotificationEntity]) async {
        sync { notifications.forEach { upsertNotificationLocked($0) }; commitLocked() }
    }

    func markNotificationRead(_ id: Int64) async {
        sync {
            if let i = data.notifications.firstIndex(where: { $0.id == id }) {
                data.notifications[i].read = true
                commitLocked()
            }
        }
    }

    func markAllNotificationsRead() async {
        sync {
            for i in data.notifications.indices { data.notifications[i].read = true }
            commitLocked()
        }
    }

    func clearNotifications() async {
        sync { data.notifications.removeAll(); commitLocked() }
    }
}

/// Alias : même nom que l'interface Room.
typealias CashPayDao = LocalStore

/// Port de CashPayDatabase.kt.
final class CashPayDatabase {
    private static let instance = CashPayDatabase()
    private let dao = LocalStore.shared
    private init() {}

    static func getDatabase() -> CashPayDatabase { instance }
    func cashPayDao() -> CashPayDao { dao }
}
