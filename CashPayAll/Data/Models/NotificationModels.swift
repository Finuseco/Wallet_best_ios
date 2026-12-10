import Foundation

// Port de data/model/NotificationModels.kt (généré depuis les sources Kotlin, noms de types/propriétés/clés JSON identiques).
// Convention : propriété Kotlin nullable => Optional ; non-null avec valeur par défaut => valeur par défaut appliquée au décodage ;
// non-null sans défaut => requis. Décodage tolérant (Int/Double/String/Bool ambigus) via ModelSupport.

struct NotificationDto: Codable, Hashable, Identifiable {
    var id: Int64
    var title: String?
    var description: String?
    var timestamp: String?
    var read: Bool
    var type: String?
    var link: String?

    enum CodingKeys: String, CodingKey {
        case id
        case title
        case description
        case timestamp
        case read
        case type
        case link
    }

    init(id: Int64 = 0, title: String? = "", description: String? = "", timestamp: String? = "", read: Bool = false, type: String? = "general", link: String? = nil) {
        self.id = id
        self.title = title
        self.description = description
        self.timestamp = timestamp
        self.read = read
        self.type = type
        self.link = link
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = c.lv(.id, Int64.self) ?? 0
        title = c.has(.title) ? c.lv(.title, String.self) : ""
        description = c.has(.description) ? c.lv(.description, String.self) : ""
        timestamp = c.has(.timestamp) ? c.lv(.timestamp, String.self) : ""
        read = c.lv(.read, Bool.self) ?? false
        type = c.has(.type) ? c.lv(.type, String.self) : "general"
        link = c.lv(.link, String.self)
    }
}

struct NotificationsResponse: Codable, Hashable {
    var success: Bool
    var count: Int
    var notifications: [NotificationDto]
    var error: String?

    enum CodingKeys: String, CodingKey {
        case success
        case count
        case notifications
        case error
    }

    init(success: Bool, count: Int = 0, notifications: [NotificationDto] = [], error: String? = nil) {
        self.success = success
        self.count = count
        self.notifications = notifications
        self.error = error
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        success = try c.req(.success, Bool.self)
        count = c.lv(.count, Int.self) ?? 0
        notifications = c.lv(.notifications, [NotificationDto].self) ?? []
        error = c.lv(.error, String.self)
    }
}

struct MarkReadResponse: Codable, Hashable {
    var success: Bool
    var notificationId: Int64?
    var read: Bool?
    var error: String?

    enum CodingKeys: String, CodingKey {
        case success
        case notificationId
        case read
        case error
    }

    init(success: Bool, notificationId: Int64? = nil, read: Bool? = nil, error: String? = nil) {
        self.success = success
        self.notificationId = notificationId
        self.read = read
        self.error = error
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        success = try c.req(.success, Bool.self)
        notificationId = c.lv(.notificationId, Int64.self)
        read = c.lv(.read, Bool.self)
        error = c.lv(.error, String.self)
    }
}

struct MarkReadAllResponse: Codable, Hashable {
    var success: Bool
    var readAll: Bool?
    var error: String?

    enum CodingKeys: String, CodingKey {
        case success
        case readAll
        case error
    }

    init(success: Bool, readAll: Bool? = nil, error: String? = nil) {
        self.success = success
        self.readAll = readAll
        self.error = error
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        success = try c.req(.success, Bool.self)
        readAll = c.lv(.readAll, Bool.self)
        error = c.lv(.error, String.self)
    }
}
