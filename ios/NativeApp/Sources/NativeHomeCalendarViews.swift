import EventKit
import SwiftUI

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
                    Text("MY LIFE OS  /  HOME").font(.caption.weight(.semibold)).tracking(2).foregroundStyle(LifePalette.bronze)
                    Text("A calmer home, at a glance.").font(.system(size: 36, design: .serif)).foregroundStyle(LifePalette.cream)
                    Text("Keep your rooms and smart-home equipment organized in one place.").font(.subheadline).foregroundStyle(LifePalette.muted)
                }
                HStack(spacing: 12) {
                    homeMetric("SAVED DEVICES", value: "\(devices.count)", symbol: "square.grid.2x2")
                    homeMetric("ROOMS", value: "\(Set(devices.map(\.room)).count)", symbol: "door.left.hand.open")
                    homeMetric("MARKED ON", value: "\(devices.filter(\.isOn).count)", symbol: "power")
                }
                HStack {
                    Text("YOUR HOME").font(.caption.weight(.semibold)).tracking(1.5).foregroundStyle(LifePalette.bronze)
                    Spacer()
                    Button { showingAdd = true } label: { Label("Add device", systemImage: "plus") }.tint(LifePalette.bronze)
                }
                if devices.isEmpty {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Start with your first device.").font(.system(size: 22, design: .serif)).foregroundStyle(LifePalette.cream)
                        Text("Add lights, plugs, cameras, thermostats and other equipment, then organize them by room.").font(.subheadline).foregroundStyle(LifePalette.muted)
                    }.padding(20).frame(maxWidth: .infinity, alignment: .leading).background(LifePalette.panel, in: RoundedRectangle(cornerRadius: 18))
                } else {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(rooms, id: \.self) { room in
                                Button(room) { filter = room }
                                    .font(.caption.weight(.semibold))
                                    .padding(.horizontal, 14).padding(.vertical, 9)
                                    .background(filter == room ? LifePalette.bronze : LifePalette.panel, in: Capsule())
                                    .foregroundStyle(filter == room ? LifePalette.ink : LifePalette.cream)
                            }
                        }
                    }
                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                        ForEach(visibleDevices) { device in
                            VStack(alignment: .leading, spacing: 12) {
                                HStack {
                                    Image(systemName: device.kind == "Camera" ? "video" : device.kind == "Thermostat" ? "thermometer.medium" : device.kind == "Light" ? "lightbulb" : "powerplug")
                                        .font(.title2).foregroundStyle(LifePalette.bronze)
                                    Spacer()
                                    Button {
                                        var updated = devices
                                        if let index = updated.firstIndex(where: { $0.id == device.id }) { updated[index].isOn.toggle(); save(updated) }
                                    } label: {
                                        Image(systemName: device.isOn ? "power.circle.fill" : "power.circle")
                                            .font(.title2).foregroundStyle(device.isOn ? LifePalette.bronze : LifePalette.muted)
                                    }.accessibilityLabel(device.isOn ? "Mark \(device.name) off" : "Mark \(device.name) on")
                                }
                                Text(device.name).font(.headline).foregroundStyle(LifePalette.cream).lineLimit(2)
                                Text("\(device.room)  ·  \(device.kind)").font(.caption).foregroundStyle(LifePalette.muted)
                                HStack {
                                    Text(device.isOn ? "Marked on" : "Marked off").font(.caption2.weight(.semibold)).foregroundStyle(LifePalette.bronze)
                                    Spacer()
                                    Menu {
                                        Button("Delete device", role: .destructive) { save(devices.filter { $0.id != device.id }) }
                                    } label: { Image(systemName: "ellipsis").foregroundStyle(LifePalette.muted) }
                                }
                            }.padding(16).background(LifePalette.panel, in: RoundedRectangle(cornerRadius: 16))
                        }
                    }
                }
                VStack(alignment: .leading, spacing: 8) {
                    Label("SMART-HOME CONNECTIONS", systemImage: "dot.radiowaves.left.and.right").font(.caption.weight(.semibold)).tracking(1.2).foregroundStyle(LifePalette.bronze)
                    Text("Device list and status are stored locally on this iPad. Live controls for Ring, Alexa, smart plugs, cameras and thermostats require their respective supported integrations and account authorization; this screen does not claim to control them yet.").font(.subheadline).foregroundStyle(LifePalette.muted)
                }.padding(18).background(LifePalette.panel, in: RoundedRectangle(cornerRadius: 16))
            }.padding(26).frame(maxWidth: 1080, alignment: .leading)
        }.background(LifePalette.ink).navigationTitle("Home & Devices")
         .sheet(isPresented: $showingAdd) { AddHomeDeviceSheet { name, room, kind in save(devices + [HomeDevice(name: name, room: room, kind: kind, isOn: false)]) } }
         .accessibilityIdentifier("workspace.section.home")
    }

    private func homeMetric(_ title: String, value: String, symbol: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Image(systemName: symbol).foregroundStyle(LifePalette.bronze)
            Text(value).font(.system(size: 25, design: .serif)).foregroundStyle(LifePalette.cream)
            Text(title).font(.caption2.weight(.semibold)).tracking(0.8).foregroundStyle(LifePalette.muted)
        }.frame(maxWidth: .infinity, alignment: .leading).padding(14).background(LifePalette.panel, in: RoundedRectangle(cornerRadius: 14))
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
            }.scrollContentBackground(.hidden).background(LifePalette.ink)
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
    @State private var store = EKEventStore()
    @State private var events: [EKEvent] = []
    @State private var message = "Apple Calendar is not connected yet."
    @State private var hasFullAccess = false
    @State private var showingAdd = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("MY LIFE OS  /  CALENDAR").font(.caption.weight(.semibold)).tracking(2).foregroundStyle(LifePalette.bronze)
                    Text("Your schedule, together.").font(.system(size: 36, design: .serif)).foregroundStyle(LifePalette.cream)
                    Text("Connect Apple Calendar when you're ready. Your existing My Life OS Planner stays intact.").font(.subheadline).foregroundStyle(LifePalette.muted)
                }
                VStack(alignment: .leading, spacing: 12) {
                    Label("APPLE CALENDAR ACCESS", systemImage: "calendar.badge.clock").font(.caption.weight(.semibold)).tracking(1.3).foregroundStyle(LifePalette.bronze)
                    Text(message).font(.subheadline).foregroundStyle(LifePalette.cream)
                    HStack {
                        Button("Connect Apple Calendar") { Task { await requestAccess() } }
                            .buttonStyle(.borderedProminent).tint(LifePalette.bronze).foregroundStyle(LifePalette.ink)
                        if hasFullAccess {
                            Button { loadEvents() } label: { Label("Refresh", systemImage: "arrow.clockwise") }.tint(LifePalette.bronze)
                        }
                    }
                }.padding(18).background(LifePalette.panel, in: RoundedRectangle(cornerRadius: 16))
                if hasFullAccess {
                    HStack {
                        Text("UPCOMING EVENTS").font(.caption.weight(.semibold)).tracking(1.4).foregroundStyle(LifePalette.bronze)
                        Spacer()
                        Button { showingAdd = true } label: { Label("Add event", systemImage: "plus") }.tint(LifePalette.bronze)
                    }
                    if events.isEmpty {
                        Text("No upcoming events in the next 30 days.").font(.subheadline).foregroundStyle(LifePalette.muted).padding(18)
                    } else {
                        ForEach(Array(events.enumerated()), id: \.element.eventIdentifier) { _, event in
                            VStack(alignment: .leading, spacing: 5) {
                                Text(event.title ?? "Untitled event").font(.headline).foregroundStyle(LifePalette.cream)
                                Text(event.startDate.formatted(date: .abbreviated, time: .shortened)).font(.caption).foregroundStyle(LifePalette.bronze)
                                if let calendarTitle = event.calendar?.title { Text(calendarTitle).font(.caption2).foregroundStyle(LifePalette.muted) }
                            }.frame(maxWidth: .infinity, alignment: .leading).padding(15).background(LifePalette.panel, in: RoundedRectangle(cornerRadius: 14))
                        }
                    }
                }
                Text("Permission is requested only when you tap Connect. My Life OS reads events after full calendar access is granted and writes new events only when you choose Add event.").font(.caption).foregroundStyle(LifePalette.muted)
            }.padding(26).frame(maxWidth: 1000, alignment: .leading)
        }.background(LifePalette.ink).navigationTitle("Apple Calendar")
         .task { updateAuthorizationState() }
         .sheet(isPresented: $showingAdd) { AddAppleEventSheet { title, date in saveEvent(title: title, date: date) } }
         .accessibilityIdentifier("workspace.section.calendar")
    }

    @MainActor private func updateAuthorizationState() {
        let status = EKEventStore.authorizationStatus(for: .event)
        if #available(iOS 17.0, *) { hasFullAccess = status == .fullAccess }
        else { hasFullAccess = status == .authorized }
        if hasFullAccess { message = "Connected. Upcoming events are available on this device." }
        else if status == .denied || status == .restricted { message = "Calendar access is denied or restricted. You can change this in iPad Settings." }
    }

    @MainActor private func requestAccess() async {
        do {
            let granted: Bool
            if #available(iOS 17.0, *) { granted = try await store.requestFullAccessToEvents() }
            else { granted = try await store.requestAccess(to: .event) }
            hasFullAccess = granted
            message = granted ? "Connected. Your upcoming events are ready." : "Access was not granted. Your Planner remains available."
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
        message = "Connected. Showing events for the next 30 days."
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
            }.scrollContentBackground(.hidden).background(LifePalette.ink)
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
