import Foundation

/// A lossless, read-only inventory of a legacy React workspace.
/// Every top-level key is represented, including keys unknown to this build.
public struct MyLifeOSWorkspaceImportReview: Equatable, Sendable {
    public struct Field: Equatable, Sendable {
        public let key: String
        public let kind: String
        public let itemCount: Int?
        public let preview: String
        public let isSourceAudited: Bool
    }

    public struct Area: Equatable, Sendable {
        public let key: String
        public let recordCount: Int
        public let isPresent: Bool
    }

    public let fields: [Field]
    public let areas: [Area]
    public let missingAuditedKeys: Set<String>
    public let unrecognizedKeys: Set<String>

    public init(payload: MyLifeOSWorkspacePayload) {
        fields = payload.fields.keys.sorted().compactMap { key in
            guard let value = payload.fields[key] else { return nil }
            let kind: String
            let itemCount: Int?
            let preview: String
            switch value {
            case .array(let values):
                kind = "Array"
                itemCount = values.count
                preview = "\(values.count) items"
            case .object(let values):
                kind = "Object"
                itemCount = values.count
                preview = "\(values.count) properties"
            case .string(let value):
                kind = "String"
                itemCount = nil
                preview = Self.preview(value)
            case .integer(let value):
                kind = "Integer"
                itemCount = nil
                preview = String(value)
            case .number(let value):
                kind = "Number"
                itemCount = nil
                preview = String(value)
            case .bool(let value):
                kind = "Boolean"
                itemCount = nil
                preview = String(value)
            case .null:
                kind = "Null"
                itemCount = nil
                preview = "null"
            }
            return Field(
                key: key,
                kind: kind,
                itemCount: itemCount,
                preview: preview,
                isSourceAudited: MyLifeOSWorkspacePayload.sourceAuditedKeys.contains(key)
            )
        }

        let collectionKeys: [String] = [
            "races", "savedRecipes", "trips", "travelPlaces", "pantry",
            "groceryItems", "tasks", "habits", "notes", "priorities",
            "schedule", "bills", "weeklyMeals", "events", "photos",
            "stickers", "tarotJournal", "tradingJournal", "tradingVideos",
            "widgets", "navOrder", "hiddenNav"
        ]
        areas = collectionKeys.map { key in
            guard let value = payload.fields[key] else {
                return Area(key: key, recordCount: 0, isPresent: false)
            }
            if case .array(let values) = value {
                return Area(key: key, recordCount: values.count, isPresent: true)
            }
            return Area(key: key, recordCount: 0, isPresent: true)
        }
        missingAuditedKeys = payload.missingAuditedKeys
        unrecognizedKeys = payload.unrecognizedKeys
    }

    public var totalCollectionRecords: Int {
        areas.reduce(0) { $0 + $1.recordCount }
    }

    private static func preview(_ value: String) -> String {
        let compact = value.replacingOccurrences(of: "\n", with: " ").trimmingCharacters(in: .whitespacesAndNewlines)
        return compact.count > 72 ? String(compact.prefix(72)) + "…" : compact
    }
}
    private static func nativeArea(for key: String) -> String {
        let destinations: [String: String] = [
            "races": "Running & fitness", "savedRecipes": "Recipes",
            "trips": "Travel", "travelPlaces": "Travel", "pantry": "Groceries",
            "groceryItems": "Groceries", "tasks": "Tasks", "habits": "Goals & habits",
            "notes": "Notes", "priorities": "Today", "water": "Health & fitness",
            "savings": "Money", "goal": "Money", "miles": "Health & fitness",
            "zodiac": "Tarot & horoscope", "bottom": "Appearance",
            "schedule": "Planner", "bills": "Money", "weeklyMeals": "Recipes",
            "events": "Planner", "photos": "Personal", "stickers": "Personal",
            "tarotJournal": "Tarot & horoscope", "tradingJournal": "Trading",
            "tradingVideos": "Trading", "theme": "Appearance", "layout": "Appearance",
            "animalPrint": "Appearance", "widgets": "Dashboard", "navOrder": "Navigation",
            "hiddenNav": "Navigation", "updatedAt": "Metadata"
        ]
        return destinations[key] ?? "Retain verbatim · not yet mapped"
    }

