import MyLifeOSNative
import SwiftUI

private enum LifePalette {
    static let ink = Color(red: 0.055, green: 0.047, blue: 0.050)
    static let panel = Color(red: 0.105, green: 0.087, blue: 0.086)
    static let panelRaised = Color(red: 0.145, green: 0.116, blue: 0.112)
    static let bronze = Color(red: 0.73, green: 0.56, blue: 0.37)
    static let rose = Color(red: 0.72, green: 0.43, blue: 0.48)
    static let cream = Color(red: 0.94, green: 0.89, blue: 0.82)
    static let muted = Color(red: 0.66, green: 0.61, blue: 0.57)
}

struct ContentView: View {
    @State private var selection: NativeWorkspaceSection? = .overview
    @State private var columnVisibility: NavigationSplitViewVisibility = .automatic
    // Start compact layouts at the section list; regular iPad layouts retain the split view.
    @State private var preferredCompactColumn: NavigationSplitViewColumn = .sidebar
    @StateObject private var workspace = NativeWorkspaceStore()

    var body: some View {
        NavigationSplitView(
            columnVisibility: $columnVisibility,
            preferredCompactColumn: $preferredCompactColumn
        ) {
            List(NativeWorkspaceSection.allCases, selection: $selection) { section in
                Label(section.title, systemImage: section.symbol)
                    .tag(section as NativeWorkspaceSection?)
                    .listRowBackground(selection == section ? LifePalette.panelRaised : .clear)
            }
            .scrollContentBackground(.hidden)
            .background(LifePalette.ink)
            .navigationTitle("MY LIFE OS")
            .navigationSplitViewColumnWidth(min: 210, ideal: 250)
            .accessibilityIdentifier("workspace.sidebar")
        } detail: {
            Group {
                switch selection ?? .overview {
                case .overview: TodayView()
                case .tasks: TasksView()
                case .notes: NotesView()
                case .roadmap: WorkspaceRoadmapView()
                }
            }
            .environmentObject(workspace)
            .background(LifePalette.ink.ignoresSafeArea())
        }
        .navigationSplitViewStyle(.balanced)
        .tint(LifePalette.bronze)
        .preferredColorScheme(.dark)
    }
}

private struct TodayView: View {
    @EnvironmentObject private var workspace: NativeWorkspaceStore
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass

    private var columns: [GridItem] {
        if horizontalSizeClass == .compact {
            return [GridItem(.flexible(), spacing: 14)]
        }
        return [GridItem(.flexible(), spacing: 14), GridItem(.flexible(), spacing: 14)]
    }

    private var outstandingTasks: [NativeTask] { workspace.tasks.filter { !$0.isComplete } }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                header
                HStack(spacing: 12) {
                    MetricTile(title: "OPEN TASKS", value: "\(outstandingTasks.count)", symbol: "checklist", accent: LifePalette.bronze)
                    MetricTile(title: "NOTES SAVED", value: "\(workspace.notes.count)", symbol: "note.text", accent: LifePalette.rose)
                    MetricTile(title: "COMPLETED", value: "\(workspace.tasks.filter(\.isComplete).count)", symbol: "checkmark.seal", accent: LifePalette.cream)
                }

                LazyVGrid(columns: columns, alignment: .leading, spacing: 14) {
                    prioritiesCard
                    scheduleCard
                    calendarCard
                    habitsCard
                    moneyCard
                    wellnessCard
                }

                HStack(spacing: 12) {
                    Image(systemName: "sparkles")
                        .foregroundStyle(LifePalette.bronze)
                    Text("Small steps still move your whole life forward.")
                        .font(.system(.subheadline, design: .serif).italic())
                        .foregroundStyle(LifePalette.cream)
                    Spacer()
                }
                .padding(18)
                .background(LifePalette.panel, in: RoundedRectangle(cornerRadius: 18))
            }
            .padding(horizontalSizeClass == .compact ? 16 : 26)
            .frame(maxWidth: 1120, alignment: .leading)
            .frame(maxWidth: .infinity, alignment: .topLeading)
        }
        .background(LifePalette.ink)
        .navigationTitle("Today")
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 9) {
            HStack {
                Text(Date.now.formatted(.dateTime.weekday(.wide).month(.wide).day()).uppercased())
                    .font(.system(size: 11, weight: .semibold, design: .rounded))
                    .tracking(2.2)
                    .foregroundStyle(LifePalette.bronze)
                Spacer()
                Image(systemName: "sun.max.fill")
                    .foregroundStyle(LifePalette.bronze)
            }
            Text("Make room for\nwhat matters.")
                .font(.system(size: 38, weight: .regular, design: .serif))
                .foregroundStyle(LifePalette.cream)
                .fixedSize(horizontal: false, vertical: true)
            Text("Your day, thoughtfully in order.")
                .font(.subheadline)
                .foregroundStyle(LifePalette.muted)
        }
        .padding(.vertical, 8)
    }

    private var prioritiesCard: some View {
        DashboardCard(title: "TOP PRIORITIES", subtitle: "Your next three moves", symbol: "flag") {
            if outstandingTasks.isEmpty {
                Text("Add a task to start shaping your day.")
                    .font(.subheadline)
                    .foregroundStyle(LifePalette.muted)
            } else {
                ForEach(Array(outstandingTasks.prefix(3))) { task in
                    Button { workspace.toggleTask(task) } label: {
                        HStack(alignment: .top, spacing: 9) {
                            Image(systemName: "circle")
                                .foregroundStyle(LifePalette.bronze)
                            Text(task.title)
                                .font(.subheadline)
                                .foregroundStyle(LifePalette.cream)
                                .multilineTextAlignment(.leading)
                            Spacer(minLength: 0)
                        }
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private var scheduleCard: some View {
        DashboardCard(title: "DAILY FLOW", subtitle: "A gentle outline", symbol: "clock") {
            ScheduleLine(time: "6:30", title: "Morning reset")
            ScheduleLine(time: "8–4", title: "Work")
            ScheduleLine(time: "Evening", title: "Personal time")
            Text("Edit your schedule in a future Planner update.")
                .font(.caption2)
                .foregroundStyle(LifePalette.muted)
        }
    }

    private var calendarCard: some View {
        DashboardCard(title: "THIS MONTH", subtitle: Date.now.formatted(.dateTime.month(.wide).year()), symbol: "calendar") {
            let days = calendarDays
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 4), count: 7), spacing: 7) {
                ForEach(Array(["S","M","T","W","T","F","S"].enumerated()), id: \.offset) { _, day in
                    Text(day).font(.caption2.weight(.semibold)).foregroundStyle(LifePalette.muted)
                }
                ForEach(Array(days.enumerated()), id: \.offset) { _, day in
                    Text(day.map(String.init) ?? "")
                        .font(.caption)
                        .frame(maxWidth: .infinity, minHeight: 25)
                        .background(day == Calendar.current.component(.day, from: .now) ? LifePalette.bronze : .clear, in: Circle())
                        .foregroundStyle(day == Calendar.current.component(.day, from: .now) ? LifePalette.ink : LifePalette.cream)
                }
            }
        }
    }

    private var habitsCard: some View {
        DashboardCard(title: "HABIT CHECK-IN", subtitle: "Build consistency, one day at a time", symbol: "leaf") {
            HabitCheckRow(title: "Move your body", symbol: "figure.run", id: "movement", isComplete: workspace.completedHabitIDs.contains("movement")) {
                workspace.toggleHabit("movement")
            }
            HabitCheckRow(title: "Drink your water", symbol: "drop", id: "water", isComplete: workspace.completedHabitIDs.contains("water")) {
                workspace.toggleHabit("water")
            }
            HabitCheckRow(title: "Plan tomorrow", symbol: "pencil.line", id: "planning", isComplete: workspace.completedHabitIDs.contains("planning")) {
                workspace.toggleHabit("planning")
            }
            Text("\(workspace.completedHabitIDs.count) of 3 habits completed today")
                .font(.caption2)
                .foregroundStyle(LifePalette.muted)
        }
    }

    private var moneyCard: some View {
        DashboardCard(title: "MONEY MOMENT", subtitle: "Your financial overview", symbol: "chart.line.uptrend.xyaxis") {
            HStack(alignment: .firstTextBaseline, spacing: 5) {
                Text("$50").font(.system(size: 30, weight: .medium, design: .serif)).foregroundStyle(LifePalette.cream)
                Text("weekly savings goal").font(.caption).foregroundStyle(LifePalette.muted)
            }
            ProgressView(value: 0)
                .tint(LifePalette.bronze)
            Text("Connect your savings tracker to show live progress.")
                .font(.caption2)
                .foregroundStyle(LifePalette.muted)
        }
    }

    private var wellnessCard: some View {
        DashboardCard(title: "WELLNESS", subtitle: "A little care counts", symbol: "heart") {
            HabitLine(title: "Water tracker", symbol: "drop.fill")
            HabitLine(title: "Running progress", symbol: "figure.run")
            Text("Your personal trackers will be connected here.")
                .font(.caption2)
                .foregroundStyle(LifePalette.muted)
        }
    }

    private var calendarDays: [Int?] {
        let calendar = Calendar.current
        let components = calendar.dateComponents([.year, .month], from: .now)
        guard let first = calendar.date(from: components),
              let range = calendar.range(of: .day, in: .month, for: first) else { return [] }
        let offset = calendar.component(.weekday, from: first) - 1
        return Array(repeating: nil, count: offset) + range.map { Optional($0) }
    }
}

private struct MetricTile: View {
    let title: String
    let value: String
    let symbol: String
    let accent: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 9) {
            Image(systemName: symbol).foregroundStyle(accent)
            Text(value).font(.system(size: 27, weight: .medium, design: .serif)).foregroundStyle(LifePalette.cream)
            Text(title).font(.system(size: 9, weight: .bold, design: .rounded)).tracking(1.2).foregroundStyle(LifePalette.muted)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(15)
        .background(LifePalette.panel, in: RoundedRectangle(cornerRadius: 16))
    }
}

private struct DashboardCard<Content: View>: View {
    let title: String
    let subtitle: String
    let symbol: String
    @ViewBuilder let content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 13) {
            HStack(alignment: .center) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(title).font(.system(size: 10, weight: .bold, design: .rounded)).tracking(1.5).foregroundStyle(LifePalette.bronze)
                    Text(subtitle).font(.caption).foregroundStyle(LifePalette.muted)
                }
                Spacer()
                Image(systemName: symbol).foregroundStyle(LifePalette.rose)
            }
            content
        }
        .padding(17)
        .frame(maxWidth: .infinity, minHeight: 170, alignment: .topLeading)
        .background(
            RoundedRectangle(cornerRadius: 18)
                .fill(LifePalette.panel)
                .overlay(alignment: .topTrailing) {
                    Circle().fill(LifePalette.rose.opacity(0.06)).frame(width: 100, height: 100).blur(radius: 25).offset(x: 25, y: -25)
                }
        )
        .overlay(RoundedRectangle(cornerRadius: 18).stroke(LifePalette.bronze.opacity(0.18), lineWidth: 1))
    }
}

private struct ScheduleLine: View {
    let time: String
    let title: String
    var body: some View {
        HStack(spacing: 10) {
            Text(time).font(.caption.weight(.semibold)).foregroundStyle(LifePalette.bronze).frame(width: 55, alignment: .leading)
            Text(title).font(.subheadline).foregroundStyle(LifePalette.cream)
        }
    }
}

private struct HabitLine: View {
    let title: String
    let symbol: String
    var body: some View {
        HStack(spacing: 9) {
            Image(systemName: symbol).foregroundStyle(LifePalette.rose).frame(width: 18)
            Text(title).font(.subheadline).foregroundStyle(LifePalette.cream)
        }
    }
}

private struct HabitCheckRow: View {
    let title: String
    let symbol: String
    let id: String
    let isComplete: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 9) {
                Image(systemName: isComplete ? "checkmark.circle.fill" : "circle")
                    .foregroundStyle(isComplete ? LifePalette.bronze : LifePalette.muted)
                Image(systemName: symbol).foregroundStyle(LifePalette.rose).frame(width: 18)
                Text(title).font(.subheadline).foregroundStyle(LifePalette.cream)
                Spacer()
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("\(title), \(isComplete ? "completed" : "not completed")")
    }
}

private struct TasksView: View {
    @EnvironmentObject private var workspace: NativeWorkspaceStore
    @State private var title = ""

    var body: some View {
        List {
            Section("Add a task") {
                HStack {
                    TextField("What needs doing?", text: $title).onSubmit(addTask)
                    Button(action: addTask) { Image(systemName: "plus.circle.fill").font(.title2) }
                        .disabled(title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                        .accessibilityLabel("Add task")
                }
            }
            Section("Your tasks") {
                if workspace.tasks.isEmpty {
                    EmptyStateView(title: "No tasks yet", symbol: "checklist", message: "Add a task above to get started.")
                } else {
                    ForEach(workspace.tasks) { task in
                        Button { workspace.toggleTask(task) } label: {
                            Label {
                                Text(task.title).strikethrough(task.isComplete).foregroundStyle(task.isComplete ? .secondary : .primary)
                            } icon: {
                                Image(systemName: task.isComplete ? "checkmark.circle.fill" : "circle")
                                    .foregroundStyle(task.isComplete ? .green : LifePalette.bronze)
                            }
                        }
                        .buttonStyle(.plain)
                    }
                    .onDelete(perform: workspace.deleteTasks)
                }
            }
        }
        .scrollContentBackground(.hidden)
        .background(LifePalette.ink)
        .navigationTitle("Tasks")
    }

    private func addTask() {
        workspace.addTask(title)
        title = ""
    }
}

private struct NotesView: View {
    @EnvironmentObject private var workspace: NativeWorkspaceStore
    @State private var draft = ""

    var body: some View {
        List {
            Section("New note") {
                TextField("Write a thought or reminder…", text: $draft, axis: .vertical).lineLimit(2...5)
                Button {
                    workspace.addNote(draft)
                    draft = ""
                } label: { Label("Save note", systemImage: "square.and.arrow.down") }
                .disabled(draft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            }
            Section("Your notes") {
                if workspace.notes.isEmpty {
                    EmptyStateView(title: "No notes yet", symbol: "note.text", message: "Your notes will be stored on this device.")
                } else {
                    ForEach(workspace.notes) { note in
                        VStack(alignment: .leading, spacing: 6) {
                            Text(note.text)
                            Text(note.createdAt.formatted(date: .abbreviated, time: .shortened))
                                .font(.caption).foregroundStyle(.secondary)
                        }
                        .padding(.vertical, 4)
                    }
                    .onDelete(perform: workspace.deleteNotes)
                }
            }
        }
        .scrollContentBackground(.hidden)
        .background(LifePalette.ink)
        .navigationTitle("Notes")
    }
}

private struct WorkspaceRoadmapView: View {
    private let sections = [
        WorkspaceArea(name: "Habits and wellness", symbol: "heart.text.square"),
        WorkspaceArea(name: "Meals and groceries", symbol: "carrot"),
        WorkspaceArea(name: "Trips and races", symbol: "airplane"),
        WorkspaceArea(name: "Money", symbol: "dollarsign.circle"),
        WorkspaceArea(name: "Photos and journals", symbol: "photo.on.rectangle")
    ]

    var body: some View {
        List {
            Section("Planned workspace areas") {
                ForEach(sections) { section in
                    Label {
                        VStack(alignment: .leading) {
                            Text(section.name)
                            Text("Next native feature pass").font(.caption).foregroundStyle(.secondary)
                        }
                    } icon: { Image(systemName: section.symbol) }
                }
            }
            Section {
                Label("Cloud account sync is not connected in this development build.", systemImage: "lock.shield")
                    .font(.footnote).foregroundStyle(.secondary)
            }
        }
        .scrollContentBackground(.hidden)
        .background(LifePalette.ink)
        .navigationTitle("Workspace")
    }
}

private struct WorkspaceArea: Identifiable {
    let name: String
    let symbol: String
    var id: String { name }
}

private struct EmptyStateView: View {
    let title: String
    let symbol: String
    let message: String

    var body: some View {
        VStack(spacing: 10) {
            Image(systemName: symbol).font(.title2).foregroundStyle(.secondary)
            Text(title).font(.headline)
            Text(message).font(.subheadline).foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, minHeight: 120)
    }
}
