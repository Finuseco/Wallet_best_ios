import Foundation

// Support de décodage tolérant, équivalent du comportement Moshi/Kotlin :
// champ absent ou null -> valeur par défaut ; types ambigus (Int/Double/String/Bool) acceptés.

/// Équivalent de `Any?` / `Any` côté Kotlin (valeur JSON dynamique).
enum JSONValue: Codable, Hashable {
    case null
    case bool(Bool)
    case number(Double)
    case string(String)
    case array([JSONValue])
    case object([String: JSONValue])

    init(from decoder: Decoder) throws {
        let c = try decoder.singleValueContainer()
        if c.decodeNil() { self = .null }
        else if let b = try? c.decode(Bool.self) { self = .bool(b) }
        else if let d = try? c.decode(Double.self) { self = .number(d) }
        else if let s = try? c.decode(String.self) { self = .string(s) }
        else if let a = try? c.decode([JSONValue].self) { self = .array(a) }
        else if let o = try? c.decode([String: JSONValue].self) { self = .object(o) }
        else { self = .null }
    }

    func encode(to encoder: Encoder) throws {
        var c = encoder.singleValueContainer()
        switch self {
        case .null: try c.encodeNil()
        case .bool(let b): try c.encode(b)
        case .number(let d): try c.encode(d)
        case .string(let s): try c.encode(s)
        case .array(let a): try c.encode(a)
        case .object(let o): try c.encode(o)
        }
    }

    /// Équivalent de `toString()` Kotlin (un nombre JSON est un Double : 5 -> "5.0").
    var stringValue: String {
        switch self {
        case .null: return "null"
        case .bool(let b): return b ? "true" : "false"
        case .number(let d): return String(d)
        case .string(let s): return s
        case .array(let a): return "[" + a.map { $0.stringValue }.joined(separator: ", ") + "]"
        case .object(let o): return "{" + o.map { "\($0.key)=\($0.value.stringValue)" }.joined(separator: ", ") + "}"
        }
    }

    var asString: String? { if case .string(let s) = self { return s }; return nil }
    var asObject: [String: JSONValue]? { if case .object(let o) = self { return o }; return nil }

    /// Port de `fun Any?.asOptionString(): String` (AgentModels.kt).
    func asOptionString() -> String {
        switch self {
        case .null: return ""
        case .string(let s): return s
        case .object(let m):
            for k in ["key", "code", "id", "name", "label", "value"] {
                if let v = m[k], v != .null { return v.stringValue }
            }
            return ""
        default: return stringValue
        }
    }
}

extension Optional where Wrapped == JSONValue {
    /// Port de `Any?.asOptionString()` pour un optionnel.
    func asOptionString() -> String {
        switch self {
        case .none: return ""
        case .some(let v): return v.asOptionString()
        }
    }
}

protocol LenientDecodable {
    static func lenient(_ decoder: Decoder) -> Self?
}

extension String: LenientDecodable {
    static func lenient(_ decoder: Decoder) -> String? {
        guard let c = try? decoder.singleValueContainer() else { return nil }
        if let s = try? c.decode(String.self) { return s }
        if let i = try? c.decode(Int64.self) { return String(i) }
        if let d = try? c.decode(Double.self) { return String(d) }
        if let b = try? c.decode(Bool.self) { return b ? "true" : "false" }
        return nil
    }
}

extension Double: LenientDecodable {
    static func lenient(_ decoder: Decoder) -> Double? {
        guard let c = try? decoder.singleValueContainer() else { return nil }
        if let d = try? c.decode(Double.self) { return d }
        if let s = try? c.decode(String.self) {
            return Double(s.trimmingCharacters(in: .whitespaces).replacingOccurrences(of: ",", with: "."))
        }
        if let b = try? c.decode(Bool.self) { return b ? 1 : 0 }
        return nil
    }
}

extension Int: LenientDecodable {
    static func lenient(_ decoder: Decoder) -> Int? {
        guard let c = try? decoder.singleValueContainer() else { return nil }
        if let i = try? c.decode(Int.self) { return i }
        if let d = try? c.decode(Double.self) { return Int(d) }
        if let s = try? c.decode(String.self) {
            let t = s.trimmingCharacters(in: .whitespaces)
            return Int(t) ?? Double(t).map { Int($0) }
        }
        return nil
    }
}

extension Int64: LenientDecodable {
    static func lenient(_ decoder: Decoder) -> Int64? {
        guard let c = try? decoder.singleValueContainer() else { return nil }
        if let i = try? c.decode(Int64.self) { return i }
        if let d = try? c.decode(Double.self) { return Int64(d) }
        if let s = try? c.decode(String.self) {
            let t = s.trimmingCharacters(in: .whitespaces)
            return Int64(t) ?? Double(t).map { Int64($0) }
        }
        return nil
    }
}

extension Bool: LenientDecodable {
    static func lenient(_ decoder: Decoder) -> Bool? {
        guard let c = try? decoder.singleValueContainer() else { return nil }
        if let b = try? c.decode(Bool.self) { return b }
        if let i = try? c.decode(Int.self) { return i != 0 }
        if let s = try? c.decode(String.self) {
            switch s.lowercased() {
            case "true", "1", "yes", "oui": return true
            case "false", "0", "no", "non": return false
            default: return nil
            }
        }
        return nil
    }
}

extension KeyedDecodingContainer {
    /// Clé présente dans le JSON (même avec valeur null).
    func has(_ key: Key) -> Bool { contains(key) }

    /// Décodage tolérant : nil si clé absente, null ou de type incompatible.
    func lv<T: Decodable>(_ key: Key, _ type: T.Type) -> T? {
        guard contains(key) else { return nil }
        if (try? decodeNil(forKey: key)) == true { return nil }
        guard let d = try? superDecoder(forKey: key) else { return nil }
        if let l = T.self as? LenientDecodable.Type {
            return l.lenient(d) as? T
        }
        return try? T(from: d)
    }

    /// Champ requis (Kotlin sans valeur par défaut) : lève keyNotFound si absent/illisible.
    func req<T: Decodable>(_ key: Key, _ type: T.Type) throws -> T {
        if let v = lv(key, type) { return v }
        throw DecodingError.keyNotFound(key, DecodingError.Context(
            codingPath: codingPath, debugDescription: "Champ requis manquant ou invalide : \(key.stringValue)"))
    }
}
