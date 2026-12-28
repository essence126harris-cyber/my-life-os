import Foundation
import Supabase

/// The cloud representation of the native Tasks and Notes workspace.
/// Keep this envelope versioned so future sections can be added without
/// discarding fields written by newer app versions.
public struct NativeWorkspaceSnapshot: Codable, Equatable, Sendable {
    public var schemaVersion: Int
    public var tasks: [NativeTask]
    public var notes: [NativeNote]
    public var schedule: [NativeScheduleItem]
    public var calendarEntries: [NativeCalendarEntry]
    public var bills: [NativeBill]
    public var savings: NativeSavingsRecord
    public var wellness: NativeWellnessRecord?
    public var completedHabitIDs: Set<String>
    public var habitDay: String?
    public var habits: [NativeHabit]
    public var habitCompletionHistory: [String: [UUID]]
    var unknownFields: [String: NativeJSONValue]

    public init(
        schemaVersion: Int = 3,
        tasks: [NativeTask] = [],
        notes: [NativeNote] = [],
        schedule: [NativeScheduleItem] = [],
        calendarEntries: [NativeCalendarEntry] = [],
        bills: [NativeBill] = [],
        savings: NativeSavingsRecord = NativeSavingsRecord(),
        wellness: NativeWellnessRecord? = nil,
        completedHabitIDs: Set<String> = [],
        habitDay: String? = nil,
        habits: [NativeHabit] = [],
        habitCompletionHistory: [String: [UUID]] = [:]
    ) {
        self.schemaVersion = schemaVersion
        self.tasks = tasks
        self.notes = notes
        self.schedule = schedule
        self.calendarEntries = calendarEntries
        self.bills = bills
        self.savings = savings
        self.wellness = wellness
        self.completedHabitIDs = completedHabitIDs
        self.habitDay = habitDay
        self.habits = habits
        self.habitCompletionHistory = habitCompletionHistory
        self.unknownFields = [:]
    }

    private enum CodingKeys: String, CodingKey, CaseIterable {
        case schemaVersion, tasks, notes, schedule, calendarEntries, bills, savings, wellness, completedHabitIDs, habitDay, habits, habitCompletionHistory
    }

    private struct DynamicKey: CodingKey {
        let stringValue: String
        let intValue: Int?
        init?(stringValue: String) { self.stringValue = stringValue; self.intValue = nil }
        init?(intValue: Int) { self.stringValue = String(intValue); self.intValue = intValue }
    }

    public init(from decoder: Decoder) throws {
        let values = try decoder.container(keyedBy: CodingKeys.self)
        schemaVersion = try values.decodeIfPresent(Int.self, forKey: .schemaVersion) ?? 1
        tasks = try values.decodeIfPresent([NativeTask].self, forKey: .tasks) ?? []
        notes = try values.decodeIfPresent([NativeNote].self, forKey: .notes) ?? []
        schedule = try values.decodeIfPresent([NativeScheduleItem].self, forKey: .schedule) ?? []
        calendarEntries = try values.decodeIfPresent([NativeCalendarEntry].self, forKey: .calendarEntries) ?? []
        bills = try values.decodeIfPresent([NativeBill].self, forKey: .bills) ?? []
        savings = try values.decodeIfPresent(NativeSavingsRecord.self, forKey: .savings) ?? NativeSavingsRecord()
        wellness = try values.decodeIfPresent(NativeWellnessRecord.self, forKey: .wellness)
        completedHabitIDs = try values.decodeIfPresent(Set<String>.self, forKey: .completedHabitIDs) ?? []
        habitDay = try values.decodeIfPresent(String.self, forKey: .habitDay)
        habits = try values.decodeIfPresent([NativeHabit].self, forKey: .habits) ?? []
        habitCompletionHistory = try values.decodeIfPresent([String: [UUID]].self, forKey: .habitCompletionHistory) ?? [:]

        let dynamic = try decoder.container(keyedBy: DynamicKey.self)
        let known = Set(CodingKeys.allCases.map(\.rawValue))
        var extras: [String: NativeJSONValue] = [:]
        for key in dynamic.allKeys where !known.contains(key.stringValue) {
            extras[key.stringValue] = try dynamic.decode(NativeJSONValue.self, forKey: key)
        }
        unknownFields = extras
    }

    public func encode(to encoder: Encoder) throws {
        var values = encoder.container(keyedBy: DynamicKey.self)
        func key(_ name: String) -> DynamicKey { DynamicKey(stringValue: name)! }
        try values.encode(schemaVersion, forKey: key(CodingKeys.schemaVersion.rawValue))
        try values.encode(tasks, forKey: key(CodingKeys.tasks.rawValue))
        try values.encode(notes, forKey: key(CodingKeys.notes.rawValue))
        try values.encode(schedule, forKey: key(CodingKeys.schedule.rawValue))
        try values.encode(calendarEntries, forKey: key(CodingKeys.calendarEntries.rawValue))
        try values.encode(bills, forKey: key(CodingKeys.bills.rawValue))
        try values.encode(savings, forKey: key(CodingKeys.savings.rawValue))
        try values.encodeIfPresent(wellness, forKey: key(CodingKeys.wellness.rawValue))
        try values.encode(completedHabitIDs, forKey: key(CodingKeys.completedHabitIDs.rawValue))
        try values.encodeIfPresent(habitDay, forKey: key(CodingKeys.habitDay.rawValue))
        try values.encode(habits, forKey: key(CodingKeys.habits.rawValue))
        try values.encode(habitCompletionHistory, forKey: key(CodingKeys.habitCompletionHistory.rawValue))
        for (name, value) in unknownFields where !CodingKeys.allCases.map(\.rawValue).contains(name) {
            try values.encode(value, forKey: key(name))
        }
    }
}

public struct NativeWorkspaceRevision: Sendable, Equatable {
    public let revision: Int
    public let updatedAt: Date
    public let snapshot: NativeWorkspaceSnapshot
}

public enum NativeWorkspaceRepositoryError: Error, Equatable {
    case workspaceNotFound
    case invalidWorkspacePayload
    case unexpectedSaveResponse
}

/// Persistence boundary. The UI/store can remain offline-first and only
/// synchronize after a valid Supabase session is available.
public protocol NativeWorkspaceRepository: Sendable {
    func fetch(userID: UUID) async throws -> NativeWorkspaceRevision
    func save(_ snapshot: NativeWorkspaceSnapshot, userID: UUID, expectedRevision: Int) async throws -> NativeWorkspaceRevision
}

enum NativeJSONValue: Codable, Equatable, Sendable {
    case object([String: NativeJSONValue])
    case array([NativeJSONValue])
    case string(String)
    case integer(Int)
    case number(Double)
    case bool(Bool)
    case null

    init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        if container.decodeNil() { self = .null }
        else if let value = try? container.decode(Bool.self) { self = .bool(value) }
        else if let value = try? container.decode(Int.self) { self = .integer(value) }
        else if let value = try? container.decode(Double.self) { self = .number(value) }
        else if let value = try? container.decode(String.self) { self = .string(value) }
        else if let value = try? container.decode([NativeJSONValue].self) { self = .array(value) }
        else { self = .object(try container.decode([String: NativeJSONValue].self)) }
    }

    func encode(to encoder: Encoder) throws {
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

    static func object<Value: Encodable>(from value: Value) throws -> [String: NativeJSONValue] {
        let data = try JSONEncoder().encode(value)
        return try JSONDecoder().decode([String: NativeJSONValue].self, from: data)
    }

    func decode<Value: Decodable>(_ type: Value.Type) throws -> Value {
        try JSONDecoder().decode(type, from: JSONEncoder().encode(self))
    }
}

private struct WorkspaceRow: Decodable {
    let data: [String: NativeJSONValue]
    let revision: Int
    let updatedAt: Date

    enum CodingKeys: String, CodingKey {
        case data
        case revision
        case updatedAt = "updated_at"
    }
}

private struct SaveWorkspaceParameters: Encodable {
    let pData: [String: NativeJSONValue]
    let pExpectedRevision: Int

    enum CodingKeys: String, CodingKey {
        case pData = "p_data"
        case pExpectedRevision = "p_expected_revision"
    }
}

private struct SaveWorkspaceResult: Decodable {
    let savedData: [String: NativeJSONValue]
    let savedRevision: Int
    let savedUpdatedAt: Date

    enum CodingKeys: String, CodingKey {
        case savedData = "saved_data"
        case savedRevision = "saved_revision"
        case savedUpdatedAt = "saved_updated_at"
    }
}

/// Uses the signed-in Supabase session. The SQL RPC derives user ownership
/// from auth.uid(); the client-supplied UUID is used only to scope reads.
public final class SupabaseNativeWorkspaceRepository: NativeWorkspaceRepository, @unchecked Sendable {
    private let client: SupabaseClient

    public init(client: SupabaseClient) {
        self.client = client
    }

    public func fetch(userID: UUID) async throws -> NativeWorkspaceRevision {
        let response = try await client
            .from("workspaces")
            .select("data,revision,updated_at")
            .eq("user_id", value: userID.uuidString)
            .limit(1)
            .execute()
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        let rows = try decoder.decode([WorkspaceRow].self, from: response.data)
        guard let row = rows.first else {
            throw NativeWorkspaceRepositoryError.workspaceNotFound
        }

        let snapshot = try decodeSnapshot(row.data)
        return NativeWorkspaceRevision(revision: row.revision, updatedAt: row.updatedAt, snapshot: snapshot)
    }

    public func save(
        _ snapshot: NativeWorkspaceSnapshot,
        userID: UUID,
        expectedRevision: Int
    ) async throws -> NativeWorkspaceRevision {
        let parameters = SaveWorkspaceParameters(
            pData: try NativeJSONValue.object(from: snapshot),
            pExpectedRevision: expectedRevision
        )
        let response = try await client
            .rpc("save_workspace", params: parameters)
            .execute()
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        let savedRows = try decoder.decode([SaveWorkspaceResult].self, from: response.data)

        guard let saved = savedRows.first else {
            throw NativeWorkspaceRepositoryError.unexpectedSaveResponse
        }
        let savedSnapshot = try decodeSnapshot(saved.savedData)
        return NativeWorkspaceRevision(
            revision: saved.savedRevision,
            updatedAt: saved.savedUpdatedAt,
            snapshot: savedSnapshot
        )
    }

    private func decodeSnapshot(_ data: [String: NativeJSONValue]) throws -> NativeWorkspaceSnapshot {
        do {
            let encoded = try JSONEncoder().encode(data)
            return try JSONDecoder().decode(NativeWorkspaceSnapshot.self, from: encoded)
        } catch {
            throw NativeWorkspaceRepositoryError.invalidWorkspacePayload
        }
    }
}

/// Creates the repository only when the native development app has the
/// non-secret project URL and publishable key configured.
public enum NativeWorkspaceRepositoryFactory {
    public static func makeDevelopmentRepository() -> SupabaseNativeWorkspaceRepository? {
        guard let url = NativeRuntimeConfiguration.supabaseURL,
              let key = NativeRuntimeConfiguration.supabasePublishableKey else { return nil }
        let client = SupabaseClient(supabaseURL: url, supabaseKey: key)
        return SupabaseNativeWorkspaceRepository(client: client)
    }
}
