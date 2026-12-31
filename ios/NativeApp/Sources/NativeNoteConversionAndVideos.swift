import SwiftUI
import WebKit
import UIKit
import EventKit
import Network

// MARK: - Notes conversion

enum NativeNoteDestination: String, CaseIterable, Identifiable {
    case task = "Task", project = "Project", groceries = "Grocery List", calendar = "Calendar Event"
    var id: String { rawValue }
    var symbol: String {
        switch self { case .task: "checkmark.circle"; case .project: "folder"; case .groceries: "cart"; case .calendar: "calendar" }
    }
}

struct NativeNoteProject: Identifiable, Codable {
    var id = UUID()
    var title: String
    var detail: String
    var sourceNoteID: UUID
    var createdAt = Date()
}

struct NativeNoteConversionSheet: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var workspace: NativeWorkspaceStore
    let note: NativeNote
    @State private var destination: NativeNoteDestination = .task
    @State private var title = ""
    @State private var bodyText = ""
    @State private var selectedLines: Set<Int> = []
    @State private var eventDate = Date()
    @State private var hasEventDate = false
    @State private var status: String?
    @State private var busy = false

    private var lines: [String] {
        bodyText.components(separatedBy: .newlines).map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }.filter { !$0.isEmpty }
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Convert note") {
                    Picker("Destination", selection: $destination) {
                        ForEach(NativeNoteDestination.allCases) { item in Label(item.rawValue, systemImage: item.symbol).tag(item) }
                    }
                    TextField("Title", text: $title)
                    TextField("Content", text: $bodyText, axis: .vertical).lineLimit(5...12)
                }
                if destination == .task {
                    Section("Task items") {
                        Text("Each non-empty line can become a task. Select the lines to create.")
                            .font(.caption).foregroundStyle(.secondary)
                        ForEach(Array(lines.enumerated()), id: \.offset) { index, line in
                            Toggle(line, isOn: Binding(get: { selectedLines.contains(index) }, set: { enabled in
                                if enabled { selectedLines.insert(index) } else { selectedLines.remove(index) }
                            }))
                        }
                    }
                }
                if destination == .calendar {
                    Section("Event date") {
                        Toggle("I have a confirmed date", isOn: $hasEventDate)
                        if hasEventDate { DatePicker("Starts", selection: $eventDate) }
                        Text("A date is never guessed from incomplete note text.").font(.caption).foregroundStyle(.secondary)
                    }
                }
                if let status { Section { Text(status).font(.footnote) } }
                Section {
                    Text("Your original note remains unchanged. Converted items keep a reference to it.")
                        .font(.caption).foregroundStyle(.secondary)
                }
            }
            .navigationTitle("Convert note")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button(busy ? "Creating…" : "Create") { convert() }.disabled(busy || title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }
        .onAppear {
            bodyText = note.text
            title = String(note.text.components(separatedBy: .newlines).first ?? "New item").prefix(80).trimmingCharacters(in: .whitespaces)
            selectedLines = Set(note.text.components(separatedBy: .newlines).indices)
        }
        .preferredColorScheme(.dark)
    }

    private func convert() {
        let cleanTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
        let cleanBody = bodyText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !cleanTitle.isEmpty else { return }
        let linksKey = "native.notes.conversion.links.v1"
        var links = UserDefaults.standard.dictionary(forKey: linksKey) as? [String: [String]] ?? [:]
        let existing = links[note.id.uuidString] ?? []
        let fingerprint = destination.rawValue + "|" + cleanTitle.lowercased() + "|" + cleanBody.lowercased()
        guard !existing.contains(fingerprint) else { status = "This conversion already exists."; return }

        switch destination {
        case .task:
            let chosen = lines.enumerated().filter { selectedLines.contains($0.offset) }.map(\.element)
            let items = chosen.isEmpty ? [cleanTitle] : chosen
            for item in items where !workspace.tasks.contains(where: { $0.title.caseInsensitiveCompare(item) == .orderedSame }) {
                workspace.addTask(item)
            }
            status = "Task conversion saved."
        case .project:
            let project = NativeNoteProject(title: cleanTitle, detail: cleanBody, sourceNoteID: note.id)
            var projects = (try? JSONDecoder().decode([NativeNoteProject].self, from: UserDefaults.standard.data(forKey: "native.notes.projects.v1") ?? Data())) ?? []
            projects.append(project)
            if let data = try? JSONEncoder().encode(projects) { UserDefaults.standard.set(data, forKey: "native.notes.projects.v1") }
            status = "Project saved to your local project collection."
        case .groceries:
            let key = "native.groceries.list.v1"
            var items = (try? JSONDecoder().decode([NativeGroceryItem].self, from: UserDefaults.standard.data(forKey: key) ?? Data())) ?? []
            let candidates = lines.isEmpty ? [cleanTitle] : lines
            for line in candidates {
                let cleaned = line.replacingOccurrences(of: #"^[-•☐\s]+"#, with: "", options: .regularExpression)
                guard !cleaned.isEmpty, !items.contains(where: { $0.name.caseInsensitiveCompare(cleaned) == .orderedSame }) else { continue }
                items.append(NativeGroceryItem(name: cleaned))
            }
            if let data = try? JSONEncoder().encode(items) { UserDefaults.standard.set(data, forKey: key); UserDefaults.standard.set(String(data: data, encoding: .utf8) ?? "[]", forKey: key) }
            status = "Items added to your existing grocery list."
        case .calendar:
            guard hasEventDate else { status = "Choose a confirmed event date before creating the calendar event."; return }
            busy = true
            let store = EKEventStore()
            store.requestAccess(to: .event) { granted, error in
                DispatchQueue.main.async {
                    defer { busy = false }
                    guard granted else { status = error?.localizedDescription ?? "Calendar access was not granted."; return }
                    let event = EKEvent(eventStore: store)
                    event.title = cleanTitle
                    event.notes = cleanBody + "\n\nCreated from My Life OS note: " + note.id.uuidString
                    event.startDate = eventDate
                    event.endDate = eventDate.addingTimeInterval(3600)
                    event.calendar = store.defaultCalendarForNewEvents
                    do { try store.save(event, span: .thisEvent); var savedLinks = UserDefaults.standard.dictionary(forKey: linksKey) as? [String: [String]] ?? [:]; savedLinks[note.id.uuidString, default: []].append(fingerprint); UserDefaults.standard.set(savedLinks, forKey: linksKey); status = "Event added to Apple Calendar." }
                    catch { status = error.localizedDescription }
                }
            }
            return
        }
        links[note.id.uuidString, default: []].append(fingerprint)
        UserDefaults.standard.set(links, forKey: linksKey)
        if destination != .calendar { dismiss() }
    }
}

// MARK: - YouTube workout library

enum WorkoutVideoCategory: String, CaseIterable, Identifiable, Codable {
    case strength = "Strength Training", running = "Running", pilates = "Pilates", yoga = "Yoga & Stretching"
    case cardio = "Cardio", mobility = "Mobility", recovery = "Recovery", lowImpact = "Low Impact"
    var id: String { rawValue }
}

struct WorkoutVideo: Identifiable, Codable, Equatable {
    var id: String
    var url: String
    var title: String
    var category: WorkoutVideoCategory
    var playlist: String
    var isFavorite = false
    var completedAt: Date?
    var assignedSession: String?
}

enum YouTubeURLParser {
    static func videoID(from value: String) -> String? {
        guard let url = URLComponents(string: value.trimmingCharacters(in: .whitespacesAndNewlines)),
              let host = url.host?.lowercased() else { return nil }
        let candidate: String?
        if host == "youtu.be" || host == "www.youtu.be" {
            candidate = url.path.split(separator: "/").first.map(String.init)
        } else if host == "youtube.com" || host == "www.youtube.com" || host == "m.youtube.com" || host == "music.youtube.com" {
            if url.path == "/watch" { candidate = url.queryItems?.first(where: { $0.name == "v" })?.value }
            else {
                let parts = url.path.split(separator: "/")
                candidate = parts.count >= 2 && ["embed", "shorts", "live"].contains(String(parts[0])) ? String(parts[1]) : nil
            }
        } else { candidate = nil }
        guard let id = candidate, id.range(of: #"^[A-Za-z0-9_-]{11}$"#, options: .regularExpression) != nil else { return nil }
        return id
    }
}

private struct YouTubeEmbedView: UIViewRepresentable {
    let videoID: String

    func makeUIView(context: Context) -> WKWebView {
        let configuration = WKWebViewConfiguration()
        configuration.allowsInlineMediaPlayback = true
        let view = WKWebView(frame: .zero, configuration: configuration)
        view.isOpaque = false
        view.backgroundColor = .black
        view.scrollView.isScrollEnabled = false
        view.scrollView.bounces = false
        return view
    }

    func updateUIView(_ view: WKWebView, context: Context) {
        // YouTube requires each embedded-player client to identify its app.
        // Use the iOS bundle identifier as the HTTPS referrer, as documented
        // for WKWebView integrations in YouTube's API Services requirements.
        guard let bundleIdentifier = Bundle.main.bundleIdentifier,
              !bundleIdentifier.isEmpty else { return }
        let appReferrer = "https://\\(bundleIdentifier.lowercased())"

        var components = URLComponents()
        components.scheme = "https"
        components.host = "www.youtube.com"
        components.path = "/embed/\\(videoID)"
        components.queryItems = [
            URLQueryItem(name: "playsinline", value: "1"),
            URLQueryItem(name: "rel", value: "0"),
            URLQueryItem(name: "origin", value: appReferrer)
        ]
        guard let url = components.url else { return }
        guard view.url?.absoluteString != url.absoluteString else { return }

        var request = URLRequest(url: url)
        request.setValue(appReferrer, forHTTPHeaderField: "Referer")
        view.load(request)
    }
}

struct WorkoutVideoLibraryView: View {
    @Environment(\.openURL) private var openURL
    @State private var videos: [WorkoutVideo] = Self.load()
    @State private var url = ""
    @State private var title = ""
    @State private var category: WorkoutVideoCategory = .strength
    @State private var playlist = "My Workouts"
    @State private var search = ""
    @State private var filter = "All"
    @State private var showingAdd = false
    @State private var error: String?
    @State private var assignment: WorkoutVideo?

    private static let key = "native.fitness.youtube.library.v1"
    private static func load() -> [WorkoutVideo] {
        guard let data = UserDefaults.standard.data(forKey: key) else { return [] }
        return (try? JSONDecoder().decode([WorkoutVideo].self, from: data)) ?? []
    }
    private func save() {
        if let data = try? JSONEncoder().encode(videos) { UserDefaults.standard.set(data, forKey: Self.key) }
    }
    private var visible: [WorkoutVideo] {
        videos.filter { video in
            (filter == "All" || (filter == "Favorites" ? video.isFavorite : video.category.rawValue == filter))
            && (search.isEmpty || video.title.localizedCaseInsensitiveContains(search) || video.playlist.localizedCaseInsensitiveContains(search))
        }
    }
    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Label("WORKOUT VIDEO LIBRARY", systemImage: "play.rectangle").font(.caption.weight(.semibold)).tracking(1.3).foregroundStyle(LifePalette.bronze)
                    Text("Move with intention.").font(.system(size: 25, design: .serif)).foregroundStyle(LifePalette.cream)
                }
                Spacer()
                Button { showingAdd = true } label: { Label("Add video", systemImage: "plus") }.buttonStyle(.borderedProminent).tint(LifePalette.rose)
            }
            TextField("Search your videos", text: $search).textFieldStyle(.roundedBorder)
            ScrollView(.horizontal, showsIndicators: false) {
                HStack {
                    ForEach(["All", "Favorites"] + WorkoutVideoCategory.allCases.map(\.rawValue), id: \.self) { item in
                        Button(item) { filter = item }.font(.caption.weight(.semibold)).padding(.horizontal, 12).padding(.vertical, 8)
                            .background(filter == item ? LifePalette.bronze : LifePalette.panel, in: Capsule())
                            .foregroundStyle(filter == item ? LifePalette.ink : LifePalette.cream)
                    }
                }
            }
            if visible.isEmpty {
                Text("Add a YouTube workout to start building your library.").font(.subheadline).foregroundStyle(LifePalette.muted).padding(18)
                    .frame(maxWidth: .infinity, alignment: .leading).background(LifePalette.panel, in: RoundedRectangle(cornerRadius: 14))
            }
            ForEach(visible) { video in
                VStack(alignment: .leading, spacing: 10) {
                    YouTubeEmbedView(videoID: video.id).frame(height: 220).clipShape(RoundedRectangle(cornerRadius: 12))
                    HStack {
                        Label("Playback not working?", systemImage: "play.rectangle")
                            .font(.caption)
                            .foregroundStyle(LifePalette.muted)
                        Spacer()
                        Button {
                            if let url = URL(string: "https://www.youtube.com/watch?v=\\(video.id)") {
                                openURL(url)
                            }
                        } label: {
                            Label("Open in YouTube", systemImage: "arrow.up.right.square")
                                .font(.caption.weight(.semibold))
                        }
                        .buttonStyle(.bordered)
                        .tint(LifePalette.rose)
                        .accessibilityIdentifier("fitness.video.openInYouTube")
                    }
                    HStack(alignment: .top) {
                        VStack(alignment: .leading, spacing: 3) {
                            Text(video.title).font(.headline).foregroundStyle(LifePalette.cream)
                            Text("\(video.category.rawValue) · \(video.playlist)").font(.caption).foregroundStyle(LifePalette.muted)
                            if let done = video.completedAt { Text("Completed \(done.formatted(date: .abbreviated, time: .omitted))").font(.caption2).foregroundStyle(LifePalette.rose) }
                        }
                        Spacer()
                        Menu {
                            Button(video.isFavorite ? "Remove favorite" : "Add favorite") { update(video) { $0.isFavorite.toggle() } }
                            Button("Mark completed") { update(video) { $0.completedAt = .now } }
                            Button("Assign to workout") { assignment = video }
                            Button("Delete video", role: .destructive) { videos.removeAll { $0.id == video.id }; save() }
                        } label: { Image(systemName: "ellipsis.circle").font(.title2).foregroundStyle(LifePalette.bronze) }
                    }
                }.padding(14).background(LifePalette.panel, in: RoundedRectangle(cornerRadius: 16))
            }
            Text("Video details and favorites are saved on this iPad. YouTube playback requires an internet connection.")
                .font(.caption).foregroundStyle(LifePalette.muted)
        }
        .padding(16).background(LifePalette.ink, in: RoundedRectangle(cornerRadius: 18))
        .sheet(isPresented: $showingAdd) {
            NavigationStack {
                Form {
                    Section("YouTube video") {
                        TextField("Paste YouTube URL", text: $url).keyboardType(.URL).textInputAutocapitalization(.never)
                        TextField("Video title", text: $title)
                        Picker("Category", selection: $category) { ForEach(WorkoutVideoCategory.allCases) { Text($0.rawValue).tag($0) } }
                        TextField("Playlist", text: $playlist)
                        if let error { Text(error).foregroundStyle(.red) }
                    }
                }
                .navigationTitle("Add workout video")
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) { Button("Cancel") { showingAdd = false } }
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Save") {
                            guard let id = YouTubeURLParser.videoID(from: url) else { error = "Enter a valid YouTube video, Shorts, or youtu.be URL."; return }
                            guard !videos.contains(where: { $0.id == id }) else { error = "This video is already in your library."; return }
                            videos.insert(WorkoutVideo(id: id, url: url, title: title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? "YouTube workout" : title, category: category, playlist: playlist.isEmpty ? "My Workouts" : playlist), at: 0)
                            save(); showingAdd = false; url = ""; title = ""; error = nil
                        }
                    }
                }
            }.preferredColorScheme(.dark).presentationDetents([.medium, .large])
        }
        .sheet(item: $assignment) { video in
            WorkoutVideoAssignmentSheet(video: video) { session in update(video) { $0.assignedSession = session } }
        }
    }
    private func update(_ video: WorkoutVideo, change: (inout WorkoutVideo) -> Void) {
        guard let index = videos.firstIndex(where: { $0.id == video.id }) else { return }
        change(&videos[index]); save()
    }
}

private struct WorkoutVideoAssignmentSheet: View {
    @Environment(\.dismiss) private var dismiss
    let video: WorkoutVideo
    let onSave: (String) -> Void
    @State private var session = ""
    var body: some View {
        NavigationStack {
            Form {
                Section("Attach video to a workout") {
                    Text(video.title)
                    TextField("Workout session or routine", text: $session)
                    Text("Use the exact name of a session in your running or training plan.").font(.caption).foregroundStyle(.secondary)
                }
            }
            .navigationTitle("Assign video")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) { Button("Save") { onSave(session); dismiss() }.disabled(session.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty) }
            }
        }.preferredColorScheme(.dark).presentationDetents([.medium])
    }
}
