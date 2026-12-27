import Foundation

/// A field-by-field, read-only manifest of exactly what a legacy workspace contains.
/// The payload itself remains the import source; this type never transforms or writes it.
public struct MyLifeOSWorkspaceImportReview: Equatable, Sendable {
    public enum FieldKind: String, Equatable, Sendable {
        case collection
        case scalar
        case configuration
        case unknown
    }

    public struct Field: Equatable, Sendable, Identifiable {
        public let key: String
        public let kind: FieldKind
        public let valueType: String
        public let recordCount: Int?
        public let isPresent: Bool
        /// Exact JSON value from the source payload, encoded without normalization.
        public let sourceJSON: String?
        public var id: String { key }
    }

    public let fields: [Field]
    public let missingAuditedKeys: Set<String>
    public let unrecognizedKeys: Set<String>

    public init(payload: MyLifeOSWorkspacePayload) {
        let collections: Set<String> = [
            "races", "savedRecipes", "trips", "travelPlaces", "pantry",
            "groceryItems", "tasks", "habits", "notes", "priorities",
            "schedule", "bills", "weeklyMeals", "events", "photos",
            "stickers", "tarotJournal", "tradingJournal", "tradingVideos",
            "widgets", "navOrder", "hiddenNav"
        ]
        let configurations: Set<String> = [
            "zodiac", "bottom", "theme", "layout", "animalPrint", "updatedAt"
        ]
        let orderedKeys = MyLifeOSWorkspacePayload.sourceAuditedKeys.sorted()
            + payload.unrecognizedKeys.sorted()

        self.fields = orderedKeys.map { key in
            guard let value = payload.fields[key] else {
                return Field(key: key, kind: .scalar, valueType: "Missing",
                             recordCount: nil, isPresent: false, sourceJSON: nil)
            }
            let kind: FieldKind = collections.contains(key) ? .collection
                : (configurations.contains(key) ? .configuration
                : (MyLifeOSWorkspacePayload.sourceAuditedKeys.contains(key) ? .scalar : .unknown))
            let type: String
            let count: Int?
            switch value {
            case .object(let object):
                type = "Object"; count = kind == .collection ? 1 : nil
                _ = object
            case .array(let values):
                type = "Array"; count = values.count
            case .string: type = "String"; count = nil
            case .integer: type = "Integer"; count = nil
            case .number: type = "Number"; count = nil
            case .bool: type = "Boolean"; count = nil
            case .null: type = "Null"; count = nil
            }
            let data = try? JSONEncoder().encode(value)
            let json = data.flatMap { String(data: $0, encoding: .utf8) }
            return Field(key: key, kind: kind, valueType: type,
                         recordCount: count, isPresent: true, sourceJSON: json)
        }
        self.missingAuditedKeys = payload.missingAuditedKeys
        self.unrecognizedKeys = payload.unrecognizedKeys
    }

    public var collectionFields: [Field] { fields.filter { $0.kind == .collection } }
    public var nonCollectionFields: [Field] { fields.filter { $0.kind != .collection } }
    public var totalCollectionRecords: Int {
        collectionFields.reduce(0) { $0 + ($1.recordCount ?? 0) }
    }
    public var presentFieldCount: Int { fields.filter(\.isPresent).count }
    public var missingFieldCount: Int { fields.filter { !$0.isPresent }.count }
}
