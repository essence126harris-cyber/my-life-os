import Foundation

/// Read-only review of a legacy React workspace before any native import.
///
/// This model intentionally does not create defaults, transform record IDs,
/// discard fields, or write to a store/backend. It lets the UI show exactly
/// what the source payload contains before a separately approved migration.
public struct MyLifeOSWorkspaceImportReview: Equatable, Sendable {
    public struct Area: Equatable, Sendable {
        public let key: String
        public let recordCount: Int
        public let isPresent: Bool
    }

    public let areas: [Area]
    public let missingAuditedKeys: Set<String>
    public let unrecognizedKeys: Set<String>

    public init(payload: MyLifeOSWorkspacePayload) {
        let collectionKeys: [String] = [
            "races", "savedRecipes", "trips", "travelPlaces", "pantry",
            "groceryItems", "tasks", "habits", "notes", "priorities",
            "schedule", "bills", "weeklyMeals", "events", "photos",
            "stickers", "tarotJournal", "tradingJournal", "tradingVideos",
            "widgets", "navOrder", "hiddenNav"
        ]
        self.areas = collectionKeys.map { key in
            guard let value = payload.fields[key] else {
                return Area(key: key, recordCount: 0, isPresent: false)
            }
            if case .array(let values) = value {
                return Area(key: key, recordCount: values.count, isPresent: true)
            }
            // Some legacy scalar fields (for example pantry/savings) are
            // intentionally not coerced into arrays during a review.
            return Area(key: key, recordCount: 1, isPresent: true)
        }
        self.missingAuditedKeys = payload.missingAuditedKeys
        self.unrecognizedKeys = payload.unrecognizedKeys
    }

    public var totalCollectionRecords: Int {
        areas.reduce(0) { $0 + $1.recordCount }
    }
}
