import EventKit
import SwiftUI

private enum NativeLifePalette {
    static let ink = Color(red: 0.055, green: 0.047, blue: 0.050)
    static let panel = Color(red: 0.105, green: 0.087, blue: 0.086)
    static let panelRaised = Color(red: 0.145, green: 0.116, blue: 0.112)
    static let bronze = Color(red: 0.73, green: 0.56, blue: 0.37)
    static let rose = Color(red: 0.72, green: 0.43, blue: 0.48)
    static let cream = Color(red: 0.94, green: 0.89, blue: 0.82)
    static let muted = Color(red: 0.66, green: 0.61, blue: 0.57)
}

private struct HomeDevice: Identifiable, Codable, Equatable {
    var id: UUID = UUID()
    var name: String
    var room: String
    var kind: String
    var isOn: Bool
}

private struct NativeHomeView: View {
    @AppStorage("native.home.devices.v1") private var storedDevices = ""
    @State private var showingAdd = false
    @State private var filter = "All"

    private var devices: [HomeDevice] {
        guard let data = storedDevices.data(using: .utf8),
              let value = try? JSONDecoder().decode([HomeDevice].self, from: data) else { return [] }
        return value
    }
    private func save(_ value: [HomeDevice]) {
        guard let data = try? JSONEncoder().encode(value),
              let string = String(data: data, encoding: .utf8) else { return }
        storedDevices = string
    }
    private var rooms: [String] { ["All"] + Array(Set(devices.map(\.room))).sorted() }
    private var visibleDevices: [HomeDevice] { filter == "All" ? devices : devices.filter { $0.room == filter } }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("MY LIFE OS  /  HOME").font(.caption.weight(.semibold)).tracking(2).foregroundStyle(NativeLifePalette.bronze)
                    Text("A calmer home, at a glance.").font(.system(size: 36, design: .serif)).foregroundStyle(NativeLifePalette.cream)
                    Text("Keep your rooms and smart-home equipment organized in one place.").font(.subheadline).foregroundStyle(NativeLifePalette.muted)
                }
                HStack(spacing: 12) {
                    homeMetric("SAVED DEVICES", value: "\(devices.count)", symbol: "square.grid.2x2")
                    homeMetric("ROOMS", value: "\(Set(devices.map(\.room)).count)", symbol: "door.left.hand.open")
                    homeMetric("MARKED ON", value: "\(devices.filter(\.isOn).count)", symbol: "power")
                }
                HStack {
                    Text("YOUR HOME").font(.caption.weight(.semibold)).tracking(1.5).foregroundStyle(NativeLifePalette.bronze)
                    Spacer()
                    Button { showingAdd = true } label: { Label("Add device", systemImage: "plus") }.tint(NativeLifePalette.bronze)
                }
                if devices.isEmpty {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Start with your first device.").font(.system(size: 22, design: .serif)).foregroundStyle(NativeLifePalette.cream)
                        Text("Add lights, plugs, cameras, thermostats and other equipment, then organize them by room.").font(.subheadline).foregroundStyle(NativeLifePalette.muted)
                    }.padding(20).frame(maxWidth: .infinity, alignment: .leading).background(NativeLifePalette.panel, in: RoundedRectangle(cornerRadius: 18))
                } else {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(rooms, id: \.self) { room in
                                Button(room) { filter = room }
                                    .font(.caption.weight(.semibold))
                                    .padding(.horizontal, 14).padding(.vertical, 9)
                                    .background(filter == room ? NativeLifePalette.bronze : NativeLifePalette.panel, in: Capsule())
                                    .foregroundStyle(filter == room ? NativeLifePalette.ink : NativeLifePalette.cream)
                            }
                        }
                    }
                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                        ForEach(visibleDevices) { device in
                            VStack(alignment: .leading, spacing: 12) {
                                HStack {
                                    Image(systemName: device.kind == "Camera" ? "video" : device.kind == "Thermostat" ? "thermometer.medium" : device.kind == "Light" ? "lightbulb" : "powerplug")
                                        .font(.title2).foregroundStyle(NativeLifePalette.bronze)
                                    Spacer()
                                    Button {
                                        var updated = devices
                                        if let index = updated.firstIndex(where: { $0.id == device.id }) { updated[index].isOn.toggle(); save(updated) }
                                    } label: {
                                        Image(systemName: device.isOn ? "power.circle.fill" : "power.circle")
                                            .font(.title2).foregroundStyle(device.isOn ? NativeLifePalette.bronze : NativeLifePalette.muted)
                                    }.accessibilityLabel(device.isOn ? "Mark \(device.name) off" : "Mark \(device.name) on")
                                }
                                Text(device.name).font(.headline).foregroundStyle(NativeLifePalette.cream).lineLimit(2)
                                Text("\(device.room)  ·  \(device.kind)").font(.caption).foregroundStyle(NativeLifePalette.muted)
                                HStack {
                                    Text(device.isOn ? "Marked on" : "Marked off").font(.caption2.weight(.semibold)).foregroundStyle(NativeLifePalette.bronze)
                                    Spacer()
                                    Menu {
                                        Button("Delete device", role: .destructive) { save(devices.filter { $0.id != device.id }) }
                                    } label: { Image(systemName: "ellipsis").foregroundStyle(NativeLifePalette.muted) }
                                }
                            }.padding(16).background(NativeLifePalette.panel, in: RoundedRectangle(cornerRadius: 16))
                        }
                    }
                }
                VStack(alignment: .leading, spacing: 8) {
                    Label("SMART-HOME CONNECTIONS", systemImage: "dot.radiowaves.left.and.right").font(.caption.weight(.semibold)).tracking(1.2).foregroundStyle(NativeLifePalette.bronze)
                    Text("Device list and status are stored locally on this iPad. Live controls for Ring, Alexa, smart plugs, cameras and thermostats require their respective supported integrations and account authorization; this screen does not claim to control them yet.").font(.subheadline).foregroundStyle(NativeLifePalette.muted)
                }.padding(18).background(NativeLifePalette.panel, in: RoundedRectangle(cornerRadius: 16))
            }.padding(26).frame(maxWidth: 1080, alignment: .leading)
        }.background(NativeLifePalette.ink).navigationTitle("Home & Devices")
         .sheet(isPresented: $showingAdd) { AddHomeDeviceSheet { name, room, kind in save(devices + [HomeDevice(name: name, room: room, kind: kind, isOn: false)]) } }
         .accessibilityIdentifier("workspace.section.home")
    }

    private func homeMetric(_ title: String, value: String, symbol: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Image(systemName: symbol).foregroundStyle(NativeLifePalette.bronze)
            Text(value).font(.system(size: 25, design: .serif)).foregroundStyle(NativeLifePalette.cream)
            Text(title).font(.caption2.weight(.semibold)).tracking(0.8).foregroundStyle(NativeLifePalette.muted)
        }.frame(maxWidth: .infinity, alignment: .leading).padding(14).background(NativeLifePalette.panel, in: RoundedRectangle(cornerRadius: 14))
    }
}

private struct AddHomeDeviceSheet: View {
    @Environment(\.dismiss) private var dismiss
    @State private var name = ""
    @State private var room = "Living Room"
    @State private var kind = "Light"
    let onSave: (String, String, String) -> Void
    private let rooms = ["Living Room", "Bedroom", "Kitchen", "Bathroom", "Office", "Entryway", "Other"]
    private let kinds = ["Light", "Smart Plug", "Camera", "Doorbell", "Thermostat", "Speaker", "Other"]
    var body: some View {
        NavigationStack {
            Form {
                TextField("Device name", text: $name)
                Picker("Room", selection: $room) { ForEach(rooms, id: \.self) { Text($0) } }
                Picker("Type", selection: $kind) { ForEach(kinds, id: \.self) { Text($0) } }
            }.scrollContentBackground(.hidden).background(NativeLifePalette.ink)
             .navigationTitle("Add device").toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { onSave(name.trimmingCharacters(in: .whitespacesAndNewlines), room, kind); dismiss() }
                        .disabled(name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
             }
        }.preferredColorScheme(.dark)
    }
}

private struct NativeAppleCalendarView: View {
    @EnvironmentObject private var workspace: NativeWorkspaceStore
    @State private var store = EKEventStore()
    @State private var events: [EKEvent] = []
    @State private var message = "Apple Calendar is not connected yet."
    @State private var hasFullAccess = false
    @State private var showingAdd = false
    @State private var isSyncing = false

    private let markerPrefix = "[MyLifeOS Planner ID:"

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("MY LIFE OS  /  CALENDAR").font(.caption.weight(.semibold)).tracking(2).foregroundStyle(NativeLifePalette.bronze)
                    Text("Your schedule, together.").font(.system(size: 36, design: .serif)).foregroundStyle(NativeLifePalette.cream)
                    Text("Connect Apple Calendar to bring Planner events together without replacing your existing schedule.").font(.subheadline).foregroundStyle(NativeLifePalette.muted)
                }
                VStack(alignment: .leading, spacing: 12) {
                    Label("APPLE CALENDAR ACCESS", systemImage: "calendar.badge.clock").font(.caption.weight(.semibold)).tracking(1.3).foregroundStyle(NativeLifePalette.bronze)
                    Text(message).font(.subheadline).foregroundStyle(NativeLifePalette.cream)
                    HStack {
                        Button("Connect Apple Calendar") { Task { await requestAccess() } }
                            .buttonStyle(.borderedProminent).tint(NativeLifePalette.bronze).foregroundStyle(NativeLifePalette.ink)
                        if hasFullAccess {
                            Button { loadEvents() } label: { Label("Refresh", systemImage: "arrow.clockwise") }.tint(NativeLifePalette.bronze)
                        }
                    }
                }.padding(18).background(NativeLifePalette.panel, in: RoundedRectangle(cornerRadius: 16))

                if hasFullAccess {
                    VStack(alignment: .leading, spacing: 12) {
                        Label("PLANNER INTEGRATION", systemImage: "arrow.left.arrow.right").font(.caption.weight(.semibold)).tracking(1.3).foregroundStyle(NativeLifePalette.bronze)
                        Text("\(workspace.calendarEntries.count) Planner events are saved in My Life OS. Import brings eligible Apple Calendar events into Planner; Export creates or updates matching My Life OS events in your default Apple calendar.").font(.subheadline).foregroundStyle(NativeLifePalette.muted)
                        HStack(spacing: 10) {
                            Button { importAppleEvents() } label: { Label("Import to Planner", systemImage: "arrow.down.to.line") }
                                .buttonStyle(.borderedProminent).tint(NativeLifePalette.bronze).foregroundStyle(NativeLifePalette.ink)
                                .disabled(isSyncing)
                            Button { exportPlannerEvents() } label: { Label("Export Planner", systemImage: "arrow.up.to.line") }
                                .buttonStyle(.bordered).tint(NativeLifePalette.bronze)
                                .disabled(isSyncing || store.defaultCalendarForNewEvents == nil)
                        }
                        Text("Imports the next 90 days. Exports saved Planner events. A private ID marker prevents duplicate exports; events are not deleted from either calendar by sync.").font(.caption).foregroundStyle(NativeLifePalette.muted)
                    }.padding(18).background(NativeLifePalette.panel, in: RoundedRectangle(cornerRadius: 16))

                    HStack {
                        Text("UPCOMING APPLE EVENTS").font(.caption.weight(.semibold)).tracking(1.4).foregroundStyle(NativeLifePalette.bronze)
                        Spacer()
                        Button { showingAdd = true } label: { Label("Add event", systemImage: "plus") }.tint(NativeLifePalette.bronze)
                    }
                    if events.isEmpty {
                        Text("No upcoming events in the next 30 days.").font(.subheadline).foregroundStyle(NativeLifePalette.muted).padding(18)
                    } else {
                        ForEach(events, id: \.eventIdentifier) { event in
                            VStack(alignment: .leading, spacing: 5) {
                                Text(event.title ?? "Untitled event").font(.headline).foregroundStyle(NativeLifePalette.cream)
                                Text(event.startDate.formatted(date: .abbreviated, time: .shortened)).font(.caption).foregroundStyle(NativeLifePalette.bronze)
                                if let calendarTitle = event.calendar?.title { Text(calendarTitle).font(.caption2).foregroundStyle(NativeLifePalette.muted) }
                            }.frame(maxWidth: .infinity, alignment: .leading).padding(15).background(NativeLifePalette.panel, in: RoundedRectangle(cornerRadius: 14))
                        }
                    }
                }
                Text("Permission is requested only when you tap Connect. Import and export are separate actions you control. Planner events remain stored locally and in your existing My Life OS workspace sync.").font(.caption).foregroundStyle(NativeLifePalette.muted)
            }.padding(26).frame(maxWidth: 1000, alignment: .leading)
        }.background(NativeLifePalette.ink).navigationTitle("Apple Calendar")
         .task { updateAuthorizationState() }
         .sheet(isPresented: $showingAdd) { AddAppleEventSheet { title, date in saveEvent(title: title, date: date) } }
         .accessibilityIdentifier("workspace.section.calendar")
    }

    @MainActor private func updateAuthorizationState() {
        let status = EKEventStore.authorizationStatus(for: .event)
        if #available(iOS 17.0, *) { hasFullAccess = status == .fullAccess }
        else { hasFullAccess = status == .authorized }
        if hasFullAccess { message = "Connected. Your Planner can now import and export events." }
        else if status == .denied || status == .restricted { message = "Calendar access is denied or restricted. You can change this in iPad Settings." }
    }

    @MainActor private func requestAccess() async {
        do {
            let granted: Bool
            if #available(iOS 17.0, *) { granted = try await store.requestFullAccessToEvents() }
            else { granted = try await store.requestAccess(to: .event) }
            hasFullAccess = granted
            message = granted ? "Connected. Choose Import to Planner or Export Planner to begin." : "Access was not granted. Your Planner remains available."
            if granted { loadEvents() }
        } catch { message = "Calendar access could not be completed: \(error.localizedDescription)" }
    }

    @MainActor private func loadEvents() {
        updateAuthorizationState()
        guard hasFullAccess else { return }
        let start = Calendar.current.startOfDay(for: .now)
        guard let end = Calendar.current.date(byAdding: .day, value: 30, to: start) else { return }
        let predicate = store.predicateForEvents(withStart: start, end: end, calendars: nil)
        events = store.events(matching: predicate).sorted { $0.startDate < $1.startDate }
    }

    @MainActor private func importAppleEvents() {
        guard hasFullAccess, !isSyncing else { return }
        isSyncing = true
        defer { isSyncing = false }
        let start = Calendar.current.startOfDay(for: .now)
        guard let end = Calendar.current.date(byAdding: .day, value: 90, to: start) else { return }
        let predicate = store.predicateForEvents(withStart: start, end: end, calendars: nil)
        let candidates = store.events(matching: predicate).sorted { $0.startDate < $1.startDate }
        var imported = 0
        for event in candidates {
            let notes = event.notes ?? ""
            if notes.contains(markerPrefix) { continue }
            let title = (event.title ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
            guard !title.isEmpty else { continue }
            let alreadyExists = workspace.calendarEntries.contains {
                $0.title.caseInsensitiveCompare(title) == .orderedSame &&
                abs($0.date.timeIntervalSince(event.startDate)) < 60
            }
            guard !alreadyExists else { continue }
            workspace.addCalendarEntry(date: event.startDate, title: title, notes: notes)
            imported += 1
        }
        loadEvents()
        message = imported == 0 ? "Import complete. No new Planner events were found." : "Imported \(imported) Apple Calendar event\(imported == 1 ? "" : "s") into Planner."
    }

    @MainActor private func exportPlannerEvents() {
        guard hasFullAccess, !isSyncing, let targetCalendar = store.defaultCalendarForNewEvents else { return }
        isSyncing = true
        defer { isSyncing = false }
        var created = 0
        var updated = 0
        for entry in workspace.calendarEntries {
            let marker = markerPrefix + " \(entry.id.uuidString)]"
            let searchStart = Calendar.current.date(byAdding: .day, value: -2, to: entry.date) ?? entry.date
            let searchEnd = Calendar.current.date(byAdding: .day, value: 2, to: entry.date) ?? entry.date.addingTimeInterval(172800)
            let predicate = store.predicateForEvents(withStart: searchStart, end: searchEnd, calendars: nil)
            let existing = store.events(matching: predicate).first { ($0.notes ?? "").contains(marker) }
            let event = existing ?? EKEvent(eventStore: store)
            event.title = entry.title
            event.startDate = entry.date
            event.endDate = entry.date.addingTimeInterval(3600)
            event.calendar = targetCalendar
            let originalNotes = existing?.notes ?? entry.notes
            if !originalNotes.contains(marker) {
                event.notes = originalNotes.isEmpty ? marker : originalNotes + "\n" + marker
            }
            do {
                try store.save(event, span: .thisEvent)
                if existing == nil { created += 1 } else { updated += 1 }
            } catch {
                message = "Export stopped after \(created + updated) events: \(error.localizedDescription)"
                loadEvents()
                return
            }
        }
        loadEvents()
        message = "Export complete. \(created) created and \(updated) updated in Apple Calendar."
    }

    @MainActor private func saveEvent(title: String, date: Date) {
        guard hasFullAccess else { return }
        let event = EKEvent(eventStore: store)
        event.title = title
        event.startDate = date
        event.endDate = date.addingTimeInterval(3600)
        event.calendar = store.defaultCalendarForNewEvents
        do { try store.save(event, span: .thisEvent); loadEvents() }
        catch { message = "The event could not be saved: \(error.localizedDescription)" }
    }
}

private struct AddAppleEventSheet: View {
    @Environment(\.dismiss) private var dismiss
    @State private var title = ""
    @State private var date = Date.now
    let onSave: (String, Date) -> Void
    var body: some View {
        NavigationStack {
            Form {
                TextField("Event title", text: $title)
                DatePicker("Starts", selection: $date)
            }.scrollContentBackground(.hidden).background(NativeLifePalette.ink)
             .navigationTitle("New calendar event").toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { onSave(title.trimmingCharacters(in: .whitespacesAndNewlines), date); dismiss() }
                        .disabled(title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
             }
        }.preferredColorScheme(.dark)
    }
}
