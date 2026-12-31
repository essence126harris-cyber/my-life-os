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

public struct NativeHabit: Identifiable, Codable, Equatable, Sendable {
    public var id: UUID
    public var title: String
    public var symbol: String
    /// Calendar weekday values: Sunday = 1 through Saturday = 7.
    public var scheduledWeekdays: Set<Int>
    public var createdAt: Date
    public var isActive: Bool

    public init(id: UUID = UUID(), title: String, symbol: String = "sparkles", scheduledWeekdays: Set<Int> = Set(1...7), createdAt: Date = .now, isActive: Bool = true) {
        self.id = id
        self.title = title
        self.symbol = symbol
        self.scheduledWeekdays = scheduledWeekdays
        self.createdAt = createdAt
        self.isActive = isActive
    }
}

public struct NativeScheduleItem: Identifiable, Codable, Equatable, Sendable { public var id: UUID; public var time: String; public var title: String; public init(id: UUID = UUID(), time: String, title: String) { self.id=id; self.time=time; self.title=title } }
public struct NativeCalendarEntry: Identifiable, Codable, Equatable, Sendable { public var id: UUID; public var date: Date; public var title: String; public var notes: String; public init(id: UUID = UUID(), date: Date, title: String, notes: String = "") { self.id=id; self.date=date; self.title=title; self.notes=notes } }
public struct NativeBill: Identifiable, Codable, Equatable, Sendable { public var id: UUID; public var title: String; public var amount: Decimal; public var dueDate: Date?; public var isPaid: Bool; public init(id: UUID = UUID(), title: String, amount: Decimal, dueDate: Date? = nil, isPaid: Bool = false) { self.id=id; self.title=title; self.amount=amount; self.dueDate=dueDate; self.isPaid=isPaid } }
public struct NativeSavingsRecord: Codable, Equatable, Sendable { public var goalName: String; public var targetAmount: Decimal; public var savedAmount: Decimal; public var weeklyContribution: Decimal; public init(goalName: String = "Savings goal", targetAmount: Decimal = 0, savedAmount: Decimal = 0, weeklyContribution: Decimal = 0) { self.goalName=goalName; self.targetAmount=targetAmount; self.savedAmount=savedAmount; self.weeklyContribution=weeklyContribution } }
public struct NativeWellnessRecord: Codable, Equatable, Sendable { public var day: String; public var waterOunces: Int; public var runningMiles: Double; public init(day: String, waterOunces: Int = 0, runningMiles: Double = 0) { self.day=day; self.waterOunces=max(0,waterOunces); self.runningMiles=max(0,runningMiles) } }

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
    @Published private(set) var habits: [NativeHabit]
    @Published private(set) var habitCompletionHistory: [String: Set<UUID>]
    @Published private(set) var schedule: [NativeScheduleItem]
    @Published private(set) var calendarEntries: [NativeCalendarEntry]
    @Published private(set) var bills: [NativeBill]
    @Published private(set) var savings: NativeSavingsRecord
    @Published private(set) var wellness: NativeWellnessRecord

    private let defaults: UserDefaults
    private let tasksKey: String?
    private let notesKey: String?
    private let habitsKey: String?
    private let customHabitsKey: String?
    private let habitHistoryKey: String?
    private let scheduleKey: String?
    private let calendarKey: String?
    private let billsKey: String?
    private let savingsKey: String?
    private let wellnessKey: String?

    private static let legacyTasksKey = "native-dev.tasks.v1"
    private static let legacyNotesKey = "native-dev.notes.v1"
    private static let dailyHabitsKey = "native-dev.habits.daily.v1"
    private static let customHabitsStorageKey = "native-dev.habits.custom.v1"
    private static let habitHistoryStorageKey = "native-dev.habits.history.v1"
    private static let scheduleStorageKey = "native-dev.schedule.v1"
    private static let calendarStorageKey = "native-dev.calendar.v1"
    private static let billsStorageKey = "native-dev.bills.v1"
    private static let savingsStorageKey = "native-dev.savings.v1"
    private static let wellnessStorageKey = "native-dev.wellness.v1"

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
        customHabitsKey = try? namespace.storageKey(for: Self.customHabitsStorageKey)
        habitHistoryKey = try? namespace.storageKey(for: Self.habitHistoryStorageKey)
        scheduleKey = try? namespace.storageKey(for: Self.scheduleStorageKey)
        calendarKey = try? namespace.storageKey(for: Self.calendarStorageKey)
        billsKey = try? namespace.storageKey(for: Self.billsStorageKey)
        savingsKey = try? namespace.storageKey(for: Self.savingsStorageKey)
        wellnessKey = try? namespace.storageKey(for: Self.wellnessStorageKey)
        tasks = tasksKey.flatMap { Self.load([NativeTask].self, key: $0, from: defaults) } ?? []
        notes = notesKey.flatMap { Self.load([NativeNote].self, key: $0, from: defaults) } ?? []
        let today = Self.dayStamp(for: .now)
        let record = habitsKey.flatMap { Self.load(NativeDailyHabitRecord.self, key: $0, from: defaults) }
        completedHabitIDs = record?.day == today ? (record?.completedIDs ?? []) : []
        habits = customHabitsKey.flatMap { Self.load([NativeHabit].self, key: $0, from: defaults) } ?? []
        habitCompletionHistory = habitHistoryKey.flatMap { Self.load([String: Set<UUID>].self, key: $0, from: defaults) } ?? [:]
        schedule = scheduleKey.flatMap { Self.load([NativeScheduleItem].self, key: $0, from: defaults) } ?? []
        calendarEntries = calendarKey.flatMap { Self.load([NativeCalendarEntry].self, key: $0, from: defaults) } ?? []
        bills = billsKey.flatMap { Self.load([NativeBill].self, key: $0, from: defaults) } ?? []
        savings = savingsKey.flatMap { Self.load(NativeSavingsRecord.self, key: $0, from: defaults) } ?? NativeSavingsRecord()
        let savedWellness = wellnessKey.flatMap { Self.load(NativeWellnessRecord.self, key: $0, from: defaults) }
        wellness = savedWellness?.day == today ? (savedWellness ?? NativeWellnessRecord(day: today)) : NativeWellnessRecord(day: today)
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

    
    func addHabit(title: String, symbol: String, scheduledWeekdays: Set<Int>) {
        let cleaned = title.trimmingCharacters(in: .whitespacesAndNewlines)
        let cleanSymbol = symbol.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !cleaned.isEmpty, !scheduledWeekdays.isEmpty, customHabitsKey != nil else { return }
        habits.append(NativeHabit(title: cleaned, symbol: cleanSymbol.isEmpty ? "sparkles" : cleanSymbol, scheduledWeekdays: scheduledWeekdays))
        save(habits, key: customHabitsKey)
    }

    func updateHabit(_ habit: NativeHabit, title: String, symbol: String, scheduledWeekdays: Set<Int>) {
        let cleaned = title.trimmingCharacters(in: .whitespacesAndNewlines)
        let cleanSymbol = symbol.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !cleaned.isEmpty, !scheduledWeekdays.isEmpty, let index = habits.firstIndex(where: { $0.id == habit.id }) else { return }
        habits[index].title = cleaned
        habits[index].symbol = cleanSymbol.isEmpty ? "sparkles" : cleanSymbol
        habits[index].scheduledWeekdays = scheduledWeekdays
        save(habits, key: customHabitsKey)
    }

    func deleteHabit(_ habit: NativeHabit) {
        guard let index = habits.firstIndex(where: { $0.id == habit.id }) else { return }
        habits.remove(at: index)
        for day in habitCompletionHistory.keys { habitCompletionHistory[day]?.remove(habit.id) }
        save(habits, key: customHabitsKey)
        save(habitCompletionHistory, key: habitHistoryKey)
    }

    func isHabitComplete(_ habit: NativeHabit, on date: Date) -> Bool {
        habitCompletionHistory[Self.dayStamp(for: date)]?.contains(habit.id) ?? false
    }

    func toggleHabit(_ habit: NativeHabit, on date: Date) {
        guard customHabitsKey != nil, habitHistoryKey != nil else { return }
        let day = Self.dayStamp(for: date)
        var completed = habitCompletionHistory[day] ?? []
        if completed.contains(habit.id) { completed.remove(habit.id) } else { completed.insert(habit.id) }
        habitCompletionHistory[day] = completed
        save(habitCompletionHistory, key: habitHistoryKey)
    }

    func habitStreak(_ habit: NativeHabit, endingAt date: Date = .now) -> Int {
        var cursor = Calendar.current.startOfDay(for: date)
        if !isHabitComplete(habit, on: cursor),
           let previous = Calendar.current.date(byAdding: .day, value: -1, to: cursor) {
            cursor = previous
        }
        var streak = 0
        for _ in 0..<366 {
            let weekday = Calendar.current.component(.weekday, from: cursor)
            if habit.scheduledWeekdays.contains(weekday) {
                if isHabitComplete(habit, on: cursor) { streak += 1 } else { break }
            }
            guard let previous = Calendar.current.date(byAdding: .day, value: -1, to: cursor) else { break }
            cursor = previous
        }
        return streak
    }

    func habitBestStreak(_ habit: NativeHabit) -> Int {
        let calendar = Calendar.current
        let days = habitCompletionHistory.keys.sorted()
        guard let first = days.first else { return 0 }
        let formatter = DateFormatter()
        formatter.calendar = Calendar(identifier: .gregorian)
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.timeZone = .current
        formatter.dateFormat = "yyyy-MM-dd"
        guard let start = formatter.date(from: first) else { return 0 }
        let end = Date.now
        var cursor = calendar.startOfDay(for: start)
        var best = 0
        var current = 0
        while cursor <= end {
            let weekday = calendar.component(.weekday, from: cursor)
            if habit.scheduledWeekdays.contains(weekday) {
                if isHabitComplete(habit, on: cursor) { current += 1; best = max(best, current) }
                else { current = 0 }
            }
            guard let next = calendar.date(byAdding: .day, value: 1, to: cursor) else { break }
            cursor = next
        }
        return best
    }

    enum RecoveryBackupError: Error, Equatable {
        case tooLarge
        case unsupportedVersion
        case invalidPayload
    }

    /// Export a portable, versioned copy of all native iPad records.
    func makeRecoveryBackup() throws -> Data {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        return try encoder.encode(makeCloudSnapshot())
    }

    /// Replaces local records only when an explicit caller invokes this method
    /// after showing the user the backup contents and obtaining confirmation.
    func restoreRecoveryBackup(_ data: Data) throws {
        guard data.count <= 10 * 1024 * 1024 else { throw RecoveryBackupError.tooLarge }
        let snapshot: NativeWorkspaceSnapshot
        do {
            snapshot = try JSONDecoder().decode(NativeWorkspaceSnapshot.self, from: data)
        } catch {
            throw RecoveryBackupError.invalidPayload
        }
        guard (1...3).contains(snapshot.schemaVersion) else {
            throw RecoveryBackupError.unsupportedVersion
        }
        restoreCloudSnapshot(snapshot)
    }

    func makeCloudSnapshot() -> NativeWorkspaceSnapshot {
        NativeWorkspaceSnapshot(
            tasks: tasks,
            notes: notes,
            schedule: schedule,
            calendarEntries: calendarEntries,
            bills: bills,
            savings: savings,
            wellness: wellness,
            completedHabitIDs: completedHabitIDs,
            habitDay: Self.dayStamp(for: .now),
            habits: habits,
            habitCompletionHistory: habitCompletionHistory.mapValues { $0.sorted { $0.uuidString < $1.uuidString } }
        )
    }

    /// Apply only after the sync policy has selected a restore action or the
    /// user has explicitly approved it. This method never runs on sign-in alone.
    func restoreCloudSnapshot(_ snapshot: NativeWorkspaceSnapshot) {
        guard tasksKey != nil, notesKey != nil, habitsKey != nil,
              scheduleKey != nil, calendarKey != nil, billsKey != nil,
              savingsKey != nil, wellnessKey != nil else { return }
        tasks = snapshot.tasks
        notes = snapshot.notes
        schedule = snapshot.schedule
        calendarEntries = snapshot.calendarEntries
        bills = snapshot.bills
        savings = snapshot.savings
        completedHabitIDs = snapshot.habitDay == Self.dayStamp(for: .now) ? snapshot.completedHabitIDs : []
        habits = snapshot.habits
        habitCompletionHistory = snapshot.habitCompletionHistory.mapValues { Set($0) }
        wellness = snapshot.wellness?.day == Self.dayStamp(for: .now)
            ? (snapshot.wellness ?? NativeWellnessRecord(day: Self.dayStamp(for: .now)))
            : NativeWellnessRecord(day: Self.dayStamp(for: .now))
        save(tasks, key: tasksKey)
        save(notes, key: notesKey)
        save(schedule, key: scheduleKey)
        save(calendarEntries, key: calendarKey)
        save(bills, key: billsKey)
        save(savings, key: savingsKey)
        save(NativeDailyHabitRecord(day: Self.dayStamp(for: .now), completedIDs: completedHabitIDs), key: habitsKey)
        save(habits, key: customHabitsKey)
        save(habitCompletionHistory, key: habitHistoryKey)
        save(wellness, key: wellnessKey)
    }

    func addScheduleItem(time: String, title: String) { let t=time.trimmingCharacters(in:.whitespacesAndNewlines), n=title.trimmingCharacters(in:.whitespacesAndNewlines); guard !t.isEmpty, !n.isEmpty, scheduleKey != nil else{return}; schedule.append(NativeScheduleItem(time:t,title:n)); schedule.sort{$0.time.localizedStandardCompare($1.time) == .orderedAscending}; save(schedule,key:scheduleKey) }
    func deleteScheduleItems(at offsets: IndexSet) { guard scheduleKey != nil else{return}; schedule.remove(atOffsets:offsets); save(schedule,key:scheduleKey) }
    func addCalendarEntry(date: Date, title: String, notes: String = "") { let n=title.trimmingCharacters(in:.whitespacesAndNewlines); guard !n.isEmpty, calendarKey != nil else{return}; calendarEntries.append(NativeCalendarEntry(date:date,title:n,notes:notes)); calendarEntries.sort{$0.date < $1.date}; save(calendarEntries,key:calendarKey) }
    func deleteCalendarEntries(at offsets: IndexSet) { guard calendarKey != nil else{return}; calendarEntries.remove(atOffsets:offsets); save(calendarEntries,key:calendarKey) }
    func addBill(title: String, amount: Decimal, dueDate: Date? = nil) { let n=title.trimmingCharacters(in:.whitespacesAndNewlines); guard !n.isEmpty, amount >= 0, billsKey != nil else{return}; bills.append(NativeBill(title:n,amount:amount,dueDate:dueDate)); bills.sort { lhs, rhs in switch (lhs.dueDate,rhs.dueDate) { case let (a?,b?): return a < b; case (_?,nil): return true; case (nil,_?): return false; case (nil,nil): return lhs.title < rhs.title } }; save(bills,key:billsKey) }
    func updateBill(_ bill: NativeBill, title: String, amount: Decimal, dueDate: Date?) { let n=title.trimmingCharacters(in:.whitespacesAndNewlines); guard !n.isEmpty, amount >= 0, billsKey != nil, let i=bills.firstIndex(where:{$0.id == bill.id}) else{return}; bills[i].title=n; bills[i].amount=amount; bills[i].dueDate=dueDate; bills.sort { lhs, rhs in switch (lhs.dueDate,rhs.dueDate) { case let (a?,b?): return a < b; case (_?,nil): return true; case (nil,_?): return false; case (nil,nil): return lhs.title < rhs.title } }; save(bills,key:billsKey) }
    func toggleBillPaid(_ bill: NativeBill) { guard billsKey != nil, let i=bills.firstIndex(where:{$0.id == bill.id}) else{return}; bills[i].isPaid.toggle(); save(bills,key:billsKey) }
    func deleteBills(at offsets: IndexSet) { guard billsKey != nil else{return}; bills.remove(atOffsets:offsets); save(bills,key:billsKey) }

    /// Copies legacy device-local bills into the current account workspace.
    /// Existing bills are retained; matching title, amount and due-date records
    /// are skipped so a repeated recovery attempt cannot create duplicates.
    @discardableResult
    func mergeDeviceLocalBills(_ source: [NativeBill]) -> Int {
        guard billsKey != nil else { return 0 }
        var imported = 0
        for bill in source {
            let alreadyExists = bills.contains {
                $0.title.caseInsensitiveCompare(bill.title) == .orderedSame &&
                $0.amount == bill.amount &&
                $0.dueDate == bill.dueDate
            }
            guard !alreadyExists else { continue }
            bills.append(bill)
            imported += 1
        }
        if imported > 0 {
            bills.sort { lhs, rhs in
                switch (lhs.dueDate, rhs.dueDate) {
                case let (a?, b?): return a < b
                case (_?, nil): return true
                case (nil, _?): return false
                case (nil, nil): return lhs.title.localizedCaseInsensitiveCompare(rhs.title) == .orderedAscending
                }
            }
            save(bills, key: billsKey)
        }
        return imported
    }
    func updateSavings(_ record: NativeSavingsRecord) { guard savingsKey != nil, record.targetAmount >= 0, record.savedAmount >= 0, record.weeklyContribution >= 0 else{return}; savings=record; save(savings,key:savingsKey) }
    func updateWellness(waterOunces: Int? = nil, runningMiles: Double? = nil) { guard wellnessKey != nil else{return}; if let waterOunces { wellness.waterOunces=max(0,waterOunces) }; if let runningMiles, runningMiles.isFinite { wellness.runningMiles=max(0,runningMiles) }; save(wellness,key:wellnessKey) }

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

    func updateNote(_ note: NativeNote, text: String) {
        let cleaned = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !cleaned.isEmpty, notesKey != nil,
              let index = notes.firstIndex(where: { $0.id == note.id }) else { return }
        notes[index].text = cleaned
        save(notes, key: notesKey)
    }

    func deleteNotes(ids: Set<UUID>) {
        guard notesKey != nil, !ids.isEmpty else { return }
        notes.removeAll { ids.contains($0.id) }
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
    case overview, planner, habits, money, fitness, home, calendar, trading, personal
    case recipes, groceries, travel, mystical, tasks, notes, roadmap, importReview

    var id: String { rawValue }
    var title: String {
        switch self {
        case .overview: "Today"
        case .planner: "Planner"
        case .habits: "Goals & Habits"
        case .money: "Money"
        case .fitness: "Health & Fitness"
        case .home: "Home & Devices"
        case .calendar: "Apple Calendar"
        case .trading: "Trading"
        case .personal: "Personal"
        case .recipes: "Recipes"
        case .groceries: "Groceries"
        case .travel: "Travel"
        case .mystical: "Tarot & Horoscope"
        case .tasks: "Tasks"
        case .notes: "Notes"
        case .roadmap: "Workspace"
        case .importReview: "Import review"
        }
    }
    var symbol: String {
        switch self {
        case .overview: "square.grid.2x2"
        case .planner: "calendar"
        case .habits: "target"
        case .money: "creditcard"
        case .fitness: "figure.run"
        case .home: "house"
        case .calendar: "calendar.badge.clock"
        case .trading: "chart.line.uptrend.xyaxis"
        case .personal: "book.closed"
        case .recipes: "fork.knife"
        case .groceries: "basket"
        case .travel: "airplane"
        case .mystical: "sparkles"
        case .tasks: "checklist"
        case .notes: "note.text"
        case .roadmap: "square.stack.3d.up"
        case .importReview: "doc.text.magnifyingglass"
        }
    }
}
