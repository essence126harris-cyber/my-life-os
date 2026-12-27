import MyLifeOSNative
import SwiftUI

struct ContentView: View {
    @State private var selection: NativeWorkspaceSection? = .overview
    @StateObject private var workspace = NativeWorkspaceStore()

    var body: some View {
        NavigationSplitView {
            List(NativeWorkspaceSection.allCases, selection: $selection) { section in
                Label(section.title, systemImage: section.symbol)
                    .tag(section as NativeWorkspaceSection?)
            }
            .navigationTitle("My Life OS")
            .listStyle(.sidebar)
        } detail: {
            Group {
                switch selection ?? .overview {
                case .overview:
                    TodayView()
                case .tasks:
                    TasksView()
                case .notes:
                    NotesView()
                case .roadmap:
                    WorkspaceRoadmapView()
                }
            }
            .environmentObject(workspace)
        }
        .tint(Color(red: 0.42, green: 0.26, blue: 0.58))
    }
}

private struct TodayView: View {
    @EnvironmentObject private var workspace: NativeWorkspaceStore

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                VStack(alignment: .leading, spacing: 8) {
                    Text(Date.now.formatted(.dateTime.weekday(.wide).month(.wide).day()))
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(.secondary)
                    Text("A little more organized.")
                        .font(.largeTitle.bold())
                    Text("Your private native workspace starts here.")
                        .foregroundStyle(.secondary)
                }

                HStack(spacing: 16) {
                    SummaryCard(title: "Tasks", value: "\(workspace.tasks.filter { !$0.isComplete }.count)", symbol: "checklist")
                    SummaryCard(title: "Notes", value: "\(workspace.notes.count)", symbol: "note.text")
                }

                VStack(alignment: .leading, spacing: 12) {
                    Text("Quick start")
                        .font(.title2.bold())
                    Label("Add tasks and notes from the sidebar.", systemImage: "arrow.turn.down.right")
                        .foregroundStyle(.secondary)
                    Label("Your entries stay on this device in this development build.", systemImage: "iphone.and.arrow.forward")
                        .foregroundStyle(.secondary)
                }
                .padding(20)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 20))

                Label("Backend disconnected", systemImage: "lock.shield")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(.secondary)
            }
            .padding(28)
            .frame(maxWidth: 860, alignment: .leading)
            .frame(maxWidth: .infinity, alignment: .topLeading)
        }
        .navigationTitle("Today")
    }
}

private struct SummaryCard: View {
    let title: String
    let value: String
    let symbol: String

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Image(systemName: symbol).font(.title3).foregroundStyle(.tint)
            Text(value).font(.system(size: 32, weight: .bold, design: .rounded))
            Text(title).font(.subheadline).foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(20)
        .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 20))
    }
}

private struct TasksView: View {
    @EnvironmentObject private var workspace: NativeWorkspaceStore
    @State private var title = ""

    var body: some View {
        List {
            Section("Add a task") {
                HStack {
                    TextField("What needs doing?", text: $title)
                        .onSubmit(addTask)
                    Button(action: addTask) {
                        Image(systemName: "plus.circle.fill")
                            .font(.title2)
                    }
                    .disabled(title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                    .accessibilityLabel("Add task")
                }
            }

            Section("Your tasks") {
                if workspace.tasks.isEmpty {
                    EmptyStateView(title: "No tasks yet", symbol: "checklist", message: "Add a task above to get started.")
                } else {
                    ForEach(workspace.tasks) { task in
                        Button {
                            workspace.toggleTask(task)
                        } label: {
                            Label {
                                Text(task.title)
                                    .strikethrough(task.isComplete)
                                    .foregroundStyle(task.isComplete ? .secondary : .primary)
                            } icon: {
                                Image(systemName: task.isComplete ? "checkmark.circle.fill" : "circle")
                                    .foregroundStyle(task.isComplete ? .green : .secondary)
                            }
                        }
                        .buttonStyle(.plain)
                    }
                    .onDelete(perform: workspace.deleteTasks)
                }
            }
        }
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
                TextField("Write a thought or reminder…", text: $draft, axis: .vertical)
                    .lineLimit(2...5)
                Button {
                    workspace.addNote(draft)
                    draft = ""
                } label: {
                    Label("Save note", systemImage: "square.and.arrow.down")
                }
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
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        .padding(.vertical, 4)
                    }
                    .onDelete(perform: workspace.deleteNotes)
                }
            }
        }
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
                            Text("Not migrated yet")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    } icon: {
                        Image(systemName: section.symbol)
                    }
                }
            }
            Section {
                Label("No production account or workspace is connected.", systemImage: "lock.shield")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        }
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
            Image(systemName: symbol)
                .font(.title2)
                .foregroundStyle(.secondary)
            Text(title).font(.headline)
            Text(message).font(.subheadline).foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, minHeight: 120)
    }
}
