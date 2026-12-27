import Foundation

/// Read-only field inventory for the original React workspace.
/// The payload remains the authoritative import object; this view never mutates it.
public struct MyLifeOSWorkspaceImportReview: Equatable, Sendable {
    public enum FieldKind: String, Equatable, Sendable { case collection, scalar, configuration, unknown }
    public struct Field: Equatable, Sendable, Identifiable {
        public let key: String
        public let kind: FieldKind
        public let nativeArea: String
        public let valueType: String
        public let recordCount: Int?
        public let isPresent: Bool
        public let sourceJSON: String?
        public var id: String { key }
    }
    public let fields: [Field]
    public let missingAuditedKeys: Set<String>
    public let unrecognizedKeys: Set<String>

    public init(payload: MyLifeOSWorkspacePayload) {
        let collections: Set<String> = ["races","savedRecipes","trips","travelPlaces","pantry","groceryItems","tasks","habits","notes","priorities","schedule","bills","weeklyMeals","events","photos","stickers","tarotJournal","tradingJournal","tradingVideos","widgets","navOrder","hiddenNav"]
        let configurations: Set<String> = ["zodiac","bottom","theme","layout","animalPrint","updatedAt"]
        let destinations: [String: String] = [
            "races":"Running & fitness","savedRecipes":"Recipes","trips":"Travel","travelPlaces":"Travel",
            "pantry":"Groceries","groceryItems":"Groceries","tasks":"Tasks & planner","habits":"Goals & habits",
            "notes":"Notes","priorities":"Dashboard","water":"Wellness","savings":"Money","goal":"Money",
            "miles":"Running & fitness","zodiac":"Tarot & horoscope","bottom":"Navigation","schedule":"Planner",
            "bills":"Money","weeklyMeals":"Meal planner","events":"Planner","photos":"Scrapbook","stickers":"Scrapbook",
            "tarotJournal":"Tarot & horoscope","tradingJournal":"Trading journal","tradingVideos":"Trading resources",
            "theme":"Appearance","layout":"Appearance","animalPrint":"Appearance","widgets":"Dashboard",
            "navOrder":"Navigation","hiddenNav":"Navigation","updatedAt":"Workspace metadata"
        ]
        fields = MyLifeOSWorkspacePayload.sourceAuditedKeys.union(payload.unrecognizedKeys).sorted().map { key in
            guard let value = payload.fields[key] else {
                return Field(key:key,kind:.scalar,nativeArea:destinations[key] ?? "Unmapped legacy field",valueType:"Missing",recordCount:nil,isPresent:false,sourceJSON:nil)
            }
            let kind: FieldKind = collections.contains(key) ? .collection : (configurations.contains(key) ? .configuration : (MyLifeOSWorkspacePayload.sourceAuditedKeys.contains(key) ? .scalar : .unknown))
            let type: String
            let count: Int?
            switch value {
            case .object: type="Object"; count=kind == .collection ? 1 : nil
            case .array(let values): type="Array"; count=values.count
            case .string: type="String"; count=nil
            case .integer: type="Integer"; count=nil
            case .number: type="Number"; count=nil
            case .bool: type="Boolean"; count=nil
            case .null: type="Null"; count=nil
            }
            let json = (try? JSONEncoder().encode(value)).flatMap { String(data:$0,encoding:.utf8) }
            return Field(key:key,kind:kind,nativeArea:destinations[key] ?? "Unmapped legacy field",valueType:type,recordCount:count,isPresent:true,sourceJSON:json)
        }
        missingAuditedKeys = payload.missingAuditedKeys
        unrecognizedKeys = payload.unrecognizedKeys
    }
    public var collectionFields: [Field] { fields.filter { $0.kind == .collection } }
    public var nonCollectionFields: [Field] { fields.filter { $0.kind != .collection } }
    public var totalCollectionRecords: Int { collectionFields.reduce(0) { $0 + ($1.recordCount ?? 0) } }
    public var presentFieldCount: Int { fields.filter(\.isPresent).count }
    public var missingFieldCount: Int { fields.filter { !$0.isPresent }.count }
}
