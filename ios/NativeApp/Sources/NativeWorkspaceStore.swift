import Foundation
import SwiftUI

public struct NativeTask: Identifiable, Codable, Equatable, Sendable {
    public var id: UUID
    public var title: String
    public var isComplete: Bool

    public init(id: UUID = UUID(), title: String, isComplete: Bool = false) {
        self.id = id
        self.title = title
        self.isComplete = isComplete
    }
}

public struct NativeNote: Identifiable, Codable, Equatable, Sendable {
    public var id: UUID
    public var text: String
    public var createdAt: Date

    public init(id: UUID = UUID(), text: String, createdAt: Date = .now) {
        self.id = id
        self.text = text
        self.createdAt = createdAt
    }
}

private struct NativeDailyHabitRecord: Codable {
    let day: String
    var completedIDs: Set<String>
}

/// Personal data remains local. Account-scoped storage is opt-in and never
/// adopts the legacy device-local records automatically.
@MainActor
final class NativeWorkspaceStore: ObservableObject {
    @Published private(set) var tasks: [NativeTask]
    @Published private(set) var notes: [NativeNote]
    @Published private(set) var completedHabitIDs: Set<String>

    private let defaults: UserDefaults
    private let tasksKey: String?
    private let notesKey: String?
    private let habitsKey: String?

    private static let legacyTasksKey = "native-dev.tasks.v1"
    private static let legacyNotesKey = "native-dev.notes.v1"
    private static let dailyHabitsKey = "native-dev.habits.daily.v1"

    init(
        defaults: UserDefaults = .standard,
        namespace: NativeWorkspaceAccountNamespace = .deviceLocal
    ) {
        self.defaults = defaults
        // Invalid account subjects intentionally produce unavailable keys.
        // They must never fall back to shared device-local storage.
        tasksKey = try? namespace.storageKey(for: Self.legacyTasksKey)
        notesKey = try? namespace.storageKey(for: Self.legacyNotesKey)
        habitsKey = try? namespace.storageKey(for: Self.dailyHabitsKey)
        tasks = tasksKey.flatMap { Self.load([NativeTask].self, key: $0, from: defaults) } ?? []
        notes = notesKey.flatMap { Self.load([NativeNote].self, key: $0, from: defaults) } ?? []
        let today = Self.dayStamp(for: .now)
        let record = habitsKey.flatMap { Self.load(NativeDailyHabitRecord.self, key: $0, from: defaults) }
        completedHabitIDs = record?.day == today ? (record?.completedIDs ?? []) : []
    }

    func addTask(_ title: String) {
        let cleaned = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !cleaned.isEmpty, tasksKey != nil else { return }
        tasks.insert(NativeTask(title: cleaned), at: 0)
        save(tasks, key: tasksKey)
    }

    func toggleTask(_ task: NativeTask) {
        guard tasksKey != nil, let index = tasks.firstIndex(where: { $0.id == task.id }) else { return }
        tasks[index].isComplete.toggle()
        save(tasks, key: tasksKey)
    }

    func deleteTasks(at offsets: IndexSet) {
        guard tasksKey != nil else { return }
        tasks.remove(atOffsets: offsets)
        save(tasks, key: tasksKey)
    }

    func toggleHabit(_ id: String) {
        guard habitsKey != nil, !id.isEmpty else { return }
        if completedHabitIDs.contains(id) {
            completedHabitIDs.remove(id)
        } else {
            completedHabitIDs.insert(id)
        }
        let record = NativeDailyHabitRecord(day: Self.dayStamp(for: .now), completedIDs: completedHabitIDs)
        save(record, key: habitsKey)
    }

    private static func dayStamp(for date: Date) -> String {
        let formatter = DateFormatter()
        formatter.calendar = Calendar(identifier: .gregorian)
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.timeZone = .current
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter.string(from: date)
    }

    func addNote(_ text: String) {
        let cleaned = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !cleaned.isEmpty, notesKey != nil else { return }
        notes.insert(NativeNote(text: cleaned), at: 0)
        save(notes, key: notesKey)
    }

    func deleteNotes(at offsets: IndexSet) {
        guard notesKey != nil else { return }
        notes.remove(atOffsets: offsets)
        save(notes, key: notesKey)
    }

    private func save<Value: Encodable>(_ value: Value, key: String?) {
        guard let key, let data = try? JSONEncoder().encode(value) else { return }
        defaults.set(data, forKey: key)
    }

    private static func load<Value: Decodable>(_ type: Value.Type, key: String, from defaults: UserDefaults) -> Value? {
        guard let data = defaults.data(forKey: key) else { return nil }
        return try? JSONDecoder().decode(type, from: data)
    }
}

enum NativeWorkspaceSection: String, CaseIterable, Identifiable {
    case overview
    case tasks
    case notes
    case roadmap

    var id: String { rawValue }
    var title: String {
        switch self {
        case .overview: "Today"
        case .tasks: "Tasks"
        case .notes: "Notes"
        case .roadmap: "Workspace"
        }
    }
    var symbol: String {
        switch self {
        case .overview: "square.grid.2x2"
        case .tasks: "checklist"
        case .notes: "note.text"
        case .roadmap: "square.stack.3d.up"
        }
    }
}
