import Foundation

/// A lossless JSON value used by the native migration scaffold.
///
/// Keeping arbitrary JSON values (rather than decoding the web workspace into
/// a narrower set of Swift properties) allows older native builds to retain
/// fields added by newer web builds.
public enum MyLifeOSJSONValue: Codable, Equatable {
    case object([String: MyLifeOSJSONValue])
    case array([MyLifeOSJSONValue])
    case string(String)
    case integer(Int64)
    case number(Double)
    case bool(Bool)
    case null

    public init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        if container.decodeNil() {
            self = .null
        } else if let value = try? container.decode(Bool.self) {
            self = .bool(value)
        } else if let value = try? container.decode(Int64.self) {
            // Preserve integral JSON values exactly; converting every number to
            // Double can silently round integers above 2^53.
            self = .integer(value)
        } else if let value = try? container.decode(Double.self) {
            self = .number(value)
        } else if let value = try? container.decode(String.self) {
            self = .string(value)
        } else if let value = try? container.decode([MyLifeOSJSONValue].self) {
            self = .array(value)
        } else if let value = try? container.decode([String: MyLifeOSJSONValue].self) {
            self = .object(value)
        } else {
            throw DecodingError.dataCorruptedError(
                in: container,
                debugDescription: "Unsupported JSON value"
            )
        }
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        switch self {
        case .object(let value): try container.encode(value)
        case .array(let value): try container.encode(value)
        case .string(let value): try container.encode(value)
        case .integer(let value): try container.encode(value)
        case .number(let value): try container.encode(value)
        case .bool(let value): try container.encode(value)
        case .null: try container.encodeNil()
        }
    }
}

/// Read-only transport model for the existing My Life OS workspace.
///
/// This intentionally stores the complete top-level JSON object as-is.
/// It does not add schemaVersion, normalize defaults, merge records, or write
/// to the backend. Those operations require a separately reviewed migration.
public struct MyLifeOSWorkspacePayload: Codable, Equatable {
    public var fields: [String: MyLifeOSJSONValue]

    public init(fields: [String: MyLifeOSJSONValue]) {
        self.fields = fields
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        fields = try container.decode([String: MyLifeOSJSONValue].self)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        try container.encode(fields)
    }

    /// Keys observed in the source-audited React Workspace type.
    /// This list is descriptive only; unlisted keys remain preserved in fields.
    public static let sourceAuditedKeys: Set<String> = [
        "races", "savedRecipes", "trips", "travelPlaces", "pantry",
        "groceryItems", "tasks", "habits", "notes", "priorities",
        "water", "savings", "goal", "miles", "zodiac", "bottom",
        "schedule", "bills", "weeklyMeals", "events", "photos",
        "stickers", "tarotJournal", "tradingJournal", "tradingVideos",
        "theme", "layout", "animalPrint", "widgets", "navOrder",
        "hiddenNav", "updatedAt"
    ]

    /// Reports source-audited keys absent from a payload without inserting defaults.
    public var missingAuditedKeys: Set<String> {
        Self.sourceAuditedKeys.subtracting(fields.keys)
    }

    /// Reports keys not in the audited list; callers must retain these.
    public var unrecognizedKeys: Set<String> {
        Set(fields.keys).subtracting(Self.sourceAuditedKeys)
    }
}
