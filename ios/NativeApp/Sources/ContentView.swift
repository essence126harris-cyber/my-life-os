import MyLifeOSNative
import SwiftUI
import UIKit
import CoreLocation
import UniformTypeIdentifiers
import EventKit
import Charts
import HealthKit
import WebKit
import PhotosUI
import PDFKit

enum LifePalette {
    private static var theme: String { UserDefaults.standard.string(forKey: "myLifeOS.theme") ?? "darkLuxe" }
    private static var customAccent: Color {
        Color(hex: UserDefaults.standard.string(forKey: "myLifeOS.customAccent") ?? "#E69AB8") ?? Color(red: 0.90, green: 0.60, blue: 0.73)
    }
    static var hasAnimalPrint: Bool { UserDefaults.standard.string(forKey: "myLifeOS.animalPrint").map { $0 != "none" } ?? false }
    static var canvas: Color { hasAnimalPrint ? .clear : ink }
    static var ink: Color {
        switch theme {
        case "softLight": return Color(red: 0.95, green: 0.92, blue: 0.87)
        case "plumNoir": return Color(red: 0.075, green: 0.045, blue: 0.095)
        case "forest": return Color(red: 0.035, green: 0.075, blue: 0.060)
        case "matchaStrawberry": return Color(red: 0.95, green: 0.91, blue: 0.87)
        default: return Color(red: 0.055, green: 0.047, blue: 0.060)
        }
    }
    static var panel: Color {
        switch theme {
        case "softLight": return Color(red: 0.99, green: 0.975, blue: 0.95)
        case "plumNoir": return Color(red: 0.14, green: 0.09, blue: 0.17)
        case "forest": return Color(red: 0.075, green: 0.13, blue: 0.105)
        case "matchaStrawberry": return Color(red: 0.99, green: 0.96, blue: 0.92)
        default: return Color(red: 0.105, green: 0.087, blue: 0.115)
        }
    }
    static var panelRaised: Color { theme == "softLight" ? Color(red: 0.91, green: 0.87, blue: 0.82) : panel }
    static var bronze: Color { theme == "matchaStrawberry" ? Color(red: 0.82, green: 0.45, blue: 0.60) : customAccent }
    static var rose: Color { theme == "forest" ? Color(red: 0.68, green: 0.79, blue: 0.61) : theme == "matchaStrawberry" ? Color(red: 0.85, green: 0.58, blue: 0.67) : customAccent }
    static var cream: Color { theme == "softLight" || theme == "matchaStrawberry" ? Color(red: 0.20, green: 0.17, blue: 0.16) : Color(red: 0.96, green: 0.93, blue: 0.91) }
    static var muted: Color { theme == "softLight" || theme == "matchaStrawberry" ? Color(red: 0.43, green: 0.39, blue: 0.37) : Color(red: 0.70, green: 0.66, blue: 0.72) }
    static var lavender: Color { theme == "matchaStrawberry" ? Color(red: 0.82, green: 0.85, blue: 0.50) : theme == "forest" ? Color(red: 0.68, green: 0.79, blue: 0.61) : theme == "plumNoir" ? Color(red: 0.78, green: 0.64, blue: 0.91) : Color(red: 0.78, green: 0.70, blue: 0.94) }
    static var lime: Color { theme == "matchaStrawberry" ? Color(red: 0.88, green: 0.89, blue: 0.55) : Color(red: 0.76, green: 0.92, blue: 0.48) }
    static var sky: Color { Color(red: 0.57, green: 0.81, blue: 0.94) }
    static let matchaStrawberryEventColors: [Color] = [
        Color(red: 0.914, green: 0.788, blue: 0.831), // #E9C9D4
        Color(red: 0.878, green: 0.898, blue: 0.635), // #E0E5A2
        Color(red: 0.847, green: 0.867, blue: 0.502), // #D8DD80
        Color(red: 0.820, green: 0.451, blue: 0.608), // #D1739B
        Color(red: 0.945, green: 0.910, blue: 0.757), // #F1E8C1
        Color(red: 0.855, green: 0.584, blue: 0.667), // #DA95AA
        Color(red: 0.890, green: 0.890, blue: 0.553), // #E3E38D
        Color(red: 0.741, green: 0.365, blue: 0.369), // #BD5D5E
        Color(red: 0.635, green: 0.678, blue: 0.380), // #A2AD61
        Color(red: 0.773, green: 0.588, blue: 0.651)  // #C596A6
    ]
}

private extension Color {
    init?(hex: String) {
        let value = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        guard let number = UInt64(value, radix: 16) else { return nil }
        self.init(red: Double((number >> 16) & 0xFF) / 255, green: Double((number >> 8) & 0xFF) / 255, blue: Double(number & 0xFF) / 255)
    }
    var hexString: String {
        let components = UIColor(self).cgColor.components ?? [0.9, 0.6, 0.73, 1]
        return String(format: "#%02X%02X%02X", Int(components[0] * 255), Int(components[min(1, components.count - 1)] * 255), Int(components[min(2, components.count - 1)] * 255))
    }
}

private enum AnimalPrintAssets {
    static func image(for style: String) -> UIImage? {
        let file = style == "zebra" ? "zebra-print" : "animal-print-reference"
        guard let url = Bundle.main.url(forResource: file, withExtension: "jpeg"),
              let source = UIImage(contentsOfFile: url.path),
              let cgImage = source.cgImage else { return nil }
        guard style != "zebra" else { return source }
        // The existing reference sheet is a 2-column, 3-row collection of real fur textures.
        let column: Int
        let row: Int
        switch style {
        case "cheetah": column = 1; row = 0
        case "leopard": column = 0; row = 1
        case "snakeskin": column = 0; row = 0
        default: return nil
        }
        let width = cgImage.width / 2
        let height = cgImage.height / 3
        let rect = CGRect(x: CGFloat(column * width), y: CGFloat(row * height), width: CGFloat(width), height: CGFloat(height))
        guard let cropped = cgImage.cropping(to: rect) else { return source }
        return UIImage(cgImage: cropped, scale: source.scale, orientation: source.imageOrientation)
    }
}

private struct ThemePrintOverlay: View {
    @AppStorage("myLifeOS.animalPrint") private var printStyle = "none"
    var body: some View {
        Group {
            if printStyle != "none", let texture = AnimalPrintAssets.image(for: printStyle) {
                GeometryReader { geometry in
                    Image(uiImage: texture)
                        .resizable()
                        .scaledToFill()
                        .frame(width: geometry.size.width, height: geometry.size.height)
                        .clipped()
                        .opacity(0.30)
                }
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

private struct ThemeStudioView: View {
    @Environment(\.dismiss) private var dismiss
    @AppStorage("myLifeOS.theme") private var theme = "darkLuxe"
    @AppStorage("myLifeOS.animalPrint") private var animalPrint = "none"
    @AppStorage("myLifeOS.appearance") private var appearance = "dark"
    @AppStorage("myLifeOS.customAccent") private var customAccent = "#E69AB8"
    @State private var accentColor = Color(red: 0.90, green: 0.60, blue: 0.73)

    private let themes: [(id: String, name: String, background: Color, accent: Color)] = [
        ("darkLuxe", "Dark Luxe", Color(red: 0.08, green: 0.06, blue: 0.09), Color(red: 0.90, green: 0.60, blue: 0.73)),
        ("softLight", "Soft Light", Color(red: 0.95, green: 0.92, blue: 0.87), Color(red: 0.72, green: 0.48, blue: 0.52)),
        ("plumNoir", "Plum Noir", Color(red: 0.075, green: 0.045, blue: 0.095), Color(red: 0.78, green: 0.64, blue: 0.91)),
        ("forest", "Forest", Color(red: 0.035, green: 0.075, blue: 0.060), Color(red: 0.68, green: 0.79, blue: 0.61)),
        ("matchaStrawberry", "Matcha Strawberry", Color(red: 0.95, green: 0.91, blue: 0.87), Color(red: 0.82, green: 0.45, blue: 0.60))
    ]
    private let prints = ["none", "zebra", "leopard", "cheetah", "snakeskin"]
    private let gridColumns = [GridItem(.flexible()), GridItem(.flexible())]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 22) {
                    introSection
                    paletteSection
                    printSection
                    accentSection
                    appearanceSection
                    previewSection
                }
                .padding(22)
            }
            .background { ZStack { LifePalette.ink.ignoresSafeArea(); ThemePrintOverlay() } }
            .navigationTitle("Theme Studio")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .confirmationAction) { Button("Done") { dismiss() } } }
        }
        .onAppear { accentColor = Color(hex: customAccent) ?? accentColor }
        .preferredColorScheme(appearance == "dark" ? .dark : appearance == "light" ? .light : nil)
    }

    private var introSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Make it yours.").font(.system(size: 34, design: .serif)).foregroundStyle(LifePalette.cream)
            Text("Choose a palette, a print, and the atmosphere for your workspace.").font(.subheadline).foregroundStyle(LifePalette.muted)
        }
    }

    private var paletteSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            sectionHeading("COLOR PALETTE")
            Text("Matcha Strawberry includes the full ten-color calendar palette.").font(.caption).foregroundStyle(LifePalette.muted)
                .opacity(theme == "matchaStrawberry" ? 1 : 0)
            LazyVGrid(columns: gridColumns, spacing: 12) {
                ForEach(themes, id: \.id) { item in
                    Button { theme = item.id } label: {
                        VStack(alignment: .leading, spacing: 10) {
                            RoundedRectangle(cornerRadius: 12).fill(item.background).frame(height: 68)
                                .overlay(alignment: .bottomTrailing) {
                                    if item.id == "matchaStrawberry" {
                                        HStack(spacing: 4) {
                                            ForEach(Array(LifePalette.matchaStrawberryEventColors.prefix(5).enumerated()), id: \.offset) { _, color in
                                                Circle().fill(color).frame(width: 17, height: 17)
                                            }
                                        }.padding(8)
                                    } else {
                                        Circle().fill(item.accent).frame(width: 28, height: 28).padding(9)
                                    }
                                }
                            HStack {
                                Text(item.name).font(.subheadline.weight(.semibold))
                                Spacer()
                                if theme == item.id { Image(systemName: "checkmark.circle.fill").foregroundStyle(item.accent) }
                            }
                            .foregroundStyle(LifePalette.cream)
                        }
                        .padding(12)
                        .background(LifePalette.panel, in: RoundedRectangle(cornerRadius: 16))
                        .overlay(RoundedRectangle(cornerRadius: 16).stroke(theme == item.id ? LifePalette.bronze : .clear, lineWidth: 2))
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private var printSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            sectionHeading("ANIMAL PRINT")
            LazyVGrid(columns: gridColumns, spacing: 10) {
                ForEach(prints, id: \.self) { printName in
                    Button { animalPrint = printName } label: {
                        VStack(alignment: .leading, spacing: 8) {
                            Group {
                                if printName == "none" {
                                    RoundedRectangle(cornerRadius: 9).fill(LifePalette.panelRaised)
                                        .overlay(Image(systemName: "circle.slash").foregroundStyle(LifePalette.muted))
                                } else if let texture = AnimalPrintAssets.image(for: printName) {
                                    Image(uiImage: texture).resizable().scaledToFill()
                                } else {
                                    RoundedRectangle(cornerRadius: 9).fill(LifePalette.panelRaised)
                                }
                            }
                            .frame(height: 76)
                            .clipShape(RoundedRectangle(cornerRadius: 9))
                            HStack {
                                Text(printName == "none" ? "No print" : printName.capitalized)
                                Spacer(minLength: 2)
                                if animalPrint == printName { Image(systemName: "checkmark.circle.fill").foregroundStyle(LifePalette.bronze) }
                            }
                            .font(.subheadline.weight(.medium))
                            .foregroundStyle(LifePalette.cream)
                        }
                        .padding(10)
                        .frame(maxWidth: .infinity)
                        .background(LifePalette.panel, in: RoundedRectangle(cornerRadius: 12))
                        .overlay(RoundedRectangle(cornerRadius: 12).stroke(animalPrint == printName ? LifePalette.bronze : .clear, lineWidth: 1.5))
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private var accentSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            sectionHeading("CUSTOM ACCENT")
            ColorPicker("Accent color", selection: $accentColor, supportsOpacity: false)
                .onChange(of: accentColor) { value in customAccent = value.hexString }
                .padding(14)
                .background(LifePalette.panel, in: RoundedRectangle(cornerRadius: 12))
        }
    }

    private var appearanceSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            sectionHeading("APPEARANCE")
            Picker("Appearance", selection: $appearance) {
                Text("Dark").tag("dark")
                Text("Light").tag("light")
                Text("System").tag("system")
            }
            .pickerStyle(.segmented)
        }
    }

    private var previewSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            sectionHeading("LIVE PREVIEW")
            HStack(spacing: 12) {
                Image(systemName: "sparkles").font(.title2).foregroundStyle(LifePalette.bronze)
                VStack(alignment: .leading, spacing: 3) {
                    Text("A little more you").font(.system(.headline, design: .serif)).foregroundStyle(LifePalette.cream)
                    Text("Your workspace, your way.").font(.caption).foregroundStyle(LifePalette.muted)
                }
                Spacer()
                Image(systemName: "checkmark").foregroundStyle(LifePalette.bronze)
            }
            .padding(18)
            .background(LifePalette.panel, in: RoundedRectangle(cornerRadius: 16))
        }
    }

    private func sectionHeading(_ title: String) -> some View {
        Text(title).font(.caption.weight(.bold)).tracking(1.5).foregroundStyle(LifePalette.muted)
    }
}
struct ContentView: View {
    @State private var selection: NativeWorkspaceSection? = .overview
    @Namespace private var sidebarSelectionAnimation
    @State private var columnVisibility: NavigationSplitViewVisibility = .automatic
    @State private var workspace = NativeWorkspaceStore()
    @StateObject private var authentication = NativeAuthenticationFactory.makeDevelopmentController(
        projectURL: NativeRuntimeConfiguration.supabaseURL,
        publishableKey: NativeRuntimeConfiguration.supabasePublishableKey
    )
    @StateObject private var syncCoordinator = NativeWorkspaceSyncCoordinator()
    @State private var activeSubject: String?
    @AppStorage("myLifeOS.theme") private var selectedTheme = "darkLuxe"
    @AppStorage("myLifeOS.animalPrint") private var selectedAnimalPrint = "none"
    @AppStorage("myLifeOS.appearance") private var selectedAppearance = "dark"
    @State private var showingThemeStudio = false

    var body: some View {
        NavigationSplitView(columnVisibility: $columnVisibility) {
            ScrollView {
                VStack(alignment: .leading, spacing: 6) {
                    Text("MY LIFE OS")
                        .font(.headline.weight(.semibold))
                        .foregroundStyle(LifePalette.cream)
                        .padding(.horizontal, 16)
                        .padding(.top, 12)
                        .padding(.bottom, 14)

                    ForEach(NativeWorkspaceSection.allCases.filter { $0 != .calendar && $0 != .roadmap }, id: \.self) { section in
                        sidebarButton(for: section)
                    }

                    Text("WORKSPACE")
                        .font(.caption2.weight(.semibold))
                        .tracking(1.5)
                        .foregroundStyle(LifePalette.muted)
                        .padding(.horizontal, 14)
                        .padding(.top, 18)
                        .padding(.bottom, 4)

                    sidebarButton(for: .calendar)
                    sidebarButton(for: .roadmap)

                    Divider().overlay(LifePalette.muted.opacity(0.25)).padding(.horizontal, 10).padding(.top, 14)
                    Button {
                        showingThemeStudio = true
                    } label: {
                        Label("Theme Studio", systemImage: "paintpalette")
                            .font(.body.weight(.medium))
                            .foregroundStyle(LifePalette.cream)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.horizontal, 14)
                            .padding(.vertical, 13)
                            .background(LifePalette.panel, in: RoundedRectangle(cornerRadius: 12))
                    }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier("workspace.sidebar.themeStudio")
                }
                .padding(.horizontal, 10)
                .padding(.vertical, 8)
            }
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
                case .importReview: LegacyWorkspaceReviewView()
                case .recipes: NativeRecipesView(onOpenGroceries: { selection = .groceries })
                case .groceries: NativeGroceriesView()
                case .planner, .habits, .money, .fitness, .home, .calendar, .trading, .personal,
                     .travel, .mystical:
                    NativeFeatureSectionView(section: selection ?? .overview)
                }
            }
            .environmentObject(workspace)
            .environmentObject(syncCoordinator)
            .environmentObject(authentication)
            .background {
                ZStack {
                    LifePalette.ink.ignoresSafeArea()
                    ThemePrintOverlay()
                }
            }
                .accessibilityIdentifier("workspace.detail")
        }
        .navigationSplitViewStyle(.balanced)
        .sheet(isPresented: $showingThemeStudio) {
            ThemeStudioView()
                .presentationDetents([.large])
        }
        .tint(LifePalette.bronze)
        .preferredColorScheme(selectedAppearance == "dark" ? .dark : selectedAppearance == "light" ? .light : nil)
        .task {
            authentication.startObservingAuthChanges()
            await authentication.restoreSession()
            applyAuthenticationState(authentication.state)
        }
        .onReceive(authentication.$state) { state in
            applyAuthenticationState(state)
        }
    }

    @ViewBuilder
    private func sidebarButton(for section: NativeWorkspaceSection) -> some View {
        Button {
            withAnimation(.spring(response: 0.36, dampingFraction: 0.82)) {
                selection = section
            }
        } label: {
            HStack(spacing: 12) {
                Image(systemName: section.symbol)
                    .frame(width: 22)
                    .foregroundStyle(selection == section ? LifePalette.ink : LifePalette.muted)
                Text(section.title)
                    .fontWeight(selection == section ? .semibold : .regular)
                    .foregroundStyle(selection == section ? LifePalette.ink : LifePalette.cream)
                Spacer(minLength: 0)
            }
            .font(.body)
            .padding(.horizontal, 14)
            .padding(.vertical, 13)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background {
                if selection == section {
                    RoundedRectangle(cornerRadius: 12)
                        .fill(LifePalette.lavender)
                        .matchedGeometryEffect(id: "sidebar-active-indicator", in: sidebarSelectionAnimation)
                }
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("workspace.sidebar.\(section)")
        .accessibilityAddTraits(selection == section ? .isSelected : [])
    }

    private func applyAuthenticationState(_ state: NativeAuthState) {
        switch state {
        case .signedIn(let account):
            guard activeSubject != account.userID else { return }
            guard UUID(uuidString: account.userID) != nil else {
                activeSubject = nil
                workspace = NativeWorkspaceStore(namespace: .account(subject: ""))
                return
            }
            activeSubject = account.userID
            workspace = NativeWorkspaceStore(namespace: .account(subject: account.userID))
            Task { await syncCoordinator.synchronize(accountID: account.userID, store: workspace) }
        case .signedOut, .unavailable:
            guard activeSubject != nil else { return }
            activeSubject = nil
            workspace = NativeWorkspaceStore()
        case .awaitingProvider:
            break
        }
    }
}

private struct DailySong: Identifiable {
    let title: String
    let artist: String
    let note: String

    var id: String { "\(title)-\(artist)" }

    var spotifySearchURL: URL {
        var components = URLComponents(string: "https://open.spotify.com/search")!
        components.queryItems = [URLQueryItem(name: "query", value: "\(title) \(artist)")]
        return components.url!
    }
}

private struct SongOfTheDayCard: View {
    private let songs: [DailySong] = [
        DailySong(title: "Good Days", artist: "SZA", note: "A gentle reminder to leave room for better days."),
        DailySong(title: "Ascension (Don't Ever Wonder)", artist: "Maxwell", note: "Smooth, soulful energy for whatever is ahead."),
        DailySong(title: "Get You", artist: "Daniel Caesar feat. Kali Uchis", note: "A dreamy little reset for your day."),
        DailySong(title: "Focus", artist: "H.E.R.", note: "Slow down, tune in, and give yourself some grace."),
        DailySong(title: "Sweet Love", artist: "Anita Baker", note: "A timeless dose of grown-and-sexy R&B."),
        DailySong(title: "Damage", artist: "H.E.R.", note: "For when the mood calls for a little drama."),
        DailySong(title: "On & On", artist: "Erykah Badu", note: "Keep your rhythm and let the day unfold."),
        DailySong(title: "So Into You", artist: "Tamia", note: "A little 90s R&B warmth never hurts."),
        DailySong(title: "Best Part", artist: "Daniel Caesar feat. H.E.R.", note: "Soft, sweet, and easy to keep on repeat."),
        DailySong(title: "Golden", artist: "Jill Scott", note: "A reminder to make today feel like yours.")
    ]

    private var song: DailySong {
        let day = Calendar.current.ordinality(of: .day, in: .year, for: .now) ?? 1
        return songs[(day - 1) % songs.count]
    }

    var body: some View {
        HStack(spacing: 14) {
            ZStack {
                RoundedRectangle(cornerRadius: 14)
                    .fill(LinearGradient(colors: [LifePalette.rose.opacity(0.95), LifePalette.lavender.opacity(0.75), LifePalette.panelRaised], startPoint: .topLeading, endPoint: .bottomTrailing))
                Image(systemName: "waveform")
                    .font(.system(size: 34, weight: .light))
                    .foregroundStyle(LifePalette.cream)
                Image(systemName: "music.note")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(LifePalette.cream)
                    .offset(x: 24, y: -24)
            }
            .frame(width: 92, height: 92)
            .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 5) {
                Text("SONG OF THE DAY")
                    .font(.caption2.weight(.bold))
                    .tracking(1.4)
                    .foregroundStyle(LifePalette.bronze)
                Text(song.title)
                    .font(.system(size: 20, weight: .regular, design: .serif))
                    .foregroundStyle(LifePalette.cream)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
                Text(song.artist)
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(LifePalette.muted)
                    .lineLimit(1)
                Text(song.note)
                    .font(.caption)
                    .foregroundStyle(LifePalette.muted)
                    .lineLimit(2)
                Link(destination: song.spotifySearchURL) {
                    Label("Listen on Spotify", systemImage: "play.circle.fill")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(LifePalette.rose)
                }
                .padding(.top, 2)
            }
            Spacer(minLength: 0)
        }
        .padding(15)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(LifePalette.panel, in: RoundedRectangle(cornerRadius: 18))
        .accessibilityIdentifier("dashboard.songOfTheDay")
    }
}

private struct TodayView: View {
    @EnvironmentObject private var workspace: NativeWorkspaceStore
    @State private var activeEditor: DashboardEditor?
    @State private var showingLegacyWorkspacePicker = false
    @State private var legacyPayload: MyLifeOSWorkspacePayload?
    @State private var legacyReviewError: String?
    @State private var appleCalendarEvents: [TodayAppleCalendarEvent] = []
    @State private var calendarAccessAvailable = false
    private let columns = [GridItem(.flexible(), spacing: 14), GridItem(.flexible(), spacing: 14)]

    private var outstandingTasks: [NativeTask] { workspace.tasks.filter { !$0.isComplete } }

    var body: some View {
        ZStack(alignment: .top) {
            ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                header
                TodayWeatherCard()
                SongOfTheDayCard()
                HStack(spacing: 12) {
                    MetricTile(title: "OPEN TASKS", value: "\(outstandingTasks.count)", symbol: "checklist", accent: LifePalette.bronze).accessibilityIdentifier("dashboard.metric.openTasks")
                    MetricTile(title: "NOTES SAVED", value: "\(workspace.notes.count)", symbol: "note.text", accent: LifePalette.rose).accessibilityIdentifier("dashboard.metric.notesSaved")
                    MetricTile(title: "COMPLETED", value: "\(workspace.tasks.filter(\.isComplete).count)", symbol: "checkmark.seal", accent: LifePalette.cream).accessibilityIdentifier("dashboard.metric.completed")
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
            .padding(26)
            .frame(maxWidth: 1120, alignment: .leading)
            .frame(maxWidth: .infinity, alignment: .topLeading)
        }
        .background(LifePalette.canvas)
        .accessibilityIdentifier("dashboard.scroll")
        }
        .navigationTitle("Today")
        .task { loadThisWeekAppleCalendarEvents() }
        .onReceive(NotificationCenter.default.publisher(for: UIApplication.willEnterForegroundNotification)) { _ in
            loadThisWeekAppleCalendarEvents()
        }
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button {
                    showingLegacyWorkspacePicker = true
                } label: {
                    Label("Review legacy data", systemImage: "doc.text.magnifyingglass")
                }
            }
        }
        .fileImporter(isPresented: $showingLegacyWorkspacePicker, allowedContentTypes: [.json], allowsMultipleSelection: false) { result in
            do {
                guard let url = try result.get().first else { return }
                let accessed = url.startAccessingSecurityScopedResource()
                defer { if accessed { url.stopAccessingSecurityScopedResource() } }
                let data = try Data(contentsOf: url)
                guard data.count <= 10 * 1024 * 1024 else { throw LegacyReviewError.tooLarge }
                legacyPayload = try JSONDecoder().decode(MyLifeOSWorkspacePayload.self, from: data)
                legacyReviewError = nil
            } catch {
                legacyReviewError = "The selected JSON could not be reviewed. No workspace data was changed."
            }
        }
        .sheet(isPresented: Binding(
            get: { legacyPayload != nil },
            set: { if !$0 { legacyPayload = nil } }
        )) {
            if let payload = legacyPayload {
                LegacyWorkspaceReviewScreen(payload: payload)
            }
        }
        .alert("Legacy workspace review", isPresented: Binding(
            get: { legacyReviewError != nil },
            set: { if !$0 { legacyReviewError = nil } }
        )) {
            Button("OK", role: .cancel) { legacyReviewError = nil }
        } message: {
            Text(legacyReviewError ?? "")
        }
        .sheet(item: $activeEditor) { editor in
            DashboardRecordEditor(editor: editor).environmentObject(workspace)
                .accessibilityIdentifier("dashboard.editor.sheet")
        }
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
            ForEach(workspace.schedule) { item in
                ScheduleLine(time: item.time, title: item.title)
            }
            if workspace.schedule.isEmpty {
                Text("Your schedule will appear here once you add your day.")
                    .font(.caption).foregroundStyle(LifePalette.muted)
            }
            Divider().overlay(LifePalette.muted.opacity(0.35))
            HStack {
                Label("THIS WEEK", systemImage: "calendar.badge.clock")
                    .font(.caption.weight(.semibold))
                    .tracking(1)
                    .foregroundStyle(LifePalette.lavender)
                Spacer()
                Text(thisWeekRangeLabel)
                    .font(.caption2)
                    .foregroundStyle(LifePalette.muted)
            }
            if !calendarAccessAvailable {
                Text("Connect Apple Calendar in the Calendar tab to show your events here.")
                    .font(.caption)
                    .foregroundStyle(LifePalette.muted)
            } else if appleCalendarEvents.isEmpty {
                Text("No Apple Calendar events scheduled this week.")
                    .font(.caption)
                    .foregroundStyle(LifePalette.muted)
            } else {
                ForEach(appleCalendarEvents) { event in
                    VStack(alignment: .leading, spacing: 3) {
                        Text(event.title)
                            .font(.subheadline.weight(.medium))
                            .foregroundStyle(LifePalette.cream)
                            .fixedSize(horizontal: false, vertical: true)
                        Text(event.isAllDay ? "\(event.start.formatted(.dateTime.weekday(.wide))) · All day" : "\(event.start.formatted(.dateTime.weekday(.wide))) · \(event.start.formatted(date: .omitted, time: .shortened))–\(event.end.formatted(date: .omitted, time: .shortened))")
                            .font(.caption2)
                            .foregroundStyle(LifePalette.muted)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.vertical, 3)
                }
            }
            Button { activeEditor = .schedule } label: { Label("Edit schedule", systemImage: "plus") }
                .font(.caption.weight(.semibold))
                .accessibilityIdentifier("dashboard.editor.schedule")
        }
    }

    private var calendarCard: some View {
        DashboardCard(title: "THIS MONTH", subtitle: Date.now.formatted(.dateTime.month(.wide).year()), symbol: "calendar") {
            let days = calendarDays
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 4), count: 7), spacing: 7) {
                ForEach(["weekday-S","weekday-M","weekday-T1","weekday-W","weekday-T2","weekday-F","weekday-S2"], id: \.self) { day in
                    Text(String(day.suffix(1))).font(.caption2.weight(.semibold)).foregroundStyle(LifePalette.muted)
                }
                ForEach(Array(days.enumerated()), id: \.offset) { _, day in
                    Text(day.map(String.init) ?? "")
                        .font(.caption)
                        .frame(maxWidth: .infinity, minHeight: 25)
                        .background(day == Calendar.current.component(.day, from: .now) ? LifePalette.bronze : .clear, in: Circle())
                        .foregroundStyle(day == Calendar.current.component(.day, from: .now) ? LifePalette.ink : LifePalette.cream)
                }
            }
            ForEach(workspace.calendarEntries.prefix(2)) { entry in
                Text("\(entry.date.formatted(date: .abbreviated, time: .omitted)) · \(entry.title)")
                    .font(.caption).foregroundStyle(LifePalette.cream)
            }
            ForEach(appleCalendarEvents.filter { Calendar.current.isDate($0.start, equalTo: .now, toGranularity: .month) }) { event in
                HStack(spacing: 7) { Circle().fill(LifePalette.lavender).frame(width: 6, height: 6); Text("\(event.start.formatted(date: .abbreviated, time: .shortened)) · \(event.title)").font(.caption).foregroundStyle(LifePalette.cream) }
            }
            Button { activeEditor = .calendar } label: { Label("Add event", systemImage: "plus") }
                .font(.caption.weight(.semibold))
                .accessibilityIdentifier("dashboard.editor.calendar")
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
                Text(workspace.savings.savedAmount, format: .currency(code: Locale.current.currency?.identifier ?? "USD"))
                    .font(.system(size: 27, weight: .medium, design: .serif)).foregroundStyle(LifePalette.cream)
                Text("of \(workspace.savings.targetAmount.formatted(.currency(code: Locale.current.currency?.identifier ?? "USD")))")
                    .font(.caption).foregroundStyle(LifePalette.muted)
            }
            ProgressView(value: workspace.savings.targetAmount > 0 ? min(1, NSDecimalNumber(decimal: workspace.savings.savedAmount).dividing(by: NSDecimalNumber(decimal: workspace.savings.targetAmount)).doubleValue) : 0)
                .tint(LifePalette.bronze)
            Text("\(workspace.savings.goalName) · \(workspace.savings.weeklyContribution.formatted(.currency(code: Locale.current.currency?.identifier ?? "USD"))) weekly")
                .font(.caption2).foregroundStyle(LifePalette.muted)
            Text("\(workspace.bills.filter { !$0.isPaid }.count) unpaid bills")
                .font(.caption2).foregroundStyle(LifePalette.muted)
            ForEach(workspace.bills.prefix(2)) { bill in
                Button { workspace.toggleBillPaid(bill) } label: {
                    HStack {
                        Image(systemName: bill.isPaid ? "checkmark.circle.fill" : "circle")
                        Text(bill.title).lineLimit(1)
                        Spacer()
                        Text(bill.amount, format: .currency(code: Locale.current.currency?.identifier ?? "USD"))
                    }.font(.caption).foregroundStyle(LifePalette.cream)
                }.buttonStyle(.plain)
            }
            HStack {
                Button("Savings") { activeEditor = .savings }
                    .accessibilityIdentifier("dashboard.editor.savings")
                Button("Add bill") { activeEditor = .bill }
                    .accessibilityIdentifier("dashboard.editor.bill")
            }.font(.caption.weight(.semibold))
        }
    }

    private var wellnessCard: some View {
        DashboardCard(title: "WELLNESS", subtitle: "A little care counts", symbol: "heart") {
            HStack {
                HabitLine(title: "\(workspace.wellness.waterOunces) oz water", symbol: "drop.fill")
                Spacer()
                Button("+8 oz") { workspace.updateWellness(waterOunces: workspace.wellness.waterOunces + 8) }
                    .font(.caption.weight(.semibold))
            }
            HStack {
                HabitLine(title: "\(String(format: "%.1f", workspace.wellness.runningMiles)) miles today", symbol: "figure.run")
                Spacer()
                Button("Log run") { activeEditor = .wellness }
                    .font(.caption.weight(.semibold))
                    .accessibilityIdentifier("dashboard.editor.wellness")
            }
        }
    }

    private var thisWeekRangeLabel: String {
        var calendar = Calendar.current
        calendar.firstWeekday = 2
        guard let interval = calendar.dateInterval(of: .weekOfYear, for: .now) else { return "MON–SUN" }
        let end = calendar.date(byAdding: .day, value: -1, to: interval.end) ?? interval.end
        return "\(interval.start.formatted(.dateTime.month(.abbreviated).day()))–\(end.formatted(.dateTime.month(.abbreviated).day()))"
    }

    @MainActor
    private func loadThisWeekAppleCalendarEvents() {
        let status = EKEventStore.authorizationStatus(for: .event)
        if #available(iOS 17.0, *) {
            calendarAccessAvailable = status == .fullAccess
        } else {
            calendarAccessAvailable = status == .authorized
        }
        guard calendarAccessAvailable else {
            appleCalendarEvents = []
            return
        }
        var calendar = Calendar.current
        calendar.firstWeekday = 2
        guard let interval = calendar.dateInterval(of: .weekOfYear, for: .now) else {
            appleCalendarEvents = []
            return
        }
        let store = EKEventStore()
        let predicate = store.predicateForEvents(withStart: interval.start, end: interval.end, calendars: nil)
        appleCalendarEvents = store.events(matching: predicate)
            .sorted { $0.startDate < $1.startDate }
            .map {
                TodayAppleCalendarEvent(
                    id: $0.eventIdentifier ?? "\($0.title ?? "event")-\($0.startDate.timeIntervalSince1970)",
                    title: ($0.title ?? "").trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? "Untitled event" : ($0.title ?? "Untitled event"),
                    start: $0.startDate,
                    end: $0.endDate,
                    isAllDay: $0.isAllDay
                )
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




private struct TodayAppleCalendarEvent: Identifiable {
    let id: String
    let title: String
    let start: Date
    let end: Date
    let isAllDay: Bool
}

private enum DashboardEditor: String, Identifiable {
    case schedule, calendar, savings, bill, wellness
    var id: String { rawValue }
    var title: String {
        switch self {
        case .schedule: "Edit schedule"
        case .calendar: "Add calendar event"
        case .savings: "Savings tracker"
        case .bill: "Add bill"
        case .wellness: "Log running"
        }
    }
}

private struct DashboardRecordEditor: View {
    @EnvironmentObject private var workspace: NativeWorkspaceStore
    @Environment(\.dismiss) private var dismiss
    let editor: DashboardEditor
    @State private var title = ""
    @State private var time = ""
    @State private var notes = ""
    @State private var amount = ""
    @State private var target = ""
    @State private var saved = ""
    @State private var weekly = ""
    @State private var date = Date.now
    @State private var miles = ""

    var body: some View {
        NavigationStack {
            Form {
                switch editor {
                case .schedule:
                    Section("Schedule item") {
                        TextField("Time (e.g. 8:00 AM)", text: $time)
                        TextField("Activity", text: $title)
                    }
                case .calendar:
                    Section("Event details") {
                        TextField("Event title", text: $title)
                        DatePicker("Date and time", selection: $date)
                        TextField("Notes (optional)", text: $notes, axis: .vertical)
                    }
                case .savings:
                    Section("Savings goal") {
                        TextField("Goal name", text: $title)
                        TextField("Target amount", text: $target).keyboardType(.decimalPad)
                        TextField("Amount saved", text: $saved).keyboardType(.decimalPad)
                        TextField("Weekly contribution", text: $weekly).keyboardType(.decimalPad)
                    }
                case .bill:
                    Section("Bill details") {
                        TextField("Bill name", text: $title)
                        TextField("Amount", text: $amount).keyboardType(.decimalPad)
                        DatePicker("Due date", selection: $date, displayedComponents: .date)
                    }
                case .wellness:
                    Section("Running log") {
                        TextField("Miles completed today", text: $miles).keyboardType(.decimalPad)
                        Text("Water intake can be updated directly on the dashboard.")
                            .font(.footnote).foregroundStyle(.secondary)
                    }
                }
            }
            .navigationTitle(editor.title)
            .accessibilityIdentifier("dashboard.editor.form")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { save(); dismiss() }
                        .disabled(!canSave)
                }
            }
        }
        .presentationDetents([.medium, .large])
    }

    private var canSave: Bool {
        switch editor {
        case .schedule: !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && !time.isEmpty
        case .calendar: !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        case .savings: Decimal(string: target) != nil && Decimal(string: saved) != nil && Decimal(string: weekly) != nil
        case .bill: !title.isEmpty && Decimal(string: amount) != nil
        case .wellness: Double(miles) != nil
        }
    }

    private func save() {
        switch editor {
        case .schedule: workspace.addScheduleItem(time: time, title: title)
        case .calendar: workspace.addCalendarEntry(date: date, title: title, notes: notes)
        case .savings:
            workspace.updateSavings(NativeSavingsRecord(
                goalName: title.isEmpty ? "Savings goal" : title,
                targetAmount: Decimal(string: target) ?? 0,
                savedAmount: Decimal(string: saved) ?? 0,
                weeklyContribution: Decimal(string: weekly) ?? 0
            ))
        case .bill: workspace.addBill(title: title, amount: Decimal(string: amount) ?? 0, dueDate: date)
        case .wellness: workspace.updateWellness(runningMiles: workspace.wellness.runningMiles + (Double(miles) ?? 0))
        }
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
         .background(LifePalette.panel, in: RoundedRectangle(cornerRadius: 18))
        .overlay(RoundedRectangle(cornerRadius: 18).stroke(LifePalette.lavender.opacity(0.16), lineWidth: 1))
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
                    Circle().fill(LifePalette.lavender.opacity(0.10)).frame(width: 100, height: 100).blur(radius: 25).offset(x: 25, y: -25)
                }
        )
         .overlay(RoundedRectangle(cornerRadius: 18).stroke(LifePalette.lavender.opacity(0.22), lineWidth: 1))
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
        .background(LifePalette.canvas)
        .accessibilityIdentifier("tasks.list")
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
    @State private var editingNote: NativeNote?
    @State private var isSelecting = false
    @State private var selectedNoteIDs: Set<UUID> = []
    @State private var showingDeleteConfirmation = false

    private var allNotesSelected: Bool {
        !workspace.notes.isEmpty && selectedNoteIDs.count == workspace.notes.count
    }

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
            Section {
                if workspace.notes.isEmpty {
                    EmptyStateView(title: "No notes yet", symbol: "note.text", message: "Your notes will be stored on this device.")
                } else {
                    ForEach(workspace.notes) { note in
                        Button {
                            if isSelecting {
                                toggleSelection(for: note)
                            } else {
                                editingNote = note
                            }
                        } label: {
                            HStack(alignment: .top, spacing: 12) {
                                if isSelecting {
                                    Image(systemName: selectedNoteIDs.contains(note.id) ? "checkmark.circle.fill" : "circle")
                                        .font(.title3)
                                        .foregroundStyle(selectedNoteIDs.contains(note.id) ? LifePalette.bronze : LifePalette.muted)
                                        .padding(.top, 2)
                                }
                                VStack(alignment: .leading, spacing: 6) {
                                    Text(note.text)
                                        .foregroundStyle(LifePalette.cream)
                                        .multilineTextAlignment(.leading)
                                        .frame(maxWidth: .infinity, alignment: .leading)
                                    Text(note.createdAt.formatted(date: .abbreviated, time: .shortened))
                                        .font(.caption).foregroundStyle(LifePalette.muted)
                                }
                                if !isSelecting {
                                    Image(systemName: "pencil")
                                        .font(.caption)
                                        .foregroundStyle(LifePalette.muted)
                                }
                            }
                            .padding(.vertical, 5)
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel(isSelecting ? "Select note: \(note.text)" : "Edit note: \(note.text)")
                        .accessibilityAddTraits(isSelecting && selectedNoteIDs.contains(note.id) ? .isSelected : [])
                    }
                    .onDelete(perform: workspace.deleteNotes)
                }
            } header: {
                HStack {
                    Text("Your notes")
                    Spacer()
                    if isSelecting {
                        Text("\(selectedNoteIDs.count) selected")
                            .font(.caption)
                            .foregroundStyle(LifePalette.muted)
                    }
                }
            }
        }
        .scrollContentBackground(.hidden)
        .background(LifePalette.canvas)
        .accessibilityIdentifier("notes.list")
        .navigationTitle("Notes")
        .toolbar {
            ToolbarItemGroup(placement: .topBarTrailing) {
                if isSelecting {
                    Button(allNotesSelected ? "Deselect all" : "Select all") {
                        selectedNoteIDs = allNotesSelected ? [] : Set(workspace.notes.map(\.id))
                    }
                    .disabled(workspace.notes.isEmpty)
                    Button(role: .destructive) {
                        showingDeleteConfirmation = true
                    } label: {
                        Image(systemName: "trash")
                    }
                    .disabled(selectedNoteIDs.isEmpty)
                    Button("Done") {
                        isSelecting = false
                        selectedNoteIDs.removeAll()
                    }
                } else {
                    Button("Select") {
                        isSelecting = true
                    }
                    .disabled(workspace.notes.isEmpty)
                }
            }
        }
        .sheet(item: $editingNote) { note in
            NativeNoteEditor(note: note) { updatedText in
                workspace.updateNote(note, text: updatedText)
            }
        }
        .confirmationDialog(
            "Delete \(selectedNoteIDs.count) selected note(s)?",
            isPresented: $showingDeleteConfirmation,
            titleVisibility: .visible
        ) {
            Button("Delete selected notes", role: .destructive) {
                workspace.deleteNotes(ids: selectedNoteIDs)
                selectedNoteIDs.removeAll()
                isSelecting = false
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("This action cannot be undone.")
        }
    }

    private func toggleSelection(for note: NativeNote) {
        if selectedNoteIDs.contains(note.id) {
            selectedNoteIDs.remove(note.id)
        } else {
            selectedNoteIDs.insert(note.id)
        }
    }
}

private struct NativeNoteEditor: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var workspace: NativeWorkspaceStore
    @State private var text: String
    @State private var showingConvert = false
    let note: NativeNote
    let onSave: (String) -> Void

    init(note: NativeNote, onSave: @escaping (String) -> Void) {
        self.note = note
        self.onSave = onSave
        _text = State(initialValue: note.text)
    }

    private var cleanedText: String {
        text.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Note") {
                    TextField("Write your note…", text: $text, axis: .vertical)
                        .lineLimit(8...20)
                }
                Section {
                    Text("Created \(note.createdAt.formatted(date: .abbreviated, time: .shortened))")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            .navigationTitle("Edit note")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .bottomBar) {
                    Button { showingConvert = true } label: { Label("Convert To", systemImage: "arrow.trianglehead.2.clockwise.rotate.90") }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        onSave(cleanedText)
                        dismiss()
                    }
                    .disabled(cleanedText.isEmpty || cleanedText == note.text)
                }
            }
        }
        .sheet(isPresented: $showingConvert) {
            NativeNoteConversionSheet(note: NativeNote(id: note.id, text: cleanedText, createdAt: note.createdAt))
                .environmentObject(workspace)
        }
        .preferredColorScheme(.dark)
        .presentationDetents([.medium, .large])
    }
}


private struct RecoveryBackupDocument: FileDocument {
    static var readableContentTypes: [UTType] { [.json] }
    var data: Data
    init(data: Data = Data()) { self.data = data }
    init(configuration: ReadConfiguration) throws {
        guard let data = configuration.file.regularFileContents else { throw CocoaError(.fileReadCorruptFile) }
        self.data = data
    }
    func fileWrapper(configuration: WriteConfiguration) throws -> FileWrapper {
        FileWrapper(regularFileWithContents: data)
    }
}

private struct WorkspaceRoadmapView: View {
    @EnvironmentObject private var workspace: NativeWorkspaceStore
    @EnvironmentObject private var syncCoordinator: NativeWorkspaceSyncCoordinator
    @EnvironmentObject private var authentication: NativeAuthenticationController
    @State private var backupDocument: RecoveryBackupDocument?
    @State private var showingExporter = false
    @State private var showingImporter = false
    @State private var showingRestoreConfirmation = false
    @State private var importedData: Data?
    @State private var statusMessage = ""
    @State private var showingStatus = false
    @State private var showingUploadApproval = false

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
            Section("Backup & recovery") {
                Text("Export a portable copy of your tasks, notes, schedule, calendar, bills, savings, habits, and wellness records.")
                    .font(.footnote).foregroundStyle(.secondary)
                Button { exportBackup() } label: { Label("Export recovery backup", systemImage: "square.and.arrow.up") }
                Button { showingImporter = true } label: { Label("Choose backup to restore", systemImage: "folder") }
                if importedData != nil {
                    Text("Backup selected. Restoring will replace this device's current local workspace.")
                        .font(.caption).foregroundStyle(.secondary)
                    Button("Confirm restore", role: .destructive) { showingRestoreConfirmation = true }
                }
            }
            Section("Account & cloud sync") {
                Text(syncStatusDescription)
                    .font(.footnote).foregroundStyle(.secondary)
                Button("Check cloud workspace") {
                    if case .signedIn(let account) = authentication.state {
                        Task { await syncCoordinator.synchronize(accountID: account.userID, store: workspace) }
                    }
                }
                .disabled(!isAuthenticated)
                if syncCoordinator.status == .localUploadNeedsApproval, case .signedIn(let account) = authentication.state {
                    Button("Approve first cloud backup", role: .none) { showingUploadApproval = true }
                        .confirmationDialog("Upload this device's records as the first cloud backup?", isPresented: $showingUploadApproval) {
                            Button("Upload my local records") {
                                Task { await syncCoordinator.uploadLocalAfterApproval(accountID: account.userID, store: workspace) }
                            }
                            Button("Cancel", role: .cancel) {}
                        }
                }
            }
        }
        .scrollContentBackground(.hidden)
        .background(LifePalette.canvas)
        .accessibilityIdentifier("workspace.roadmap.list")
        .navigationTitle("Workspace")
        .fileExporter(isPresented: $showingExporter, document: backupDocument, contentType: .json, defaultFilename: "MyLifeOS-Recovery-Backup") { result in
            if case .failure = result { showStatus("Backup export failed.") }
        }
        .fileImporter(isPresented: $showingImporter, allowedContentTypes: [.json], allowsMultipleSelection: false) { result in
            do {
                guard let url = try result.get().first else { return }
                let accessed = url.startAccessingSecurityScopedResource()
                defer { if accessed { url.stopAccessingSecurityScopedResource() } }
                let data = try Data(contentsOf: url)
                guard data.count <= 10 * 1024 * 1024 else { throw NativeWorkspaceStore.RecoveryBackupError.tooLarge }
                importedData = data
            } catch { showStatus("That backup file could not be opened.") }
        }
        .confirmationDialog("Replace the current local workspace with this backup?", isPresented: $showingRestoreConfirmation, titleVisibility: .visible) {
            Button("Replace workspace", role: .destructive) { restoreBackup() }
            Button("Cancel", role: .cancel) {}
        }
        .alert("Backup & recovery", isPresented: $showingStatus) {
            Button("OK", role: .cancel) {}
        } message: { Text(statusMessage) }
        .onChange(of: syncCoordinator.status) { newStatus in
            if newStatus == .restored { showStatus("Your cloud workspace was restored to this device.") }
            if case .unavailable(let reason) = newStatus { showStatus(reason) }
        }
    }

    private var isAuthenticated: Bool {
        if case .signedIn = authentication.state { return true }
        return false
    }

    private var syncStatusDescription: String {
        switch syncCoordinator.status {
        case .idle: "Cloud sync has not started."
        case .checking: "Checking your private cloud workspace…"
        case .current: "Cloud workspace is up to date."
        case .restored: "Cloud workspace restored to this device."
        case .localUploadNeedsApproval: "Local records are ready for an initial upload. Nothing has been uploaded yet."
        case .firstSyncNeedsReview: "Both this device and the cloud have records. Review is required before choosing either copy."
        case .conflictNeedsReview: "A revision conflict needs review. Neither copy was overwritten."
        case .noRemoteData: "No cloud records were found."
        case .unavailable(let reason): reason
        }
    }

    private func exportBackup() {
        do {
            backupDocument = RecoveryBackupDocument(data: try workspace.makeRecoveryBackup())
            showingExporter = true
        } catch { showStatus("Backup export failed.") }
    }

    private func restoreBackup() {
        guard let importedData else { return }
        do {
            try workspace.restoreRecoveryBackup(importedData)
            self.importedData = nil
            showStatus("Backup restored successfully.")
        } catch {
            self.importedData = nil
            showStatus("Restore was rejected. Existing records were left unchanged.")
        }
    }

    private func showStatus(_ value: String) {
        statusMessage = value
        showingStatus = true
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


private enum LegacyReviewError: Error { case tooLarge }

private struct LegacyWorkspaceReviewScreen: View {
    let payload: MyLifeOSWorkspacePayload
    @Environment(\.dismiss) private var dismiss
    private var review: MyLifeOSWorkspaceImportReview { MyLifeOSWorkspaceImportReview(payload: payload) }

    var body: some View {
        NavigationStack {
            List {
                Section("Import snapshot") {
                    LabeledContent("Fields present", value: "\(review.presentFieldCount)")
                    LabeledContent("Audited fields missing", value: "\(review.missingFieldCount)")
                    LabeledContent("Unrecognized fields retained", value: "\(review.unrecognizedKeys.count)")
                    LabeledContent("Collection records", value: "\(review.totalCollectionRecords)")
                    Text("Read-only preview. Nothing is imported, merged, or uploaded from this screen.")
                        .font(.footnote).foregroundStyle(.secondary)
                }
                Section("Collections") {
                    ForEach(review.collectionFields) { field in
                        fieldRow(field)
                    }
                }
                Section("Settings and scalar values") {
                    ForEach(review.nonCollectionFields) { field in
                        fieldRow(field)
                    }
                }
            }
            .scrollContentBackground(.hidden)
            .background(LifePalette.canvas)
            .navigationTitle("Legacy data review")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Close") { dismiss() }
                }
            }
        }
        .preferredColorScheme(.dark)
    }

    @ViewBuilder
    private func fieldRow(_ field: MyLifeOSWorkspaceImportReview.Field) -> some View {
        VStack(alignment: .leading, spacing: 5) {
            HStack {
                Text(field.key).font(.subheadline.weight(.semibold))
                Spacer()
                Text(field.isPresent ? field.valueType : "Missing")
                    .font(.caption).foregroundStyle(.secondary)
            }
            HStack {
                Text(field.kind.rawValue.capitalized)
                if let count = field.recordCount { Text("· \(count) records") }
                if field.kind == .unknown { Text("· preserved as unknown") }
            }
            .font(.caption2).foregroundStyle(.secondary)
            if let sourceJSON = field.sourceJSON {
                Text(sourceJSON)
                    .font(.system(.caption2, design: .monospaced))
                    .textSelection(.enabled)
                    .foregroundStyle(LifePalette.cream)
            } else {
                Text("Not present in source payload; no default will be inserted.")
                    .font(.caption2).foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 4)
        .listRowBackground(LifePalette.panel)
    }
}


private struct NativeFeatureSectionView: View {
    let section: NativeWorkspaceSection
    var body: some View {
        Group {
            if section == .planner { NativePlannerView() }
            else if section == .habits { NativeHabitsView() }
            else if section == .money { NativeMoneyView() }
            else if section == .fitness { NativeHealthFitnessView() }
            else if section == .home { NativeHomeView() }
            else if section == .calendar { NativeAppleCalendarView() }
            else { NativeFeaturePlaceholderView(section: section) }
        }
    }
}

private struct NativeMoneyTransaction: Identifiable, Codable, Equatable {
    var id = UUID()
    var date: Date
    var title: String
    var category: String
    var amount: Decimal
    var notes: String
    var transactionID: String? = nil
}

private struct NativeMoneyBudget: Identifiable, Codable, Equatable {
    var id = UUID()
    var category: String
    var monthlyLimit: Decimal
}

private struct NativeMoneyView: View {
    @EnvironmentObject private var workspace: NativeWorkspaceStore
    @State private var showingBillEditor = false
    @State private var editingBill: NativeBill?
    @State private var showingSavingsEditor = false
    @State private var showingTransactionEditor = false
    @State private var showingBudgetEditor = false
    @State private var transactions: [NativeMoneyTransaction] = Self.load([NativeMoneyTransaction].self, key: "native.money.transactions.v1")
    @State private var budgets: [NativeMoneyBudget] = Self.load([NativeMoneyBudget].self, key: "native.money.budgets.v1")
    @State private var searchText = ""
    @State private var selectedCategory = "All"
    @State private var selectedMonth = Calendar.current.dateInterval(of: .month, for: .now)?.start ?? .now
    @State private var showingStatementImporter = false
    @State private var importMessage: String?
    @State private var pendingImportedTransactions: [NativeMoneyTransaction] = []

    private static func load<T: Decodable>(_ type: T.Type, key: String) -> T {
        guard let data = UserDefaults.standard.data(forKey: key),
              let value = try? JSONDecoder().decode(T.self, from: data) else {
            if T.self == [NativeMoneyTransaction].self { return [] as! T }
            return [] as! T
        }
        return value
    }
    private func persistTransactions() {
        guard let data = try? JSONEncoder().encode(transactions) else { return }
        UserDefaults.standard.set(data, forKey: "native.money.transactions.v1")
    }
    private func persistBudgets() {
        guard let data = try? JSONEncoder().encode(budgets) else { return }
        UserDefaults.standard.set(data, forKey: "native.money.budgets.v1")
    }
    @State private var showingSavedBillsRestoreConfirmation = false
    @State private var savedBillsRestoreMessage: String?

    private var recoverableDeviceBills: [NativeBill] {
        let localBills = NativeWorkspaceStore().bills
        return localBills.filter { local in
            !workspace.bills.contains { current in
                current.title.caseInsensitiveCompare(local.title) == .orderedSame &&
                current.amount == local.amount &&
                current.dueDate == local.dueDate
            }
        }
    }

    private var monthBills: [NativeBill] {
        workspace.bills.filter { $0.dueDate.map { Calendar.current.isDate($0, equalTo: .now, toGranularity: .month) } ?? false }
    }
    private var monthlyTotal: Decimal { monthBills.reduce(0) { $0 + $1.amount } }
    private var paidTotal: Decimal { monthBills.filter(\.isPaid).reduce(0) { $0 + $1.amount } }
    private var upcomingTotal: Decimal {
        workspace.bills.filter { !$0.isPaid && ($0.dueDate.map { $0 >= Calendar.current.startOfDay(for: .now) } ?? true) }.reduce(0) { $0 + $1.amount }
    }
    private var progress: Double {
        guard workspace.savings.targetAmount > 0 else { return 0 }
        return min(1, max(0, NSDecimalNumber(decimal: workspace.savings.savedAmount / workspace.savings.targetAmount).doubleValue))
    }
    private var monthTransactions: [NativeMoneyTransaction] {
        transactions.filter { Calendar.current.isDate($0.date, equalTo: selectedMonth, toGranularity: .month) }
    }
    private var previousMonth: Date {
        Calendar.current.date(byAdding: .month, value: -1, to: selectedMonth) ?? selectedMonth
    }
    private var currentSpend: Decimal { monthTransactions.filter { $0.category != "Income" && $0.category != "Transfers" }.reduce(0) { $0 + $1.amount } }
    private var previousSpend: Decimal {
        transactions.filter { $0.category != "Income" && $0.category != "Transfers" && Calendar.current.isDate($0.date, equalTo: previousMonth, toGranularity: .month) }.reduce(0) { $0 + $1.amount }
    }
    private var categoryTotals: [(category: String, amount: Decimal)] {
        Dictionary(grouping: monthTransactions.filter { $0.category != "Income" && $0.category != "Transfers" }, by: \.category)
            .map { (category: $0.key, amount: $0.value.reduce(0) { $0 + $1.amount }) }
            .sorted { $0.amount > $1.amount }
    }
    private var filteredTransactions: [NativeMoneyTransaction] {
        monthTransactions.filter {
            (selectedCategory == "All" || $0.category == selectedCategory) &&
            (searchText.isEmpty || $0.title.localizedCaseInsensitiveContains(searchText) || $0.category.localizedCaseInsensitiveContains(searchText) || $0.notes.localizedCaseInsensitiveContains(searchText))
        }.sorted { $0.date > $1.date }
    }
    private let transactionCategoryOptions = ["Income", "Transfers", "Housing", "Transportation", "Groceries", "Dining", "Shopping", "Utilities", "Health", "Entertainment", "Travel", "Other"]

    private func updateTransactionCategory(_ transaction: NativeMoneyTransaction, to category: String) {
        guard let index = transactions.firstIndex(where: { $0.id == transaction.id }) else { return }
        transactions[index].category = category
        persistTransactions()
        if selectedCategory != "All" && selectedCategory != category {
            selectedCategory = "All"
        }
    }

    private var categories: [String] {
        ["All"] + Array(Set(transactions.map(\.category))).sorted()
    }
    private var totalBudget: Decimal { budgets.reduce(0) { $0 + $1.monthlyLimit } }
    private var budgetProgress: Double {
        guard totalBudget > 0 else { return 0 }
        return min(1, NSDecimalNumber(decimal: currentSpend / totalBudget).doubleValue)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                Text("MY LIFE OS  /  MONEY").font(.caption.weight(.semibold)).tracking(2).foregroundStyle(LifePalette.bronze)
                Text("Your money, in view.").font(.system(size: 36, weight: .regular, design: .serif)).foregroundStyle(LifePalette.cream)
                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                    moneyMetric("BILLS THIS MONTH", value: monthlyTotal, symbol: "calendar")
                    moneyMetric("PAID THIS MONTH", value: paidTotal, symbol: "checkmark.circle")
                    moneyMetric("STILL UPCOMING", value: upcomingTotal, symbol: "clock")
                    moneyMetric("SAVINGS BALANCE", value: workspace.savings.savedAmount, symbol: "banknote")
                }

                VStack(alignment: .leading, spacing: 5) { Text("MAIN JOB TAKE-HOME").font(.caption2.weight(.semibold)).foregroundStyle(LifePalette.muted); Text("$2,000 every two weeks").font(.system(.title3, design: .serif)).foregroundStyle(LifePalette.cream); Text("Payday dates are not set.").font(.caption).foregroundStyle(LifePalette.muted) }.padding(15).frame(maxWidth: .infinity, alignment: .leading).background(LifePalette.panel, in: RoundedRectangle(cornerRadius: 14))
                spendingSection
                budgetSection
                transactionSection
                savingsSection
                billsSection

                Text("Transactions and budgets are stored locally on this iPad. Bill and savings records continue using your existing workspace storage.")
                    .font(.caption).foregroundStyle(LifePalette.muted)
            }.padding(22).frame(maxWidth: 1000, alignment: .leading)
        }
        .background(LifePalette.canvas)
        .onAppear(perform: seedDefaultBillsIfNeeded)
        .fileImporter(isPresented: $showingStatementImporter, allowedContentTypes: [.commaSeparatedText, .plainText, .pdf], allowsMultipleSelection: false) { result in importStatement(result) }
        .alert("Bank statement import", isPresented: Binding(get: { importMessage != nil }, set: { if !$0 { importMessage = nil } })) { Button("OK", role: .cancel) { importMessage = nil } } message: { Text(importMessage ?? "") }
        .sheet(isPresented: $showingBillEditor) { NativeBillEditor() }
        .confirmationDialog("Restore saved bills from this iPad?", isPresented: $showingSavedBillsRestoreConfirmation, titleVisibility: .visible) {
            Button("Copy \(recoverableDeviceBills.count) saved bills") {
                let source = NativeWorkspaceStore().bills
                let imported = workspace.mergeDeviceLocalBills(source)
                savedBillsRestoreMessage = imported == 0
                    ? "No new bills needed to be copied."
                    : "\(imported) saved bill(s) restored. Existing bills were kept."
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("This copies bills into the current workspace. It does not delete or overwrite your existing bills on this iPad.")
        }
        .alert("Saved bills", isPresented: Binding(get: { savedBillsRestoreMessage != nil }, set: { if !$0 { savedBillsRestoreMessage = nil } })) {
            Button("OK", role: .cancel) { savedBillsRestoreMessage = nil }
        } message: { Text(savedBillsRestoreMessage ?? "") }
        .sheet(item: $editingBill) { bill in NativeBillEditor(existing: bill) }
        .sheet(isPresented: Binding(get: { !pendingImportedTransactions.isEmpty }, set: { if !$0 { pendingImportedTransactions = [] } })) { NativeStatementImportReview(transactions: pendingImportedTransactions) { approved in transactions.append(contentsOf: approved); persistTransactions(); pendingImportedTransactions = []; importMessage = "Imported \(approved.count) reviewed transactions." } }
        .sheet(isPresented: $showingSavingsEditor) { NativeSavingsEditor() }
        .sheet(isPresented: $showingTransactionEditor) {
            NativeMoneyTransactionEditor { transaction in
                transactions.append(transaction)
                persistTransactions()
            }
        }
        .sheet(isPresented: $showingBudgetEditor) {
            NativeMoneyBudgetEditor(existing: budgets) { updated in
                budgets = updated
                persistBudgets()
            }
        }
        .accessibilityIdentifier("money.dashboard")
    }

    private func seedDefaultBillsIfNeeded() {
        let marker = "native.money.defaultBills.seeded.v1"
        guard !UserDefaults.standard.bool(forKey: marker), workspace.bills.isEmpty else { return }
        let rows: [(String, Decimal, Int?)] = [("Rent",722,25),("Car payment",670,10),("Car insurance",148,nil),("Phone",130,nil),("Wi-Fi",60,nil),("Water",70,nil),("Electric",173,nil),("Student loan",348,nil)]
        for (name, amount, day) in rows { let date = day.flatMap { Calendar.current.date(from: DateComponents(year: Calendar.current.component(.year, from: .now), month: Calendar.current.component(.month, from: .now), day: $0)) }; workspace.addBill(title: name, amount: amount, dueDate: date) }
        UserDefaults.standard.set(true, forKey: marker)
    }
    private func importStatement(_ result: Result<[URL], Error>) {
        do {
            guard let url = try result.get().first else { return }
            let accessed = url.startAccessingSecurityScopedResource()
            defer { if accessed { url.stopAccessingSecurityScopedResource() } }
            let ext = url.pathExtension.lowercased()
            let sourceText: String
            if ext == "pdf" {
                guard let document = PDFDocument(url: url) else { throw CocoaError(.fileReadCorruptFile) }
                sourceText = (0..<document.pageCount).compactMap { document.page(at: $0)?.string }.joined(separator: "\n")
                guard !sourceText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
                    importMessage = "This PDF has no selectable text. Scanned statements need OCR before they can be imported."
                    return
                }
                let parsed = parseBankStatementPDF(sourceText)
                guard !parsed.isEmpty else {
                    importMessage = "I couldn't identify transaction rows in this PDF. Supported formats are Chase and SoFi selectable-text statements. Try exporting a CSV if this PDF is scanned."
                    return
                }
                pendingImportedTransactions = removeDuplicateImportRows(parsed)
                return
            }
            sourceText = try String(contentsOf: url, encoding: .utf8)
            let csvRows = parseCSVRecords(sourceText)
            guard let headerRow = csvRows.first else {
                importMessage = "The CSV file is empty."
                return
            }
            let headers = headerRow.map { $0.replacingOccurrences(of: "\u{FEFF}", with: "").trimmingCharacters(in: .whitespacesAndNewlines).lowercased() }
            guard let di = headers.firstIndex(where: { ["date", "transaction date"].contains($0) }),
                  let ti = headers.firstIndex(where: { $0.contains("description") || $0 == "memo" }),
                  let ai = headers.firstIndex(where: { ["amount", "transaction amount"].contains($0) }) else {
                importMessage = "CSV must include Date, Description (or Memo), and Amount columns."
                return
            }
            let idIndex = headers.firstIndex(where: { $0.contains("transaction id") || $0 == "id" })
            let typeIndex = headers.firstIndex(where: { $0 == "type" || $0 == "transaction type" })
            let accountIndex = headers.firstIndex(where: { $0 == "account" || $0 == "account name" })
            var parsed: [NativeMoneyTransaction] = []
            var invalidDateCount = 0
            for fields in csvRows.dropFirst() {
                guard fields.count > max(di, ti, ai),
                      let amount = parseStatementAmount(fields[ai]), amount != 0 else { continue }
                guard let date = parseStatementDate(fields[di]) else {
                    invalidDateCount += 1
                    continue
                }
                let description = fields[ti].trimmingCharacters(in: .whitespacesAndNewlines)
                guard !description.isEmpty else { continue }
                let transactionType = typeIndex.flatMap { fields.indices.contains($0) ? fields[$0] : nil } ?? ""
                let accountName = accountIndex.flatMap { fields.indices.contains($0) ? fields[$0] : nil } ?? ""
                let category = suggestedCategory(for: description, amount: amount)
                let transactionID = idIndex.flatMap { fields.indices.contains($0) ? fields[$0] : nil }
                let sourceNote = [transactionType, accountName].filter { !$0.isEmpty }.joined(separator: " · ")
                parsed.append(NativeMoneyTransaction(date: date, title: description, category: category, amount: abs(amount), notes: sourceNote.isEmpty ? "Imported from bank statement" : "Imported from bank statement · " + sourceNote, transactionID: transactionID))
            }
            if parsed.isEmpty {
                importMessage = "No readable transactions were found. Check that the CSV contains valid dates, descriptions, and amounts."
                return
            }
            if invalidDateCount > 0 {
                importMessage = "Skipped \(invalidDateCount) row(s) with unrecognized dates. The remaining transactions are ready to review."
            }
            let unique = removeDuplicateImportRows(parsed)
            guard !unique.isEmpty else { importMessage = "No new transactions were found in that CSV. It may be empty or already imported."; return }
            pendingImportedTransactions = unique
        } catch { importMessage = "Could not read this file. Please check the format and try again." }
    }

    /// Parses RFC 4180-style CSV, preserving commas and newlines inside quoted fields.
    private func parseCSVRecords(_ text: String) -> [[String]] {
        let characters = Array(text)
        var records: [[String]] = []
        var record: [String] = []
        var field = ""
        var insideQuotes = false
        var index = 0
        while index < characters.count {
            let character = characters[index]
            if insideQuotes {
                if character == "\"" {
                    if index + 1 < characters.count && characters[index + 1] == "\"" {
                        field.append("\"")
                        index += 1
                    } else {
                        insideQuotes = false
                    }
                } else {
                    field.append(character)
                }
            } else {
                switch character {
                case "\"":
                    insideQuotes = true
                case ",":
                    record.append(field.trimmingCharacters(in: .whitespacesAndNewlines))
                    field = ""
                case "\n":
                    record.append(field.trimmingCharacters(in: .whitespacesAndNewlines))
                    field = ""
                    if !(record.count == 1 && record[0].isEmpty) { records.append(record) }
                    record = []
                case "\r":
                    break
                default:
                    field.append(character)
                }
            }
            index += 1
        }
        if !field.isEmpty || !record.isEmpty {
            record.append(field.trimmingCharacters(in: .whitespacesAndNewlines))
            records.append(record)
        }
        return records
    }

    private func parseBankStatementPDF(_ text: String) -> [NativeMoneyTransaction] {
        let lines = text.components(separatedBy: .newlines)
        let isSoFi = text.localizedCaseInsensitiveContains("SoFi Bank") ||
            (text.localizedCaseInsensitiveContains("Transaction ID:") && text.localizedCaseInsensitiveContains("Checking Account"))
        let periodPattern = #"(?i)([A-Z][a-z]+)\s+(\d{1,2}),\s+(\d{4})\s+through\s+([A-Z][a-z]+)\s+(\d{1,2}),\s+(\d{4})"#
        let periodRegex = try? NSRegularExpression(pattern: periodPattern)
        let nsText = text as NSString
        let periodMatch = periodRegex?.firstMatch(in: text, range: NSRange(location: 0, length: nsText.length))
        let periodStart = periodMatch.flatMap { statementDate(from: nsText.substring(with: $0.range(at: 1)) + " " + nsText.substring(with: $0.range(at: 2)) + " " + nsText.substring(with: $0.range(at: 3)), format: "MMMM d yyyy") }
        let periodEnd = periodMatch.flatMap { statementDate(from: nsText.substring(with: $0.range(at: 4)) + " " + nsText.substring(with: $0.range(at: 5)) + " " + nsText.substring(with: $0.range(at: 6)), format: "MMMM d yyyy") }
        let sofiPattern = #"^\s*([A-Z][a-z]{2}\s+\d{1,2},\s+\d{4})\s+(.+?)\s+(-?\$?[\d,]+\.\d{2})\s+(-?\$?[\d,]+\.\d{2})\s*$"#
        let chasePattern = #"^\s*(\d{2}/\d{2})\s+(.+?)\s+(-?\$?[\d,]+\.\d{2})\s+(-?\$?[\d,]+\.\d{2})\s*$"#
        guard let rowRegex = try? NSRegularExpression(pattern: isSoFi ? sofiPattern : chasePattern) else { return [] }
        var parsed: [NativeMoneyTransaction] = []
        var seen = Set<String>()
        for line in lines {
            if let idRange = line.range(of: #"Transaction ID:\s*([A-Za-z0-9-]+)"#, options: .regularExpression),
               let last = parsed.indices.last {
                let idText = String(line[idRange])
                let id = idText.replacingOccurrences(of: "Transaction ID:", with: "").trimmingCharacters(in: .whitespaces)
                parsed[last].transactionID = id
                continue
            }
            let nsLine = line as NSString
            guard let match = rowRegex.firstMatch(in: line, range: NSRange(location: 0, length: nsLine.length)) else { continue }
            let dateText = nsLine.substring(with: match.range(at: 1))
            let description = nsLine.substring(with: match.range(at: 2)).trimmingCharacters(in: .whitespacesAndNewlines)
            guard let amount = parseStatementAmount(nsLine.substring(with: match.range(at: 3))), amount != 0 else { continue }
            let lower = description.lowercased()
            guard !lower.contains("beginning balance"), !lower.contains("ending balance"),
                  !lower.contains("total deposits"), !lower.contains("total withdrawals") else { continue }
            let date: Date?
            if isSoFi {
                date = parseStatementDate(dateText)
            } else {
                let parts = dateText.split(separator: "/").compactMap { Int($0) }
                let years = Array(Set([periodStart, periodEnd].compactMap { $0 }.map { Calendar.current.component(.year, from: $0) } + [Calendar.current.component(.year, from: .now)]))
                date = parts.count == 2 ? years.compactMap { statementDate(from: String(format: "%02d/%02d/%04d", parts[0], parts[1], $0), format: "MM/dd/yyyy") }.first(where: { value in
                    (periodStart == nil || value >= periodStart!) && (periodEnd == nil || value <= periodEnd!)
                }) : nil
            }
            guard let transactionDate = date else { continue }
            let key = "\(Calendar.current.startOfDay(for: transactionDate).timeIntervalSince1970)|\(lower)|\(amount)"
            guard seen.insert(key).inserted else { continue }
            let category = suggestedCategory(for: description, amount: amount)
            parsed.append(NativeMoneyTransaction(date: transactionDate, title: description, category: category, amount: abs(amount), notes: isSoFi ? "Imported from SoFi statement" : "Imported from Chase statement"))
        }
        return parsed
    }

    private func statementDate(from value: String, format: String) -> Date? {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.timeZone = TimeZone.current
        formatter.dateFormat = format
        return formatter.date(from: value)
    }

    private func parseStatementDate(_ value: String) -> Date? {
        for format in ["MMM d, yyyy", "MMMM d, yyyy", "yyyy-MM-dd", "M/d/yyyy", "MM/dd/yyyy"] {
            if let date = statementDate(from: value.trimmingCharacters(in: .whitespacesAndNewlines), format: format) { return date }
        }
        return nil
    }

    private func parseStatementAmount(_ value: String) -> Decimal? {
        let cleaned = value.replacingOccurrences(of: "$", with: "")
            .replacingOccurrences(of: ",", with: "")
            .replacingOccurrences(of: "−", with: "-")
            .trimmingCharacters(in: .whitespacesAndNewlines)
        return Decimal(string: cleaned)
    }

    private func suggestedCategory(for description: String, amount: Decimal) -> String {
        let lower = description.lowercased()
        if ["from savings", "to savings", "to checking", "from checking", "transfer"].contains(where: lower.contains) { return "Transfers" }
        if amount > 0 { return "Income" }
        if ["kroger", "grocery", "publix", "food lion", "walmart grocery"].contains(where: lower.contains) { return "Groceries" }
        if ["gas", "fuel", "shell", "exxon", "amoco", "qt ", "quicktrip"].contains(where: lower.contains) { return "Transportation" }
        if ["rent", "mortgage", "zelle payment to"].contains(where: lower.contains) { return "Housing" }
        if ["electric", "water", "utility", "phone", "internet", "domenergysc", "spectrum"].contains(where: lower.contains) { return "Utilities" }
        if ["restaurant", "cafe", "coffee", "starbucks", "mcdonald", "sonic", "raising cane", "food spot", "taco bell", "olive garden", "wingstop", "zaxby"].contains(where: lower.contains) { return "Dining" }
        if ["cvs", "walgreens", "academy", "j crew", "uniqlo", "target", "sephora", "petsmart"].contains(where: lower.contains) { return "Shopping" }
        if ["interest earned"].contains(where: lower.contains) { return "Income" }
        return "Other"
    }

    private func removeDuplicateImportRows(_ rows: [NativeMoneyTransaction]) -> [NativeMoneyTransaction] {
        var seen = Set<String>()
        return rows.filter { transaction in
            let key = transaction.transactionID.map { "id:\($0)" } ??
                "row:\(Calendar.current.startOfDay(for: transaction.date).timeIntervalSince1970)|\(transaction.title.lowercased())|\(transaction.amount)"
            let isNewInImport = seen.insert(key).inserted
            guard isNewInImport else { return false }
            let alreadySaved = transactions.contains { existing in
                if let id = transaction.transactionID, let existingID = existing.transactionID {
                    return id == existingID
                }
                return Calendar.current.isDate(existing.date, inSameDayAs: transaction.date) &&
                    existing.title.caseInsensitiveCompare(transaction.title) == .orderedSame &&
                    existing.amount == transaction.amount
            }
            return !alreadySaved
        }
    }

    private var spendingSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Label("SPENDING ANALYTICS", systemImage: "chart.pie").font(.caption.weight(.semibold)).tracking(1.4).foregroundStyle(LifePalette.bronze)
                Spacer()
                monthNavigation
            }
            Text(selectedMonth.formatted(.dateTime.month(.wide).year())).font(.system(.title2, design: .serif)).foregroundStyle(LifePalette.cream)
            HStack(spacing: 12) {
                moneyMetric("SPENDING", value: currentSpend, symbol: "arrow.down.right")
                moneyMetric("PREVIOUS MONTH", value: previousSpend, symbol: "calendar")
            }
            if previousSpend > 0 {
                let change = NSDecimalNumber(decimal: (currentSpend - previousSpend) / previousSpend * 100).doubleValue
                Text("\(abs(Int(change.rounded())))% \(change > 0 ? "more" : "less") than the previous month")
                    .font(.caption.weight(.medium)).foregroundStyle(change > 0 ? LifePalette.rose : LifePalette.lime)
            } else {
                Text("Add transactions to compare spending month over month.")
                    .font(.caption).foregroundStyle(LifePalette.muted)
            }
            if categoryTotals.isEmpty {
                emptyMoneyCard("Your spending picture starts here.", detail: "Add transactions to see category totals and monthly comparisons.")
            } else {
                Chart(categoryTotals, id: \.category) { item in
                    BarMark(x: .value("Amount", NSDecimalNumber(decimal: item.amount).doubleValue), y: .value("Category", item.category))
                        .foregroundStyle(LifePalette.rose.gradient)
                        .cornerRadius(5)
                }
                .frame(height: CGFloat(max(130, categoryTotals.count * 38)))
                .chartXAxis { AxisMarks(position: .bottom) { _ in AxisGridLine().foregroundStyle(LifePalette.muted.opacity(0.15)); AxisValueLabel().foregroundStyle(LifePalette.muted) } }
                .chartYAxis { AxisMarks { _ in AxisValueLabel().foregroundStyle(LifePalette.cream) } }
                ForEach(categoryTotals, id: \.category) { item in
                    HStack {
                        Text(item.category).font(.subheadline).foregroundStyle(LifePalette.cream)
                        Spacer()
                        Text(item.amount, format: .currency(code: Locale.current.currency?.identifier ?? "USD")).font(.subheadline.monospacedDigit()).foregroundStyle(LifePalette.muted)
                    }
                }
            }
        }.padding(18).background(LifePalette.panel, in: RoundedRectangle(cornerRadius: 18))
    }

    private var monthNavigation: some View {
        HStack(spacing: 8) {
            Button { selectedMonth = Calendar.current.date(byAdding: .month, value: -1, to: selectedMonth) ?? selectedMonth } label: { Image(systemName: "chevron.left") }
            Button("Today") { selectedMonth = Calendar.current.dateInterval(of: .month, for: .now)?.start ?? .now }
                .font(.caption.weight(.semibold))
            Button { selectedMonth = Calendar.current.date(byAdding: .month, value: 1, to: selectedMonth) ?? selectedMonth } label: { Image(systemName: "chevron.right") }
        }.buttonStyle(.plain).foregroundStyle(LifePalette.lavender)
    }

    private var budgetSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Label("BUDGET PLANNER", systemImage: "chart.bar").font(.caption.weight(.semibold)).tracking(1.4).foregroundStyle(LifePalette.bronze)
                Spacer()
                Button { showingBudgetEditor = true } label: { Label("Edit budgets", systemImage: "slider.horizontal.3") }.font(.caption.weight(.semibold)).tint(LifePalette.bronze)
            }
            if budgets.isEmpty {
                emptyMoneyCard("Set your monthly spending limits.", detail: "Create category budgets to compare planned amounts with your actual transactions.")
            } else {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("ACTUAL SPENDING").font(.caption2.weight(.semibold)).foregroundStyle(LifePalette.muted)
                        Text(currentSpend, format: .currency(code: Locale.current.currency?.identifier ?? "USD")).font(.title2.monospacedDigit()).foregroundStyle(LifePalette.cream)
                    }
                    Spacer()
                    VStack(alignment: .trailing, spacing: 4) {
                        Text("PLANNED").font(.caption2.weight(.semibold)).foregroundStyle(LifePalette.muted)
                        Text(totalBudget, format: .currency(code: Locale.current.currency?.identifier ?? "USD")).font(.title2.monospacedDigit()).foregroundStyle(LifePalette.cream)
                    }
                }
                ProgressView(value: budgetProgress).tint(budgetProgress > 1 ? LifePalette.rose : LifePalette.bronze)
                ForEach(budgets) { budget in
                    let actual = monthTransactions.filter { $0.category == budget.category }.reduce(0) { $0 + $1.amount }
                    let ratio = budget.monthlyLimit > 0 ? NSDecimalNumber(decimal: actual / budget.monthlyLimit).doubleValue : 0
                    VStack(alignment: .leading, spacing: 5) {
                        HStack {
                            Text(budget.category).font(.subheadline.weight(.medium)).foregroundStyle(LifePalette.cream)
                            Spacer()
                            Text("\(actual.formatted(.currency(code: Locale.current.currency?.identifier ?? "USD"))) / \(budget.monthlyLimit.formatted(.currency(code: Locale.current.currency?.identifier ?? "USD")))")
                                .font(.caption.monospacedDigit()).foregroundStyle(ratio > 1 ? LifePalette.rose : LifePalette.muted)
                        }
                        ProgressView(value: min(1, ratio)).tint(ratio > 1 ? LifePalette.rose : LifePalette.lavender)
                    }
                }
            }
        }.padding(18).background(LifePalette.panel, in: RoundedRectangle(cornerRadius: 18))
    }

    private var transactionSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Label("TRANSACTIONS", systemImage: "list.bullet.rectangle").font(.caption.weight(.semibold)).tracking(1.4).foregroundStyle(LifePalette.bronze)
                Spacer()
                Button { showingStatementImporter = true } label: { Label("Import CSV or PDF", systemImage: "square.and.arrow.down") }.font(.caption.weight(.semibold)).tint(LifePalette.lavender)
                Button { showingTransactionEditor = true } label: { Label("Add transaction", systemImage: "plus") }.font(.subheadline.weight(.semibold)).tint(LifePalette.bronze)
            }
            TextField("Search transactions", text: $searchText)
                .textFieldStyle(.roundedBorder)
                .accessibilityIdentifier("money.transaction.search")
            Picker("Category filter", selection: $selectedCategory) {
                ForEach(categories, id: \.self) { Text($0).tag($0) }
            }.pickerStyle(.menu).tint(LifePalette.lavender)
            if filteredTransactions.isEmpty {
                emptyMoneyCard("No matching transactions.", detail: "Try another search or category, or add a transaction.")
            } else {
                ScrollView(.vertical) {
                    LazyVStack(spacing: 8) {
                        ForEach(filteredTransactions) { transaction in
                            HStack(spacing: 12) {
                                Image(systemName: "creditcard").foregroundStyle(LifePalette.rose).frame(width: 28)
                                VStack(alignment: .leading, spacing: 3) {
                                    Text(transaction.title).font(.subheadline.weight(.semibold)).foregroundStyle(LifePalette.cream)
                                    Text("\(transaction.category) · \(transaction.date.formatted(date: .abbreviated, time: .omitted))")
                                        .font(.caption).foregroundStyle(LifePalette.muted)
                                }
                                Spacer()
                                Text(transaction.amount, format: .currency(code: Locale.current.currency?.identifier ?? "USD"))
                                    .font(.subheadline.monospacedDigit()).foregroundStyle(LifePalette.cream)
                                Menu {
                                    Menu("Change category") {
                                        ForEach(transactionCategoryOptions, id: \.self) { category in
                                            Button {
                                                updateTransactionCategory(transaction, to: category)
                                            } label: {
                                                if transaction.category == category {
                                                    Label(category, systemImage: "checkmark")
                                                } else {
                                                    Text(category)
                                                }
                                            }
                                        }
                                    }
                                    Button("Delete transaction", role: .destructive) {
                                        transactions.removeAll { $0.id == transaction.id }
                                        persistTransactions()
                                    }
                                } label: { Image(systemName: "ellipsis").foregroundStyle(LifePalette.muted) }
                            }
                            .padding(12)
                            .background(LifePalette.panelRaised, in: RoundedRectangle(cornerRadius: 12))
                        }
                    }
                    .padding(.vertical, 2)
                }
                .frame(height: min(440, max(180, CGFloat(filteredTransactions.count) * 76)))
                .scrollIndicators(.visible)
                .accessibilityIdentifier("money.transaction.scroll")
            }
        }.padding(18).background(LifePalette.panel, in: RoundedRectangle(cornerRadius: 18))
    }

    private var savingsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Label("SAVINGS GOAL", systemImage: "target").font(.caption.weight(.semibold)).tracking(1.4).foregroundStyle(LifePalette.bronze)
                Spacer()
                Button("Edit") { showingSavingsEditor = true }.font(.subheadline.weight(.semibold)).tint(LifePalette.bronze)
            }
            Text(workspace.savings.goalName).font(.system(size: 24, design: .serif)).foregroundStyle(LifePalette.cream)
            HStack(alignment: .firstTextBaseline) {
                Text(workspace.savings.savedAmount, format: .currency(code: Locale.current.currency?.identifier ?? "USD")).font(.system(size: 27, weight: .medium, design: .serif)).foregroundStyle(LifePalette.cream)
                Spacer()
                Text("of " + workspace.savings.targetAmount.formatted(.currency(code: Locale.current.currency?.identifier ?? "USD"))).font(.subheadline).foregroundStyle(LifePalette.muted)
            }
            GeometryReader { proxy in
                ZStack(alignment: .leading) {
                    Capsule().fill(LifePalette.panelRaised)
                    Capsule().fill(LifePalette.bronze).frame(width: proxy.size.width * progress)
                }
            }.frame(height: 9)
            HStack {
                Text("\(Int(progress * 100))% complete").font(.caption).foregroundStyle(LifePalette.muted)
                Spacer()
                Text("Weekly: " + workspace.savings.weeklyContribution.formatted(.currency(code: Locale.current.currency?.identifier ?? "USD"))).font(.caption).foregroundStyle(LifePalette.muted)
            }
        }.padding(18).background(LifePalette.panel, in: RoundedRectangle(cornerRadius: 18))
    }

    private var billsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("BILLS & DUE DATES").font(.caption.weight(.semibold)).tracking(1.5).foregroundStyle(LifePalette.bronze)
                Spacer()
                Button { showingBillEditor = true } label: { Label("Add bill", systemImage: "plus") }.font(.subheadline.weight(.semibold)).tint(LifePalette.bronze)
            }
            if !recoverableDeviceBills.isEmpty {
                VStack(alignment: .leading, spacing: 8) {
                    Label("Saved bills found on this iPad", systemImage: "arrow.uturn.backward.circle")
                        .font(.subheadline.weight(.semibold)).foregroundStyle(LifePalette.cream)
                    Text("\(recoverableDeviceBills.count) bill(s) are available in your previous device-local workspace. They can be copied here without deleting or replacing existing bills.")
                        .font(.caption).foregroundStyle(LifePalette.muted)
                    Button("Restore saved bills") { showingSavedBillsRestoreConfirmation = true }
                        .font(.subheadline.weight(.semibold))
                        .tint(LifePalette.lavender)
                }
                .padding(14)
                .background(LifePalette.panelRaised, in: RoundedRectangle(cornerRadius: 12))
            }
            if workspace.bills.isEmpty {
                emptyMoneyCard("Your bill list starts here.", detail: "Add a bill to track its amount, due date and payment status.")
            } else {
                ForEach(workspace.bills.sorted { lhs, rhs in if let a = lhs.dueDate, let b = rhs.dueDate { return a < b }; if lhs.dueDate != nil { return true }; if rhs.dueDate != nil { return false }; return lhs.title < rhs.title }) { bill in
                    HStack(spacing: 12) {
                        Button { workspace.toggleBillPaid(bill) } label: {
                            Image(systemName: bill.isPaid ? "checkmark.circle.fill" : "circle").font(.title2).foregroundStyle(bill.isPaid ? LifePalette.bronze : LifePalette.muted)
                        }.buttonStyle(.plain).accessibilityLabel(bill.isPaid ? "Mark \(bill.title) unpaid" : "Mark \(bill.title) paid")
                        VStack(alignment: .leading, spacing: 4) {
                            Text(bill.title).font(.headline).foregroundStyle(LifePalette.cream)
                            Text(bill.dueDate.map { "Due " + $0.formatted(date: .abbreviated, time: .omitted) } ?? "Due date not set").font(.caption).foregroundStyle(LifePalette.muted)
                        }
                        Spacer()
                        VStack(alignment: .trailing, spacing: 4) {
                            Text(bill.amount, format: .currency(code: Locale.current.currency?.identifier ?? "USD")).font(.headline.monospacedDigit()).foregroundStyle(LifePalette.cream)
                            Text(bill.isPaid ? "PAID" : "UNPAID").font(.caption2.weight(.semibold)).foregroundStyle(bill.isPaid ? LifePalette.bronze : LifePalette.muted)
                        }
                    }.padding(14).background(LifePalette.panel, in: RoundedRectangle(cornerRadius: 13))
                    .contextMenu { Button("Edit bill") { editingBill = bill }; Button("Delete bill", role: .destructive) { if let index = workspace.bills.firstIndex(where: { $0.id == bill.id }) { workspace.deleteBills(at: IndexSet(integer: index)) } } }
                }
            }
        }.padding(18).background(LifePalette.panel, in: RoundedRectangle(cornerRadius: 18))
    }

    private func emptyMoneyCard(_ title: String, detail: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title).font(.system(size: 20, design: .serif)).foregroundStyle(LifePalette.cream)
            Text(detail).font(.subheadline).foregroundStyle(LifePalette.muted)
        }.frame(maxWidth: .infinity, alignment: .leading).padding(16)
            .background(LifePalette.panelRaised, in: RoundedRectangle(cornerRadius: 14))
    }
    private func moneyMetric(_ title: String, value: Decimal, symbol: String) -> some View {
        VStack(alignment: .leading, spacing: 9) {
            Label(title, systemImage: symbol).font(.caption2.weight(.semibold)).tracking(0.7).foregroundStyle(LifePalette.muted)
            Text(value, format: .currency(code: Locale.current.currency?.identifier ?? "USD")).font(.system(size: 20, weight: .medium, design: .serif)).monospacedDigit().foregroundStyle(LifePalette.cream)
        }.frame(maxWidth: .infinity, alignment: .leading).padding(14).background(LifePalette.panelRaised, in: RoundedRectangle(cornerRadius: 14))
    }
}

private struct NativeStatementImportReview: View {
    @Environment(\.dismiss) private var dismiss
    @State var transactions: [NativeMoneyTransaction]
    let onImport: ([NativeMoneyTransaction]) -> Void
    var body: some View {
        NavigationStack {
            List {
                Section("Review before importing") {
                    Text("Review the detected bank, transaction dates, descriptions, amounts, and suggested categories. You can edit any category before importing.")
                        .font(.footnote).foregroundStyle(.secondary)
                }
                ForEach($transactions) { $transaction in
                    VStack(alignment: .leading, spacing: 8) {
                        TextField("Description", text: $transaction.title)
                        HStack {
                            TextField("Amount", value: $transaction.amount, format: .number).keyboardType(.decimalPad)
                            Picker("Category", selection: $transaction.category) { ForEach(["Income","Transfers","Housing","Transportation","Groceries","Dining","Shopping","Utilities","Health","Entertainment","Travel","Other"], id: \.self) { Text($0).tag($0) } }.labelsHidden()
                        }
                        DatePicker("Date", selection: $transaction.date, displayedComponents: .date)
                    }.padding(.vertical, 4)
                }.onDelete { transactions.remove(atOffsets: $0) }
            }
            .navigationTitle("Review import")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) { Button("Import \(transactions.count)") { onImport(transactions); dismiss() }.disabled(transactions.isEmpty) }
            }
        }.preferredColorScheme(.dark)
    }
}

private struct NativeMoneyTransactionEditor: View {
    @Environment(\.dismiss) private var dismiss
    @State private var title = ""
    @State private var amount = ""
    @State private var category = "Groceries"
    @State private var date = Date.now
    @State private var notes = ""
    let onSave: (NativeMoneyTransaction) -> Void
    private let categoryOptions = ["Housing", "Transportation", "Groceries", "Dining", "Shopping", "Utilities", "Health", "Entertainment", "Travel", "Other"]
    var body: some View {
        NavigationStack {
            Form {
                Section("Transaction details") {
                    TextField("Description", text: $title)
                    TextField("Amount", text: $amount).keyboardType(.decimalPad)
                    Picker("Category", selection: $category) { ForEach(categoryOptions, id: \.self) { Text($0).tag($0) } }
                    DatePicker("Date", selection: $date, displayedComponents: .date)
                    TextField("Notes (optional)", text: $notes, axis: .vertical)
                }
            }.navigationTitle("Add transaction").toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        guard let value = Decimal(string: amount.replacingOccurrences(of: ",", with: ""), locale: Locale.current), value > 0 else { return }
                        onSave(NativeMoneyTransaction(date: date, title: title.trimmingCharacters(in: .whitespacesAndNewlines), category: category, amount: value, notes: notes))
                        dismiss()
                    }.disabled(title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || (Decimal(string: amount) ?? 0) <= 0)
                }
            }
        }.preferredColorScheme(.dark)
    }
}

private struct NativeMoneyBudgetEditor: View {
    @Environment(\.dismiss) private var dismiss
    @State private var rows: [NativeMoneyBudget]
    @State private var category = "Housing"
    @State private var amount = ""
    let onSave: ([NativeMoneyBudget]) -> Void
    private let options = ["Housing", "Transportation", "Groceries", "Dining", "Shopping", "Utilities", "Health", "Entertainment", "Travel", "Other"]
    init(existing: [NativeMoneyBudget], onSave: @escaping ([NativeMoneyBudget]) -> Void) {
        _rows = State(initialValue: existing)
        self.onSave = onSave
    }
    var body: some View {
        NavigationStack {
            Form {
                Section("Monthly category budget") {
                    Picker("Category", selection: $category) { ForEach(options, id: \.self) { Text($0).tag($0) } }
                    TextField("Monthly limit", text: $amount).keyboardType(.decimalPad)
                    Button("Add or update category") {
                        guard let value = Decimal(string: amount.replacingOccurrences(of: ",", with: ""), locale: Locale.current), value >= 0 else { return }
                        if let index = rows.firstIndex(where: { $0.category == category }) { rows[index].monthlyLimit = value }
                        else { rows.append(NativeMoneyBudget(category: category, monthlyLimit: value)) }
                        amount = ""
                    }.disabled((Decimal(string: amount) ?? -1) < 0)
                }
                Section("Your budgets") {
                    if rows.isEmpty { Text("No category budgets yet.") }
                    ForEach(rows) { row in
                        HStack {
                            Text(row.category)
                            Spacer()
                            Text(row.monthlyLimit, format: .currency(code: Locale.current.currency?.identifier ?? "USD"))
                            Button(role: .destructive) { rows.removeAll { $0.id == row.id } } label: { Image(systemName: "trash") }
                        }
                    }
                }
            }.navigationTitle("Edit budgets").toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) { Button("Save") { onSave(rows); dismiss() } }
            }
        }.preferredColorScheme(.dark)
    }
}

private struct NativeBillEditor: View {
    @EnvironmentObject private var workspace: NativeWorkspaceStore
    @Environment(\.dismiss) private var dismiss
    @State private var title = ""
    @State private var amount = ""
    @State private var dueDate: Date? = nil
    @State private var hasDueDate = false
    var existing: NativeBill? = nil
    init(existing: NativeBill? = nil) { self.existing = existing; _title = State(initialValue: existing?.title ?? ""); _amount = State(initialValue: existing.map { NSDecimalNumber(decimal: $0.amount).stringValue } ?? ""); _dueDate = State(initialValue: existing?.dueDate); _hasDueDate = State(initialValue: existing?.dueDate != nil) }
    private var parsedAmount: Decimal? { Decimal(string: amount.replacingOccurrences(of: ",", with: ""), locale: Locale.current) }
    var body: some View {
        NavigationStack {
            Form {
                Section("Bill details") {
                    TextField("Bill name", text: $title)
                    TextField("Amount", text: $amount).keyboardType(.decimalPad)
                    Toggle("Set a due date", isOn: $hasDueDate)
                    if hasDueDate { DatePicker("Due date", selection: Binding(get: { dueDate ?? .now }, set: { dueDate = $0 }), displayedComponents: .date) }
                }
            }.navigationTitle(existing == nil ? "Add bill" : "Edit bill").toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        if let parsedAmount { if let existing { workspace.updateBill(existing, title: title, amount: parsedAmount, dueDate: hasDueDate ? dueDate : nil) } else { workspace.addBill(title: title, amount: parsedAmount, dueDate: hasDueDate ? dueDate : nil) }; dismiss() }
                    }.disabled(title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || parsedAmount == nil || (parsedAmount ?? -1) < 0)
                }
            }
        }.preferredColorScheme(.dark)
    }
}

private struct NativeSavingsEditor: View {
    @EnvironmentObject private var workspace: NativeWorkspaceStore
    @Environment(\.dismiss) private var dismiss
    @State private var name = ""
    @State private var target = ""
    @State private var saved = ""
    @State private var weekly = ""
    var body: some View {
        NavigationStack {
            Form {
                Section("Savings goal") {
                    TextField("Goal name", text: $name)
                    TextField("Target amount", text: $target).keyboardType(.decimalPad)
                    TextField("Already saved", text: $saved).keyboardType(.decimalPad)
                    TextField("Weekly contribution", text: $weekly).keyboardType(.decimalPad)
                }
            }.navigationTitle("Savings goal").onAppear {
                name = workspace.savings.goalName
                target = NSDecimalNumber(decimal: workspace.savings.targetAmount).stringValue
                saved = NSDecimalNumber(decimal: workspace.savings.savedAmount).stringValue
                weekly = NSDecimalNumber(decimal: workspace.savings.weeklyContribution).stringValue
            }.toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        let record = NativeSavingsRecord(goalName: name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? "Savings goal" : name, targetAmount: Decimal(string: target) ?? 0, savedAmount: Decimal(string: saved) ?? 0, weeklyContribution: Decimal(string: weekly) ?? 0)
                        workspace.updateSavings(record); dismiss()
                    }.disabled([target, saved, weekly].contains { Decimal(string: $0) == nil || (Decimal(string: $0) ?? -1) < 0 })
                }
            }
        }.preferredColorScheme(.dark)
    }
}


private struct NativeFeaturePlaceholderView: View {
    let section: NativeWorkspaceSection
    var body: some View {
        Group {
            switch section {
            case .trading: NativeTradingJournalView()
            case .personal: NativePersonalView()
            case .travel: NativeTravelView()
            case .mystical: NativeMysticalView()
            default: EmptyStateView(title: section.title, symbol: section.symbol, message: "This area is not available yet.")
            }
        }
    }
}

private struct NativeTradingRecord: Identifiable, Codable {
    var id = UUID()
    var date: Date
    var instrument: String
    var setup: String
    var result: String
    var notes: String
    var pnl: Double? = nil
    var fees: Double? = nil
    var quantity: Int? = nil
    var followedPlan: Bool? = nil
    var screenshotData: [String]? = nil
    var reviewNotes: String? = nil
    var mistake: String? = nil
    var checklistCompleted: [String]? = nil

    var netPnL: Double? { pnl.map { $0 - (fees ?? 0) } }
}

private struct NativeTradingEducationItem: Identifiable, Codable {
    var id = UUID()
    var title: String
    var url: String
    var topic: String
    var notes: String
    var creator: String? = nil
    var dateAdded: Date = .now
}

private struct NativeEconomicEvent: Codable, Identifiable {
 let date: String
 let country: String?
 let title: String?
 let name: String?
 let impact: String?
 var id: String { date + (title ?? name ?? "") }
 var label: String { title ?? name ?? "Economic event" }
 var level: String { (impact ?? "Low").uppercased() }
 var time: Date? {
  let f = ISO8601DateFormatter()
  f.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
  if let d = f.date(from: date) { return d }
  f.formatOptions = [.withInternetDateTime]
  return f.date(from: date)
 }
}
private struct NativeEconomicCalendarCache: Codable {
 let events: [NativeEconomicEvent]
 let updatedAt: Date
 private static let storageKey = "native.trading.economicCalendar.cache.v1"

 static func load() -> NativeEconomicCalendarCache? {
  guard let data = UserDefaults.standard.data(forKey: storageKey),
        let cache = try? JSONDecoder().decode(Self.self, from: data),
        Date.now.timeIntervalSince(cache.updatedAt) <= 7 * 24 * 60 * 60 else { return nil }
  return cache
 }

 func save() {
  guard let data = try? JSONEncoder().encode(self) else { return }
  UserDefaults.standard.set(data, forKey: Self.storageKey)
 }
}

private struct NativeEconomicCalendarView: View {
 @State private var events: [NativeEconomicEvent] = NativeEconomicCalendarCache.load()?.events ?? []
 @State private var loading = false
 @State private var failed = false
 @State private var failureMessage: String?
 @State private var updated: Date? = NativeEconomicCalendarCache.load()?.updatedAt
 @State private var allCurrencies = false
 private let url = URL(string: "https://nfs.faireconomy.media/ff_calendar_thisweek.json")!
 private var today: [NativeEconomicEvent] {
  events.filter { item in
   guard let date = item.time else { return false }
   var cal = Calendar(identifier: .gregorian)
   cal.timeZone = TimeZone(identifier: "America/New_York") ?? .current
   return cal.isDateInToday(date) && (allCurrencies || item.country == "USD" || item.country == nil)
  }.sorted { ($0.time ?? .distantFuture) < ($1.time ?? .distantFuture) }
 }
 private var nextHigh: NativeEconomicEvent? {
  today.first { $0.level == "HIGH" && ($0.time ?? .distantPast) >= Date() }
 }
 var body: some View {
  VStack(alignment: .leading, spacing: 14) {
   HStack {
    VStack(alignment: .leading, spacing: 4) {
     Text("LUXE ECONOMIC CALENDAR").font(.caption.weight(.semibold)).tracking(1.5).foregroundStyle(LifePalette.bronze)
     Text(Date.now.formatted(.dateTime.weekday(.wide).month(.abbreviated).day())).font(.system(size: 25, design: .serif)).foregroundStyle(LifePalette.cream)
    }
    Spacer()
    Button { Task { await refresh() } } label: {
     if loading { ProgressView().tint(LifePalette.bronze) }
     else { Label("Refresh", systemImage: "arrow.clockwise").font(.caption.weight(.semibold)) }
    }.tint(LifePalette.bronze).disabled(loading)
   }
   Toggle("Show all currencies", isOn: $allCurrencies).font(.subheadline).tint(LifePalette.bronze)
   if let item = nextHigh, let date = item.time, date.timeIntervalSinceNow <= 1800 {
    Label("HIGH-IMPACT NEWS SOON · " + item.label, systemImage: "exclamationmark.triangle.fill")
     .font(.subheadline.weight(.semibold)).foregroundStyle(LifePalette.rose)
     .padding(12).frame(maxWidth: .infinity, alignment: .leading)
     .background(LifePalette.panelRaised, in: RoundedRectangle(cornerRadius: 10))
   }
   HStack(spacing: 12) { key("HIGH", LifePalette.rose); key("MEDIUM", LifePalette.bronze); key("LOW", LifePalette.muted) }
   if loading && events.isEmpty {
    ProgressView("Loading economic events…").tint(LifePalette.bronze).padding()
   } else if failed && events.isEmpty {
    VStack(alignment: .leading, spacing: 8) {
     Label("Calendar unavailable", systemImage: "wifi.slash").foregroundStyle(LifePalette.cream)
     Text(failureMessage ?? "The live economic calendar could not be refreshed.").font(.caption).foregroundStyle(LifePalette.muted)
     Button("Try again") { Task { await refresh() } }.tint(LifePalette.bronze)
    }.padding(14).background(LifePalette.panelRaised, in: RoundedRectangle(cornerRadius: 10))
   } else if today.isEmpty {
    Text("No medium or high-impact USD events scheduled for today.").font(.subheadline).foregroundStyle(LifePalette.muted)
   } else {
    ForEach(today) { item in row(item) }
   }
   if failed && !events.isEmpty {
    Label("Showing saved calendar data", systemImage: "clock.arrow.circlepath")
     .font(.caption.weight(.semibold)).foregroundStyle(LifePalette.bronze)
    Text(failureMessage ?? "Live refresh failed. Previously downloaded events are shown.")
     .font(.caption2).foregroundStyle(LifePalette.muted)
   }
   Text(updated.map { "Updated " + $0.formatted(date: .omitted, time: .shortened) + " · Eastern Time" } ?? "Event times shown in Eastern Time.")
    .font(.caption2).foregroundStyle(LifePalette.muted)
  }
  .padding(18).background(LifePalette.panel, in: RoundedRectangle(cornerRadius: 16))
  .task { await refresh() }
 }
 private func key(_ name: String, _ color: Color) -> some View {
  HStack(spacing: 5) { Circle().fill(color).frame(width: 7,height: 7); Text(name).font(.system(size: 9,weight: .bold)).foregroundStyle(color) }
 }
 private func row(_ item: NativeEconomicEvent) -> some View {
  let color: Color = item.level == "HIGH" ? LifePalette.rose : item.level == "MEDIUM" ? LifePalette.bronze : LifePalette.muted
  let past = (item.time ?? .distantFuture) < Date()
  return HStack {
   Circle().fill(past ? LifePalette.muted : color).frame(width: 8,height: 8)
   VStack(alignment: .leading, spacing: 3) {
    Text(item.label).font(.subheadline.weight(.semibold)).foregroundStyle(past ? LifePalette.muted : LifePalette.cream)
    Text((item.country ?? "USD") + " · " + item.level + " IMPACT").font(.caption2.weight(.semibold)).foregroundStyle(color)
   }
   Spacer()
   VStack(alignment: .trailing, spacing: 2) {
    Text(item.time?.formatted(date: .omitted, time: .shortened) ?? "All day").font(.caption.weight(.bold).monospacedDigit()).foregroundStyle(color)
    if past { Text("PASSED").font(.system(size: 8,weight: .bold)).foregroundStyle(LifePalette.muted) }
    else if item.id == nextHigh?.id { Text("NEXT").font(.system(size: 8,weight: .bold)).foregroundStyle(color) }
   }
  }.padding(10).background(LifePalette.panelRaised, in: RoundedRectangle(cornerRadius: 9))
 }
 @MainActor private func refresh() async {
  loading = true
  failed = false
  failureMessage = nil
  defer { loading = false }
  do {
   var request = URLRequest(url: url)
   request.timeoutInterval = 25
   request.cachePolicy = .reloadIgnoringLocalCacheData
   request.setValue("application/json", forHTTPHeaderField: "Accept")
   let (data,response) = try await URLSession.shared.data(for: request)
   guard let http = response as? HTTPURLResponse else { throw URLError(.badServerResponse) }
   guard (200...299).contains(http.statusCode) else {
    throw NSError(domain: "NativeEconomicCalendar", code: http.statusCode, userInfo: [NSLocalizedDescriptionKey: "Calendar server returned HTTP \\(http.statusCode)."])
   }
   let refreshedEvents = try JSONDecoder().decode([NativeEconomicEvent].self, from: data)
   let refreshedAt = Date()
   events = refreshedEvents
   updated = refreshedAt
   NativeEconomicCalendarCache(events: refreshedEvents, updatedAt: refreshedAt).save()
  } catch {
   failed = true
   failureMessage = error.localizedDescription
  }
 }
}

private struct NativeTradingJournalView: View {
    @State private var records: [NativeTradingRecord] = Self.load(NativeTradingRecord.self, key: "native.trading.journal.v1")
    @State private var education: [NativeTradingEducationItem] = Self.load(NativeTradingEducationItem.self, key: "native.trading.education.v1")
    @State private var showingEditor = false
    @State private var showingVideoEditor = false
    @State private var activeSection = "Education"
    @State private var searchText = ""
    @State private var selectedInstrument = "All"

    private static func load<T: Decodable>(_ type: T.Type, key: String) -> [T] {
        guard let data = UserDefaults.standard.data(forKey: key),
              let value = try? JSONDecoder().decode([T].self, from: data) else { return [] }
        return value
    }
    private func saveJournal() {
        if let data = try? JSONEncoder().encode(records) { UserDefaults.standard.set(data, forKey: "native.trading.journal.v1") }
    }
    private func saveEducation() {
        if let data = try? JSONEncoder().encode(education) { UserDefaults.standard.set(data, forKey: "native.trading.education.v1") }
    }

    private var measuredTrades: [NativeTradingRecord] { records.filter { $0.netPnL != nil } }
    private var netTotal: Double { measuredTrades.compactMap(\.netPnL).reduce(0, +) }
    private var winningTrades: [NativeTradingRecord] { measuredTrades.filter { ($0.netPnL ?? 0) > 0 } }
    private var losingTrades: [NativeTradingRecord] { measuredTrades.filter { ($0.netPnL ?? 0) < 0 } }
    private var grossWins: Double { winningTrades.compactMap(\.netPnL).reduce(0, +) }
    private var grossLosses: Double { abs(losingTrades.compactMap(\.netPnL).reduce(0, +)) }
    private var profitFactor: String {
        guard grossLosses > 0 else { return grossWins > 0 ? "∞" : "—" }
        return String(format: "%.2f", grossWins / grossLosses)
    }
    private var measuredWinRate: String {
        guard !measuredTrades.isEmpty else { return "—" }
        return "\(Int(Double(winningTrades.count) / Double(measuredTrades.count) * 100))%"
    }

    private var journalWinRateLabel: String {
        guard !records.isEmpty else { return "—" }
        let wins = records.reduce(into: 0) { count, record in
            if record.result == "Win" { count += 1 }
        }
        let percentage = Int((Double(wins) / Double(records.count) * 100).rounded())
        return "\(percentage)%"
    }
    private var filteredRecords: [NativeTradingRecord] {
        records.filter { record in
            let matchesInstrument = selectedInstrument == "All" || record.instrument == selectedInstrument
            let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
            let matchesSearch = query.isEmpty || [record.instrument, record.setup, record.result, record.notes].contains { $0.localizedCaseInsensitiveContains(query) }
            return matchesInstrument && matchesSearch
        }.sorted { $0.date > $1.date }
    }
    private var setupSummaries: [(name: String, count: Int, net: Double)] {
        let names = Array(Set(measuredTrades.map(\.setup))).sorted()
        return names.map { name in
            let trades = measuredTrades.filter { $0.setup == name }
            return (name, trades.count, trades.compactMap(\.netPnL).reduce(0, +))
        }.sorted { $0.net > $1.net }
    }
    private func money(_ value: Double) -> String {
        value.formatted(.currency(code: Locale.current.currency?.identifier ?? "USD"))
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                Text("MY LIFE OS  /  TRADING").font(.caption.weight(.semibold)).tracking(2).foregroundStyle(LifePalette.bronze)
                Text("Trade with a plan.").font(.system(size: 36, design: .serif)).foregroundStyle(LifePalette.cream)
                Text("Build your knowledge. Review your execution.").font(.subheadline).foregroundStyle(LifePalette.muted)

                HStack(spacing: 10) {
                    tradingMetric("SAVED LESSONS", "\(education.count)")
                    tradingMetric("JOURNAL ENTRIES", "\(records.count)")
                    tradingMetric("WIN RATE", journalWinRateLabel)
                }

                Picker("Trading section", selection: $activeSection) {
                    Text("Education").tag("Education")
                    Text("Trading Journal").tag("Trading Journal")
                    Text("Economic Calendar").tag("Economic Calendar")
                }
                .pickerStyle(.segmented).tint(LifePalette.bronze)
                .accessibilityIdentifier("trading.sectionPicker")

                if activeSection == "Education" {
                    educationSection
                } else if activeSection == "Trading Journal" {
                    journalSection
                } else {
                    NativeEconomicCalendarView()
                }
            }.padding(24).frame(maxWidth: 1000, alignment: .leading)
        }
        .background(LifePalette.canvas)
        .navigationTitle("Trading")
        .sheet(isPresented: $showingEditor) {
            NativeTradingEditor { record in records.append(record); saveJournal() }
        }
        .sheet(isPresented: $showingVideoEditor) {
            NativeTradingEducationEditor { item in education.append(item); saveEducation() }
        }
        .accessibilityIdentifier("trading.dashboard")
    }

    private var educationSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("TRADING EDUCATION").font(.caption.weight(.semibold)).tracking(1.5).foregroundStyle(LifePalette.bronze)
                    Text("Your personal video library").font(.title3).foregroundStyle(LifePalette.cream)
                }
                Spacer()
                Button { showingVideoEditor = true } label: { Label("Save video", systemImage: "plus") }
                    .font(.subheadline.weight(.semibold)).tint(LifePalette.bronze)
            }
            if education.isEmpty {
                VStack(alignment: .leading, spacing: 8) {
                    Image(systemName: "play.rectangle").font(.system(size: 28)).foregroundStyle(LifePalette.bronze)
                    Text("Build your trading library.").font(.system(.title3, design: .serif)).foregroundStyle(LifePalette.cream)
                    Text("Paste a YouTube link to save a lesson here. Add a topic and notes so you can find it when you study.")
                        .font(.subheadline).foregroundStyle(LifePalette.muted)
                }.frame(maxWidth: .infinity, alignment: .leading).padding(20)
                    .background(LifePalette.panel, in: RoundedRectangle(cornerRadius: 16))
            }
            ForEach(education.sorted { $0.dateAdded > $1.dateAdded }) { item in
                VStack(alignment: .leading, spacing: 10) {
                    HStack(alignment: .top, spacing: 12) {
                        Image(systemName: "play.rectangle.fill").font(.system(size: 27)).foregroundStyle(LifePalette.rose)
                        VStack(alignment: .leading, spacing: 4) {
                            Text(item.title).font(.headline).foregroundStyle(LifePalette.cream)
                            Text(item.topic).font(.caption.weight(.semibold)).foregroundStyle(LifePalette.bronze)
                        }
                        Spacer(minLength: 4)
                        Menu {
                            Button("Delete saved video", role: .destructive) {
                                education.removeAll { $0.id == item.id }
                                saveEducation()
                            }
                        } label: { Image(systemName: "ellipsis").foregroundStyle(LifePalette.muted).padding(4) }
                    }
                    if let creator = item.creator, !creator.isEmpty {
                        Label(creator, systemImage: "person.crop.circle")
                            .font(.caption).foregroundStyle(LifePalette.muted)
                    }
                    if !item.notes.isEmpty { Text(item.notes).font(.subheadline).foregroundStyle(LifePalette.muted) }
                    Link(destination: URL(string: item.url)!) {
                        Label("Watch on YouTube", systemImage: "arrow.up.right.square")
                            .font(.subheadline.weight(.semibold)).foregroundStyle(LifePalette.cream)
                            .padding(.horizontal, 13).padding(.vertical, 9)
                            .background(LifePalette.panelRaised, in: Capsule())
                    }
                }.padding(16).background(LifePalette.panel, in: RoundedRectangle(cornerRadius: 15))
            }
            Text("Your saved links, topics and notes are stored on this iPad. Internet is required to stream YouTube videos.")
                .font(.caption).foregroundStyle(LifePalette.muted)
        }
    }

    private var journalSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("TRADE JOURNAL").font(.caption.weight(.semibold)).tracking(1.5).foregroundStyle(LifePalette.bronze)
                    Text("Performance overview").font(.title3).foregroundStyle(LifePalette.cream)
                }
                Spacer()
                Button { showingEditor = true } label: { Label("Add trade", systemImage: "plus") }
                    .font(.subheadline.weight(.semibold)).tint(LifePalette.bronze)
            }

            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                tradingMetric("NET P&L", measuredTrades.isEmpty ? "—" : money(netTotal))
                tradingMetric("PROFIT FACTOR", profitFactor)
                tradingMetric("MEASURED WIN RATE", measuredWinRate)
                tradingMetric("AVG. NET / TRADE", measuredTrades.isEmpty ? "—" : money(netTotal / Double(measuredTrades.count)))
            }
            Text("Analytics use entries with a numeric P&L. Older journal entries remain saved and are excluded until you add a P&L value.")
                .font(.caption).foregroundStyle(LifePalette.muted)

            if !measuredTrades.isEmpty {
                HStack(spacing: 10) {
                    tradingMetric("AVG. WIN", winningTrades.isEmpty ? "—" : money(grossWins / Double(winningTrades.count)))
                    tradingMetric("AVG. LOSS", losingTrades.isEmpty ? "—" : money(-grossLosses / Double(losingTrades.count)))
                }
                VStack(alignment: .leading, spacing: 10) {
                    Text("SETUP PERFORMANCE").font(.caption.weight(.semibold)).tracking(1.3).foregroundStyle(LifePalette.bronze)
                    ForEach(setupSummaries, id: \.name) { item in
                        HStack {
                            VStack(alignment: .leading, spacing: 3) {
                                Text(item.name).font(.subheadline.weight(.semibold)).foregroundStyle(LifePalette.cream)
                                Text("\(item.count) measured trade\(item.count == 1 ? "" : "s")").font(.caption).foregroundStyle(LifePalette.muted)
                            }
                            Spacer()
                            Text(money(item.net)).font(.subheadline.weight(.semibold))
                                .foregroundStyle(item.net >= 0 ? LifePalette.bronze : LifePalette.rose)
                        }
                    }
                }.padding(16).background(LifePalette.panel, in: RoundedRectangle(cornerRadius: 15))
            }

            HStack {
                Text("TRADE HISTORY").font(.caption.weight(.semibold)).tracking(1.3).foregroundStyle(LifePalette.bronze)
                Spacer()
                Text("\(filteredRecords.count) entries").font(.caption).foregroundStyle(LifePalette.muted)
            }
            TextField("Search setup, instrument, notes…", text: $searchText)
                .textFieldStyle(.roundedBorder)
            Picker("Instrument filter", selection: $selectedInstrument) {
                ForEach(["All", "MNQ", "MES", "MGC", "MYM", "Other"], id: \.self) { Text($0) }
            }.pickerStyle(.segmented).tint(LifePalette.bronze)

            if filteredRecords.isEmpty {
                Text(records.isEmpty ? "Your first trade review starts here. Record the setup and the lesson—not just the result." : "No trades match these filters.")
                    .font(.subheadline).foregroundStyle(LifePalette.muted).padding(20)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(LifePalette.panel, in: RoundedRectangle(cornerRadius: 16))
            }
            ForEach(filteredRecords) { record in
                VStack(alignment: .leading, spacing: 9) {
                    HStack {
                        Text(record.instrument).font(.headline).foregroundStyle(LifePalette.cream)
                        Text("· \(record.setup)").font(.subheadline).foregroundStyle(LifePalette.muted)
                        Spacer()
                        Text(record.result.uppercased()).font(.caption2.weight(.bold))
                            .foregroundStyle(record.result == "Win" ? LifePalette.bronze : record.result == "Loss" ? LifePalette.rose : LifePalette.muted)
                    }
                    HStack {
                        Text(record.date.formatted(date: .abbreviated, time: .omitted))
                        if let quantity = record.quantity { Text("· \(quantity) contract\(quantity == 1 ? "" : "s")") }
                        if let followedPlan = record.followedPlan { Text("· Plan: \(followedPlan ? "Yes" : "No")") }
                    }.font(.caption).foregroundStyle(LifePalette.muted)
                    if let pnl = record.pnl {
                        HStack(spacing: 12) {
                            Label("Gross \(money(pnl))", systemImage: "chart.line.uptrend.xyaxis")
                            if let fees = record.fees, fees > 0 { Text("Fees \(money(fees))") }
                            if let net = record.netPnL {
                                Text("Net \(money(net))").fontWeight(.semibold)
                                    .foregroundStyle(net >= 0 ? LifePalette.bronze : LifePalette.rose)
                            }
                        }.font(.caption)
                    } else {
                        Text("Add a numeric P&L when reviewing this trade to include it in analytics.")
                            .font(.caption).foregroundStyle(LifePalette.muted)
                    }
                    if !record.notes.isEmpty { Text(record.notes).font(.subheadline).foregroundStyle(LifePalette.cream) }
                    HStack {
                        Spacer()
                        Button(role: .destructive) { records.removeAll { $0.id == record.id }; saveJournal() } label: {
                            Label("Delete", systemImage: "trash").font(.caption)
                        }
                    }
                }.padding(16).background(LifePalette.panel, in: RoundedRectangle(cornerRadius: 15))
            }
            Text("Journal entries stay on this iPad. This screen does not place trades or connect to a broker.")
                .font(.caption).foregroundStyle(LifePalette.muted)
        }
    }

    private func tradingMetric(_ title: String, _ value: String) -> some View {
        VStack(alignment: .leading, spacing: 7) {
            Text(value).font(.system(size: 23, design: .serif)).foregroundStyle(LifePalette.cream).lineLimit(1).minimumScaleFactor(0.7)
            Text(title).font(.caption2.weight(.semibold)).tracking(0.7).foregroundStyle(LifePalette.muted)
        }.frame(maxWidth: .infinity, alignment: .leading).padding(14)
            .background(LifePalette.panel, in: RoundedRectangle(cornerRadius: 14))
    }
}

private struct NativeTradingEducationEditor: View {
    @Environment(\.dismiss) private var dismiss
    @State private var title = ""
    @State private var url = ""
    @State private var topic = "Strategy"
    @State private var notes = ""
    @State private var creator = ""
    @State private var validationMessage: String?
    @State private var titleWasEdited = false
    @State private var isFetchingTitle = false
    let onSave: (NativeTradingEducationItem) -> Void

    private var normalizedURL: URL? {
        guard let parsed = URL(string: url.trimmingCharacters(in: .whitespacesAndNewlines)),
              let host = parsed.host?.lowercased(),
              ["youtube.com", "www.youtube.com", "m.youtube.com", "youtu.be", "www.youtu.be"].contains(host),
              parsed.scheme == "https" || parsed.scheme == "http" else { return nil }
        return parsed
    }
    private var canSaveVideo: Bool {
        !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && normalizedURL != nil
    }

    private func saveVideo() {
        let cleanTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !cleanTitle.isEmpty, let validURL = normalizedURL else {
            validationMessage = "Enter a title and a valid YouTube link."
            return
        }
        let cleanCreator = creator.trimmingCharacters(in: .whitespacesAndNewlines)
        let item = NativeTradingEducationItem(
            title: cleanTitle,
            url: validURL.absoluteString,
            topic: topic,
            notes: notes.trimmingCharacters(in: .whitespacesAndNewlines),
            creator: cleanCreator.isEmpty ? nil : cleanCreator
        )
        onSave(item)
        dismiss()
    }


    private func fetchYouTubeTitle(_ value: String) {
        guard let videoURL = URL(string: value.trimmingCharacters(in: .whitespacesAndNewlines)), normalizedURL != nil else { return }
        titleWasEdited = false; isFetchingTitle = true
        var components = URLComponents(string: "https://www.youtube.com/oembed")!
        components.queryItems = [URLQueryItem(name: "url", value: videoURL.absoluteString), URLQueryItem(name: "format", value: "json")]
        guard let endpoint = components.url else { isFetchingTitle = false; return }
        Task { do {
            let (data, _) = try await URLSession.shared.data(from: endpoint)
            let payload = try JSONSerialization.jsonObject(with: data) as? [String: Any]
            let fetched = payload?["title"] as? String
            let author = payload?["author_name"] as? String
            await MainActor.run {
                if !titleWasEdited, let fetched { title = fetched }
                if let author, !author.isEmpty { creator = author }
                isFetchingTitle = false
            }
        } catch {
            await MainActor.run { isFetchingTitle = false; validationMessage = "Could not fetch video details. Enter the title and channel manually." }
        } }
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Video details") {
                    TextField("Video title", text: $title).onChange(of: title) { _ in titleWasEdited = true }
                    TextField("Paste YouTube URL", text: $url).keyboardType(.URL).textInputAutocapitalization(.never).autocorrectionDisabled().onChange(of: url) { value in fetchYouTubeTitle(value) }
                    TextField("Creator / channel", text: $creator)
                    if isFetchingTitle { ProgressView("Fetching video details…") }
                    Picker("Topic", selection: $topic) {
                        ForEach(["Strategy", "Supply & Demand", "ICC", "Risk Management", "Psychology", "Market Analysis", "Other"], id: \.self) { Text($0) }
                    }
                    TextField("Study notes (optional)", text: $notes, axis: .vertical).lineLimit(3...6)
                }
                if let validationMessage {
                    Section { Text(validationMessage).font(.footnote).foregroundStyle(.red) }
                }
            }
            .navigationTitle("Save YouTube video").navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save", action: saveVideo).disabled(!canSaveVideo)
                }
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
        }.preferredColorScheme(.dark)
    }
}

private struct NativeTradingEditor: View {
    @Environment(\.dismiss) private var dismiss
    @State private var date = Date.now
    @State private var instrument = "MNQ"
    @State private var setup = "Supply & Demand"
    @State private var result = "Win"
    @State private var pnl = ""
    @State private var fees = ""
    @State private var quantity = "1"
    @State private var followedPlan = true
    @State private var notes = ""
    @State private var reviewNotes = ""
    @State private var mistake = ""
    @State private var checklist = Set<String>()
    @State private var screenshots: [String] = []
    @State private var showingScreenshotImporter = false
    @State private var importError: String?
    let onSave: (NativeTradingRecord) -> Void
    private let checklistItems = ["4H trend bias identified", "1H confirmation present", "15M entry trigger confirmed", "Risk and stop defined", "A+ setup only"]
    private var parsedPnL: Double? { Double(pnl.trimmingCharacters(in: .whitespacesAndNewlines).replacingOccurrences(of: ",", with: "")) }
    private var parsedFees: Double? { fees.isEmpty ? nil : Double(fees.trimmingCharacters(in: .whitespacesAndNewlines)) }
    private var parsedQuantity: Int? { Int(quantity) }
    private var canSave: Bool { (pnl.isEmpty || parsedPnL != nil) && (fees.isEmpty || (parsedFees != nil && (parsedFees ?? -1) >= 0)) && parsedQuantity != nil && (parsedQuantity ?? 0) > 0 }

    var body: some View {
        NavigationStack {
            Form {
                Section("Trade details") {
                    DatePicker("Trade date", selection: $date, displayedComponents: .date)
                    Picker("Instrument", selection: $instrument) { ForEach(["MNQ", "MES", "MGC", "MYM", "Other"], id: \.self) { Text($0) } }
                    Picker("Setup", selection: $setup) { ForEach(["Supply & Demand", "ICC", "Breakout", "Reversal", "Other"], id: \.self) { Text($0) } }
                    Picker("Outcome", selection: $result) { ForEach(["Win", "Loss", "Break-even"], id: \.self) { Text($0) } }
                    TextField("Contracts", text: $quantity).keyboardType(.numberPad)
                }
                Section("Pre-trade checklist") {
                    ForEach(checklistItems, id: \.self) { item in
                        Toggle(item, isOn: Binding(get: { checklist.contains(item) }, set: { checked in if checked { checklist.insert(item) } else { checklist.remove(item) } }))
                    }
                }
                Section("Trade results") {
                    TextField("Gross P&L (e.g. 125.50)", text: $pnl).keyboardType(.decimalPad)
                    TextField("Fees / commissions (optional)", text: $fees).keyboardType(.decimalPad)
                    Text("Enter gross P&L as a positive or negative amount. Net P&L is calculated after fees.").font(.caption).foregroundStyle(.secondary)
                }
                Section("Screenshots") {
                    Button { showingScreenshotImporter = true } label: { Label("Attach chart screenshots", systemImage: "photo.badge.plus") }
                    Text("\(screenshots.count) of 6 screenshots attached").font(.caption).foregroundStyle(.secondary)
                    ForEach(Array(screenshots.enumerated()), id: \.offset) { index, encoded in
                        if let data = Data(base64Encoded: encoded), let image = UIImage(data: data) {
                            HStack {
                                Image(uiImage: image).resizable().scaledToFill().frame(width: 72, height: 54).clipped().clipShape(RoundedRectangle(cornerRadius: 7))
                                Text("Chart screenshot \(index + 1)").font(.caption)
                                Spacer()
                                Button(role: .destructive) { screenshots.remove(at: index) } label: { Image(systemName: "trash") }
                            }
                        }
                    }
                }
                Section("Execution review") {
                    Toggle("Followed my trading plan", isOn: $followedPlan)
                    TextField("What went well? What would you change?", text: $reviewNotes, axis: .vertical).lineLimit(3...6)
                    TextField("Mistake or key lesson (optional)", text: $mistake, axis: .vertical).lineLimit(2...4)
                    TextField("Additional execution notes", text: $notes, axis: .vertical).lineLimit(3...6)
                }
                if let importError { Section { Text(importError).font(.footnote).foregroundStyle(.red) } }
            }
            .navigationTitle("New journal entry")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        onSave(NativeTradingRecord(date: date, instrument: instrument, setup: setup, result: result, notes: notes, pnl: parsedPnL, fees: parsedFees, quantity: parsedQuantity, followedPlan: followedPlan, screenshotData: screenshots, reviewNotes: reviewNotes, mistake: mistake, checklistCompleted: Array(checklist)))
                        dismiss()
                    }.disabled(!canSave)
                }
            }
        }
        .fileImporter(isPresented: $showingScreenshotImporter, allowedContentTypes: [.image], allowsMultipleSelection: true) { result in
            do {
                for url in try result.get() {
                    let accessed = url.startAccessingSecurityScopedResource()
                    defer { if accessed { url.stopAccessingSecurityScopedResource() } }
                    let data = try Data(contentsOf: url)
                    guard data.count <= 8 * 1024 * 1024, UIImage(data: data) != nil else { importError = "Each screenshot must be a valid image under 8 MB."; continue }
                    if screenshots.count < 6 { screenshots.append(data.base64EncodedString()) }
                }
            } catch { importError = "The selected screenshots could not be imported." }
        }
        .preferredColorScheme(.dark)
    }
}

private struct NativeVisionBoardItem: Identifiable, Codable {
    var id = UUID()
    var board: String
    var text: String
    var imageData: String?
    var x: Double
    var y: Double
    var width: Double
    var height: Double
    var rotation: Double
}

private struct NativePersonalGoal: Identifiable, Codable {
    var id = UUID()
    var title: String
    var detail: String
    var isComplete = false
}

private struct NativePersonalView: View {
    @State private var goals: [NativePersonalGoal] = Self.loadGoals()
    @State private var items: [NativeVisionBoardItem] = Self.loadBoard()
    @State private var boardNames = ["2027 Vision", "Home", "Travel", "Career", "Money"]
    @State private var selectedBoard = "2027 Vision"
    @State private var goalTitle = ""
    @State private var goalDetail = ""
    @State private var newNote = ""
    @State private var showingNoteEditor = false
    @State private var selectedPhotos: [PhotosPickerItem] = []
    @State private var dragOffsets: [UUID: CGSize] = [:]
    @State private var selectedItemID: UUID?
    @State private var importError: String?
    private static let goalKey = "native.personal.goals.v1"
    private static let boardKey = "native.personal.visionBoard.v1"
    private var boardItems: [NativeVisionBoardItem] { items.filter { $0.board == selectedBoard } }

    private static func loadGoals() -> [NativePersonalGoal] {
        guard let data = UserDefaults.standard.data(forKey: goalKey),
              let value = try? JSONDecoder().decode([NativePersonalGoal].self, from: data) else { return [] }
        return value
    }
    private static func loadBoard() -> [NativeVisionBoardItem] {
        guard let data = UserDefaults.standard.data(forKey: boardKey),
              let value = try? JSONDecoder().decode([NativeVisionBoardItem].self, from: data) else { return [] }
        return value
    }
    private func saveGoals() {
        if let data = try? JSONEncoder().encode(goals) { UserDefaults.standard.set(data, forKey: Self.goalKey) }
    }
    private func saveBoard() {
        if let data = try? JSONEncoder().encode(items) { UserDefaults.standard.set(data, forKey: Self.boardKey) }
    }
    private func addNote() {
        let clean = newNote.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !clean.isEmpty else { return }
        items.append(NativeVisionBoardItem(board: selectedBoard, text: clean, imageData: nil, x: 190, y: 190, width: 220, height: 130, rotation: 0))
        newNote = ""
        saveBoard()
    }
    private func addImage(_ data: Data) {
        guard data.count <= 12 * 1024 * 1024, let image = UIImage(data: data) else {
            importError = "That image could not be opened. Choose a JPG, PNG, or HEIC image under 12 MB."
            return
        }
        let ratio = Double(image.size.width / max(image.size.height, 1))
        let width = min(230.0, max(120.0, 160.0 * ratio))
        items.append(NativeVisionBoardItem(board: selectedBoard, text: "", imageData: data.base64EncodedString(), x: 190, y: 190, width: width, height: 170, rotation: 0))
        saveBoard()
    }
    private func update(_ item: NativeVisionBoardItem) {
        guard let index = items.firstIndex(where: { $0.id == item.id }) else { return }
        items[index] = item
        saveBoard()
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                personalHeader
                visionStudioSection
                goalEntrySection
                goalListSection
            }
            .padding(24)
            .frame(maxWidth: 1050, alignment: .leading)
        }
        .background(LifePalette.canvas)
        .navigationTitle("Personal")
        .onChange(of: selectedPhotos) { photos in
            guard !photos.isEmpty else { return }
            Task {
                for photo in photos {
                    do {
                        if let data = try await photo.loadTransferable(type: Data.self) {
                            await MainActor.run { addImage(data) }
                        }
                    } catch {
                        await MainActor.run { importError = "One of the selected photos could not be imported." }
                    }
                }
                await MainActor.run { selectedPhotos = [] }
            }
        }
        .sheet(isPresented: $showingNoteEditor) {
            NavigationStack {
                Form {
                    Section("Board note") {
                        TextField("Write a thought, goal, or quote", text: $newNote, axis: .vertical)
                            .lineLimit(3...7)
                    }
                }
                .navigationTitle("Add to vision board")
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("Cancel") { newNote = ""; showingNoteEditor = false }
                    }
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Add") { addNote(); showingNoteEditor = false }
                            .disabled(newNote.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                    }
                }
            }
            .presentationDetents([.medium, .large])
        }
        .alert("Vision board", isPresented: Binding(
            get: { importError != nil },
            set: { if !$0 { importError = nil } }
        )) {
            Button("OK", role: .cancel) { importError = nil }
        } message: {
            Text(importError ?? "")
        }
        .accessibilityIdentifier("personal.visionBoard")
    }

    private var personalHeader: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("MY LIFE OS  /  PERSONAL")
                .font(.caption.weight(.semibold)).tracking(2).foregroundStyle(LifePalette.bronze)
            Text("A life that feels like yours.")
                .font(.system(size: 35, design: .serif)).foregroundStyle(LifePalette.cream)
            Text("Collect the places, feelings, and milestones you’re making room for.")
                .font(.subheadline).foregroundStyle(LifePalette.muted)
        }
    }

    private var visionStudioSection: some View {
        VStack(alignment: .leading, spacing: 13) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("YOUR VISION STUDIO").font(.caption.weight(.semibold)).tracking(1.5).foregroundStyle(LifePalette.bronze)
                    Text(selectedBoard).font(.system(size: 27, design: .serif)).foregroundStyle(LifePalette.cream)
                }
                Spacer()
                Menu {
                    ForEach(boardNames, id: \.self) { name in
                        Button(name) { selectedBoard = name; selectedItemID = nil }
                    }
                } label: {
                    Label("Boards", systemImage: "square.grid.2x2").font(.subheadline.weight(.semibold))
                }
                .tint(LifePalette.bronze)
            }
            HStack(spacing: 9) {
                PhotosPicker(selection: $selectedPhotos, maxSelectionCount: 12, matching: .images, photoLibrary: .shared()) {
                    Label("Add Photos", systemImage: "photo.on.rectangle.angled")
                }
                Button { showingNoteEditor = true } label: { Label("Add note", systemImage: "text.quote") }
                Menu {
                    ForEach(["Dream big.", "The life I’m building.", "Soft life, strong boundaries.", "Consistency over perfection."], id: \.self) { phrase in
                        Button(phrase) {
                            items.append(NativeVisionBoardItem(board: selectedBoard, text: phrase, imageData: nil, x: 190, y: 190, width: 220, height: 110, rotation: 0))
                            saveBoard()
                        }
                    }
                } label: {
                    Label("Affirmation", systemImage: "sparkles")
                }
            }
            .buttonStyle(.bordered)
            .tint(LifePalette.bronze)

            ZStack {
                RoundedRectangle(cornerRadius: 18).fill(Color(red: 0.13, green: 0.105, blue: 0.105))
                RoundedRectangle(cornerRadius: 18).stroke(LifePalette.bronze.opacity(0.25), style: StrokeStyle(lineWidth: 1, dash: [5, 5]))
                if boardItems.isEmpty {
                    VStack(spacing: 10) {
                        Image(systemName: "photo.on.rectangle.angled").font(.system(size: 34)).foregroundStyle(LifePalette.bronze.opacity(0.8))
                        Text("Start collecting your vision").font(.system(.title3, design: .serif)).foregroundStyle(LifePalette.cream)
                        Text("Add photos and notes, then move them around to make your own collage.")
                            .font(.caption).multilineTextAlignment(.center).foregroundStyle(LifePalette.muted)
                    }
                    .padding(25)
                }
                ForEach(boardItems) { item in
                    visionItem(item)
                }
            }
            .frame(height: 590)
            .clipped()
            Text("Touch and drag items to arrange your collage. Select an item to resize, rotate, or remove it.")
                .font(.caption).foregroundStyle(LifePalette.muted)
        }
        .padding(16)
        .background(LifePalette.panel, in: RoundedRectangle(cornerRadius: 18))
    }

    private var goalEntrySection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("ADD A PERSONAL GOAL").font(.caption.weight(.semibold)).tracking(1.4).foregroundStyle(LifePalette.bronze)
            TextField("What are you working toward?", text: $goalTitle)
            TextField("Why it matters or your next step", text: $goalDetail, axis: .vertical).lineLimit(2...4)
            Button {
                let clean = goalTitle.trimmingCharacters(in: .whitespacesAndNewlines)
                guard !clean.isEmpty else { return }
                goals.insert(NativePersonalGoal(title: clean, detail: goalDetail), at: 0)
                goalTitle = ""
                goalDetail = ""
                saveGoals()
            } label: {
                Label("Save goal", systemImage: "plus.circle.fill")
            }
            .disabled(goalTitle.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
        }
        .padding(18)
        .background(LifePalette.panel, in: RoundedRectangle(cornerRadius: 16))
    }

    @ViewBuilder
    private var goalListSection: some View {
        Text("YOUR PERSONAL GOALS")
            .font(.caption.weight(.semibold)).tracking(1.4).foregroundStyle(LifePalette.bronze)
        if goals.isEmpty {
            Text("Your goals, intentions and personal projects will live here.")
                .font(.subheadline).foregroundStyle(LifePalette.muted).padding(18)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(LifePalette.panel, in: RoundedRectangle(cornerRadius: 14))
        }
        ForEach(goals) { goal in
            HStack(alignment: .top, spacing: 12) {
                Button {
                    if let index = goals.firstIndex(where: { $0.id == goal.id }) {
                        goals[index].isComplete.toggle()
                        saveGoals()
                    }
                } label: {
                    Image(systemName: goal.isComplete ? "checkmark.circle.fill" : "circle")
                        .font(.title2).foregroundStyle(LifePalette.bronze)
                }
                .buttonStyle(.plain)
                VStack(alignment: .leading, spacing: 5) {
                    Text(goal.title).font(.headline).foregroundStyle(LifePalette.cream).strikethrough(goal.isComplete)
                    if !goal.detail.isEmpty {
                        Text(goal.detail).font(.subheadline).foregroundStyle(LifePalette.muted)
                    }
                }
                Spacer()
                Button(role: .destructive) {
                    goals.removeAll { $0.id == goal.id }
                    saveGoals()
                } label: {
                    Image(systemName: "trash")
                }
            }
            .padding(15)
            .background(LifePalette.panel, in: RoundedRectangle(cornerRadius: 14))
        }
    }

    @ViewBuilder
    private func visionItem(_ item: NativeVisionBoardItem) -> some View {
        let selected = selectedItemID == item.id
        VStack(spacing: 5) {
            if let encoded = item.imageData, let data = Data(base64Encoded: encoded), let image = UIImage(data: data) {
                Image(uiImage: image).resizable().scaledToFill()
                    .frame(width: item.width, height: item.height).clipped()
                    .clipShape(RoundedRectangle(cornerRadius: 10))
            } else {
                Text(item.text).font(.system(.body, design: .serif).weight(.medium)).multilineTextAlignment(.center)
                    .foregroundStyle(LifePalette.cream).padding(12)
                    .frame(width: item.width, height: item.height)
                    .background(LifePalette.panelRaised, in: RoundedRectangle(cornerRadius: 10))
            }
            if selected {
                HStack(spacing: 12) {
                    Button { update(NativeVisionBoardItem(id: item.id, board: item.board, text: item.text, imageData: item.imageData, x: item.x, y: item.y, width: max(100, item.width - 20), height: max(90, item.height - 15), rotation: item.rotation)) } label: { Image(systemName: "minus.magnifyingglass") }
                    Button { update(NativeVisionBoardItem(id: item.id, board: item.board, text: item.text, imageData: item.imageData, x: item.x, y: item.y, width: min(300, item.width + 20), height: min(250, item.height + 15), rotation: item.rotation)) } label: { Image(systemName: "plus.magnifyingglass") }
                    Button { update(NativeVisionBoardItem(id: item.id, board: item.board, text: item.text, imageData: item.imageData, x: item.x, y: item.y, width: item.width, height: item.height, rotation: item.rotation + 5)) } label: { Image(systemName: "rotate.right") }
                    Button(role: .destructive) { items.removeAll { $0.id == item.id }; selectedItemID = nil; saveBoard() } label: { Image(systemName: "trash") }
                }.font(.caption).buttonStyle(.bordered).tint(LifePalette.bronze)
            }
        }
        .padding(5)
        .background(selected ? LifePalette.bronze.opacity(0.22) : .clear, in: RoundedRectangle(cornerRadius: 12))
        .overlay(RoundedRectangle(cornerRadius: 12).stroke(selected ? LifePalette.bronze : .clear, lineWidth: 1))
        .rotationEffect(.degrees(item.rotation))
        .position(x: item.x + (dragOffsets[item.id]?.width ?? 0), y: item.y + (dragOffsets[item.id]?.height ?? 0))
        .onTapGesture { selectedItemID = item.id }
        .gesture(DragGesture(minimumDistance: 2)
            .onChanged { value in
                selectedItemID = item.id
                dragOffsets[item.id] = value.translation
            }
            .onEnded { value in
                let moved = NativeVisionBoardItem(
                    id: item.id, board: item.board, text: item.text, imageData: item.imageData,
                    x: min(650, max(item.width / 2 + 8, item.x + value.translation.width)),
                    y: min(570, max(item.height / 2 + 8, item.y + value.translation.height)),
                    width: item.width, height: item.height, rotation: item.rotation
                )
                update(moved)
                dragOffsets[item.id] = nil
            })
    }
}


private struct NativeTripPlace: Identifiable, Codable {
    var id = UUID()
    var name: String
    var address: String
    var category: String
    var notes: String
    var isVisited = false

    var mapsURL: URL? {
        var components = URLComponents(string: "https://maps.apple.com/")
        let search = [name, address].filter { !$0.isEmpty }.joined(separator: ", ")
        components?.queryItems = [URLQueryItem(name: "q", value: search)]
        return components?.url
    }
}

private struct NativeTrip: Identifiable, Codable {
    var id = UUID()
    var destination: String
    var startDate: Date
    var endDate: Date
    var notes: String
    var places: [NativeTripPlace] = []

    private enum CodingKeys: String, CodingKey {
        case id, destination, startDate, endDate, notes, places
    }
    init(id: UUID = UUID(), destination: String, startDate: Date, endDate: Date, notes: String, places: [NativeTripPlace] = []) {
        self.id = id
        self.destination = destination
        self.startDate = startDate
        self.endDate = endDate
        self.notes = notes
        self.places = places
    }
    init(from decoder: Decoder) throws {
        let values = try decoder.container(keyedBy: CodingKeys.self)
        id = try values.decodeIfPresent(UUID.self, forKey: .id) ?? UUID()
        destination = try values.decode(String.self, forKey: .destination)
        startDate = try values.decode(Date.self, forKey: .startDate)
        endDate = try values.decode(Date.self, forKey: .endDate)
        notes = try values.decodeIfPresent(String.self, forKey: .notes) ?? ""
        places = try values.decodeIfPresent([NativeTripPlace].self, forKey: .places) ?? []
    }
}

private struct NativeTravelView: View {
    @State private var trips: [NativeTrip] = Self.load()
    @State private var showingEditor = false
    @State private var placeTripID: UUID?
    private static let key = "native.travel.trips.v1"
    private static func load() -> [NativeTrip] {
        guard let data = UserDefaults.standard.data(forKey: key),
              let value = try? JSONDecoder().decode([NativeTrip].self, from: data) else { return [] }
        return value
    }
    private func save() {
        if let data = try? JSONEncoder().encode(trips) { UserDefaults.standard.set(data, forKey: Self.key) }
    }
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                Text("MY LIFE OS  /  TRAVEL").font(.caption.weight(.semibold)).tracking(2).foregroundStyle(LifePalette.bronze)
                Text("Somewhere worth looking forward to.").font(.system(size: 34, design: .serif)).foregroundStyle(LifePalette.cream)
                Text("Plan the trip, collect the places, and open every stop in Apple Maps.").font(.subheadline).foregroundStyle(LifePalette.muted)
                HStack {
                    Text("YOUR TRIPS").font(.caption.weight(.semibold)).tracking(1.5).foregroundStyle(LifePalette.bronze)
                    Spacer()
                    Button { showingEditor = true } label: { Label("Add trip", systemImage: "plus") }
                }
                if trips.isEmpty {
                    Text("Your next adventure starts with a destination and a date.")
                        .font(.subheadline).foregroundStyle(LifePalette.muted).padding(20)
                        .frame(maxWidth: .infinity, alignment: .leading).background(LifePalette.panel, in: RoundedRectangle(cornerRadius: 16))
                }
                ForEach(trips.sorted { $0.startDate < $1.startDate }) { trip in
                    tripCard(trip)
                }
            }.padding(24).frame(maxWidth: 1000, alignment: .leading)
        }.background(LifePalette.canvas).navigationTitle("Travel")
         .sheet(isPresented: $showingEditor) { NativeTripEditor { trip in trips.append(trip); save() } }
         .sheet(item: Binding(
            get: { placeTripID.map(PlaceTripSelection.init(id:)) },
            set: { placeTripID = $0?.id }
         )) { selection in
            NativeTripPlaceEditor { place in
                guard let index = trips.firstIndex(where: { $0.id == selection.id }) else { return }
                trips[index].places.append(place)
                save()
            }
         }
         .accessibilityIdentifier("travel.trips")
    }

    private func tripCard(_ trip: NativeTrip) -> some View {
        VStack(alignment: .leading, spacing: 13) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 7) {
                    Text(trip.destination).font(.system(size: 24, design: .serif)).foregroundStyle(LifePalette.cream)
                    Text("\(trip.startDate.formatted(date: .abbreviated, time: .omitted)) – \(trip.endDate.formatted(date: .abbreviated, time: .omitted))")
                        .font(.caption.weight(.semibold)).foregroundStyle(LifePalette.bronze)
                    if trip.startDate > .now {
                        Text("\(max(0, Calendar.current.dateComponents([.day], from: Calendar.current.startOfDay(for: .now), to: Calendar.current.startOfDay(for: trip.startDate)).day ?? 0)) days until departure")
                            .font(.caption).foregroundStyle(LifePalette.muted)
                    }
                }
                Spacer()
                Menu {
                    Button { placeTripID = trip.id } label: { Label("Add a place", systemImage: "mappin.and.ellipse") }
                    Button(role: .destructive) { trips.removeAll { $0.id == trip.id }; save() } label: { Label("Delete trip", systemImage: "trash") }
                } label: { Image(systemName: "ellipsis.circle").font(.title2).foregroundStyle(LifePalette.bronze) }
            }
            if !trip.notes.isEmpty { Text(trip.notes).font(.subheadline).foregroundStyle(LifePalette.muted) }
            HStack {
                Text("PLACES TO EXPLORE").font(.caption2.weight(.semibold)).tracking(1.4).foregroundStyle(LifePalette.bronze)
                Spacer()
                Text("\(trip.places.count) saved").font(.caption).foregroundStyle(LifePalette.muted)
            }
            if trip.places.isEmpty {
                Text("Add restaurants, sights, shops, and places you want to visit.")
                    .font(.caption).foregroundStyle(LifePalette.muted)
            }
            ForEach(trip.places) { place in
                HStack(alignment: .top, spacing: 11) {
                    Image(systemName: place.category == "Eat" ? "fork.knife" : place.category == "See" ? "camera" : place.category == "Shop" ? "bag" : "mappin.and.ellipse")
                        .foregroundStyle(LifePalette.bronze).frame(width: 22).padding(.top, 2)
                    VStack(alignment: .leading, spacing: 4) {
                        Text(place.name).font(.subheadline.weight(.semibold)).foregroundStyle(LifePalette.cream)
                        Text([place.category, place.address].filter { !$0.isEmpty }.joined(separator: " · "))
                            .font(.caption).foregroundStyle(LifePalette.muted)
                        if !place.notes.isEmpty { Text(place.notes).font(.caption).foregroundStyle(LifePalette.muted) }
                        HStack(spacing: 14) {
                            if let url = place.mapsURL {
                                Link(destination: url) { Label("Open in Apple Maps", systemImage: "map").font(.caption.weight(.semibold)) }
                                    .tint(LifePalette.bronze)
                            }
                            Button {
                                guard let tripIndex = trips.firstIndex(where: { $0.id == trip.id }),
                                      let placeIndex = trips[tripIndex].places.firstIndex(where: { $0.id == place.id }) else { return }
                                trips[tripIndex].places[placeIndex].isVisited.toggle()
                                save()
                            } label: {
                                Label(place.isVisited ? "Visited" : "Mark visited", systemImage: place.isVisited ? "checkmark.circle.fill" : "circle")
                                    .font(.caption)
                            }.tint(LifePalette.rose)
                            Button(role: .destructive) {
                                guard let tripIndex = trips.firstIndex(where: { $0.id == trip.id }) else { return }
                                trips[tripIndex].places.removeAll { $0.id == place.id }
                                save()
                            } label: { Image(systemName: "trash").font(.caption) }
                        }.padding(.top, 3)
                    }
                    Spacer(minLength: 0)
                }.padding(12).background(LifePalette.panelRaised, in: RoundedRectangle(cornerRadius: 12))
            }
            Button { placeTripID = trip.id } label: {
                Label("Add a place to this trip", systemImage: "plus.circle.fill")
                    .font(.subheadline.weight(.semibold))
            }.tint(LifePalette.bronze)
        }.padding(17).background(LifePalette.panel, in: RoundedRectangle(cornerRadius: 15))
    }
}

private struct PlaceTripSelection: Identifiable {
    let id: UUID
}

private struct NativeTripPlaceEditor: View {
    @Environment(\.dismiss) private var dismiss
    @State private var name = ""
    @State private var address = ""
    @State private var category = "Eat"
    @State private var notes = ""
    let onSave: (NativeTripPlace) -> Void
    private let categories = ["Eat", "See", "Shop", "Stay", "Other"]
    var body: some View {
        NavigationStack {
            Form {
                Section("Place") {
                    TextField("Restaurant, attraction, or place name", text: $name)
                    TextField("Street address or city (optional)", text: $address)
                    Picker("Category", selection: $category) {
                        ForEach(categories, id: \.self) { Text($0) }
                    }
                }
                Section("Your notes") {
                    TextField("What do you want to remember?", text: $notes, axis: .vertical).lineLimit(3...6)
                }
                Section {
                    Label("A Maps link will be created automatically from the place name and address.", systemImage: "apple.mappin.and.ellipse")
                        .font(.caption).foregroundStyle(LifePalette.muted)
                }
            }.navigationTitle("Add a place").toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        onSave(NativeTripPlace(name: name.trimmingCharacters(in: .whitespacesAndNewlines),
                                               address: address.trimmingCharacters(in: .whitespacesAndNewlines),
                                               category: category, notes: notes))
                        dismiss()
                    }.disabled(name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }.preferredColorScheme(.dark)
    }
}

private struct YahooVirgoHoroscope: Codable {
    let monthKey: String
    let monthLabel: String
    let sign: String
    let summary: String
    let sourceUrl: String
    let sourceTitle: String
    let updatedAt: String
    var stale: Bool?
}

@MainActor
private final class YahooVirgoHoroscopeModel: ObservableObject {
    @Published private(set) var reading: YahooVirgoHoroscope?
    @Published private(set) var isLoading = false
    @Published private(set) var status = "Loading Yahoo Life's monthly Virgo reading…"
    private let cacheKey = "native.mystical.yahooVirgo.monthly.v1"
    private let endpoint = URL(string: "https://my-life-os-hxthpl.v2.appdeploy.ai/api/horoscope")!

    init() {
        if let data = UserDefaults.standard.data(forKey: cacheKey),
           let cached = try? JSONDecoder().decode(YahooVirgoHoroscope.self, from: data) {
            reading = cached
            status = "Saved reading available offline"
        }
    }

    func refresh() async {
        guard !isLoading else { return }
        isLoading = true
        defer { isLoading = false }
        do {
            var request = URLRequest(url: endpoint)
            request.timeoutInterval = 25
            request.setValue("application/json", forHTTPHeaderField: "Accept")
            let (data, response) = try await URLSession.shared.data(for: request)
            guard let http = response as? HTTPURLResponse, (200..<300).contains(http.statusCode) else {
                throw URLError(.badServerResponse)
            }
            let decoded = try JSONDecoder().decode(YahooVirgoHoroscope.self, from: data)
            let text = decoded.summary.trimmingCharacters(in: .whitespacesAndNewlines)
            guard decoded.sign.caseInsensitiveCompare("Virgo") == .orderedSame,
                  !text.isEmpty, text.count >= 120,
                  let source = URL(string: decoded.sourceUrl),
                  source.scheme == "https", source.host == "www.yahoo.com" else {
                throw URLError(.cannotParseResponse)
            }
            reading = decoded
            if let saved = try? JSONEncoder().encode(decoded) {
                UserDefaults.standard.set(saved, forKey: cacheKey)
            }
            status = decoded.stale == true ? "Yahoo's latest refresh is delayed · showing the last saved reading" : "Updated from Yahoo Life"
        } catch {
            status = reading == nil
                ? "Yahoo Life's monthly reading is unavailable right now. Check your connection and try again."
                : "Offline · showing your last saved Yahoo Life reading"
        }
    }
}

private struct DailyVirgoHoroscopeWebView: UIViewRepresentable {
    let reloadToken: Int
    private let sourceURL = URL(string: "https://www.astrology.com/horoscope/daily/virgo.html")!

    func makeUIView(context: Context) -> WKWebView {
        let view = WKWebView(frame: .zero)
        view.backgroundColor = UIColor(red: 0.055, green: 0.047, blue: 0.060, alpha: 1)
        view.isOpaque = false
        view.scrollView.backgroundColor = view.backgroundColor
        view.scrollView.contentInsetAdjustmentBehavior = .never
        view.load(URLRequest(url: sourceURL, cachePolicy: .useProtocolCachePolicy, timeoutInterval: 25))
        return view
    }

    func updateUIView(_ view: WKWebView, context: Context) {
        if view.url == nil || context.coordinator.lastReloadToken != reloadToken {
            context.coordinator.lastReloadToken = reloadToken
            view.load(URLRequest(url: sourceURL, cachePolicy: .reloadIgnoringLocalCacheData, timeoutInterval: 25))
        }
    }

    func makeCoordinator() -> Coordinator { Coordinator() }
    final class Coordinator { var lastReloadToken = 0 }
}

private struct NativeMysticalView: View {
    @State private var journal = UserDefaults.standard.string(forKey: "native.mystical.journal.v1") ?? ""
    @State private var selectedCard = UserDefaults.standard.string(forKey: "native.mystical.card.v1") ?? ""
    @StateObject private var horoscope = YahooVirgoHoroscopeModel()
    @State private var dailyHoroscopeReloadToken = 0
    private let cards = [
        ("The Star", "Renewal, hope and trust in the path ahead."),
        ("The Empress", "Nurture what you are growing. Give creativity room."),
        ("Strength", "Gentle confidence can be more powerful than force."),
        ("The Hermit", "Step back from the noise and listen inward."),
        ("The Sun", "Make space for clarity, joy and honest expression."),
        ("The Chariot", "Choose your direction and move with intention."),
        ("Temperance", "Find a sustainable rhythm through balance.")
    ]
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                Text("MY LIFE OS  /  TAROT & HOROSCOPE").font(.caption.weight(.semibold)).tracking(2).foregroundStyle(LifePalette.bronze)
                Text("A moment for reflection.").font(.system(size: 36, design: .serif)).foregroundStyle(LifePalette.cream)
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Label("VIRGO · DAILY HOROSCOPE", systemImage: "sun.max.fill")
                            .font(.caption.weight(.semibold)).tracking(1.1).foregroundStyle(LifePalette.bronze)
                        Spacer()
                        Button { dailyHoroscopeReloadToken += 1 } label: {
                            Image(systemName: "arrow.clockwise")
                        }
                        .accessibilityLabel("Refresh daily Virgo horoscope")
                    }
                    Text("Today's reading from Astrology.com")
                        .font(.system(.title2, design: .serif)).foregroundStyle(LifePalette.cream)
                    DailyVirgoHoroscopeWebView(reloadToken: dailyHoroscopeReloadToken)
                        .frame(height: 620)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                    HStack {
                        Text("Original horoscope content · Astrology.com")
                            .font(.caption).foregroundStyle(LifePalette.muted)
                        Spacer()
                        Link("Open source", destination: URL(string: "https://www.astrology.com/horoscope/daily/virgo.html")!)
                            .font(.caption.weight(.semibold)).tint(LifePalette.bronze)
                    }
                }
                .padding(20)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(LifePalette.panel, in: RoundedRectangle(cornerRadius: 16))
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Label("VIRGO · MONTHLY HOROSCOPE", systemImage: "sparkles")
                            .font(.caption.weight(.semibold)).tracking(1.1).foregroundStyle(LifePalette.bronze)
                        Spacer()
                        Button { Task { await horoscope.refresh() } } label: {
                            if horoscope.isLoading { ProgressView().tint(LifePalette.bronze) }
                            else { Image(systemName: "arrow.clockwise") }
                        }
                        .disabled(horoscope.isLoading)
                        .accessibilityLabel("Refresh Yahoo Virgo horoscope")
                    }
                    if let reading = horoscope.reading {
                        Text(reading.monthLabel).font(.system(.title2, design: .serif)).foregroundStyle(LifePalette.cream)
                        Text(reading.summary).font(.body).foregroundStyle(LifePalette.cream).fixedSize(horizontal: false, vertical: true)
                        if let source = URL(string: reading.sourceUrl) {
                            Link("Read the original on Yahoo Life", destination: source)
                                .font(.caption.weight(.semibold)).tint(LifePalette.bronze)
                        }
                        Text(horoscope.status).font(.caption).foregroundStyle(LifePalette.muted)
                    } else {
                        Text(horoscope.status).font(.subheadline).foregroundStyle(LifePalette.muted)
                    }
                }.padding(20).frame(maxWidth: .infinity, alignment: .leading)
                    .background(LifePalette.panel, in: RoundedRectangle(cornerRadius: 16))
                VStack(alignment: .leading, spacing: 9) {
                    Text("VIRGO · DAILY INTENTION").font(.caption.weight(.semibold)).tracking(1.4).foregroundStyle(LifePalette.bronze)
                    Text("Let thoughtful planning support you, not restrict you. Choose one meaningful priority, then leave room for the unexpected.")
                        .font(.system(.title3, design: .serif)).foregroundStyle(LifePalette.cream)
                    Text("A reflective prompt, not a predictive forecast.").font(.caption).foregroundStyle(LifePalette.muted)
                }.padding(20).background(LifePalette.panel, in: RoundedRectangle(cornerRadius: 16))
                VStack(alignment: .leading, spacing: 12) {
                    Text("ONE-CARD REFLECTION").font(.caption.weight(.semibold)).tracking(1.4).foregroundStyle(LifePalette.bronze)
                    if let card = cards.first(where: { $0.0 == selectedCard }) {
                        Text(card.0).font(.system(size: 30, design: .serif)).foregroundStyle(LifePalette.cream)
                        Text(card.1).font(.subheadline).foregroundStyle(LifePalette.muted)
                    } else {
                        Text("Draw a card when you are ready to reflect.").font(.subheadline).foregroundStyle(LifePalette.muted)
                    }
                    Button {
                        selectedCard = cards.randomElement()?.0 ?? "The Star"
                        UserDefaults.standard.set(selectedCard, forKey: "native.mystical.card.v1")
                    } label: { Label("Draw a card", systemImage: "sparkles") }
                        .buttonStyle(.borderedProminent).tint(LifePalette.bronze).foregroundStyle(LifePalette.ink)
                }.padding(20).background(LifePalette.panel, in: RoundedRectangle(cornerRadius: 16))
                VStack(alignment: .leading, spacing: 10) {
                    Text("REFLECTION JOURNAL").font(.caption.weight(.semibold)).tracking(1.4).foregroundStyle(LifePalette.bronze)
                    TextEditor(text: $journal).frame(minHeight: 150).scrollContentBackground(.hidden)
                        .padding(8).background(LifePalette.panelRaised, in: RoundedRectangle(cornerRadius: 12))
                    Button("Save reflection") { UserDefaults.standard.set(journal, forKey: "native.mystical.journal.v1") }
                }.padding(18).background(LifePalette.panel, in: RoundedRectangle(cornerRadius: 16))
            }.padding(24).frame(maxWidth: 950, alignment: .leading)
        }.background(LifePalette.canvas).navigationTitle("Tarot & Horoscope")
         .accessibilityIdentifier("mystical.reflection")
         .task { await horoscope.refresh() }
    }
}

private struct TodayWeatherResponse: Decodable {
    struct Current: Decodable { let temperature_2m: Double; let apparent_temperature: Double; let relative_humidity_2m: Int; let weather_code: Int; let wind_speed_10m: Double }
    struct Daily: Decodable { let time: [String]; let weather_code: [Int]; let temperature_2m_max: [Double]; let temperature_2m_min: [Double] }
    let current: Current
    let daily: Daily
}

@MainActor
private final class TodayWeatherModel: NSObject, ObservableObject, CLLocationManagerDelegate {
    @Published var place = "Your location"
    @Published var current: TodayWeatherResponse.Current?
    @Published var daily: [(date: String, code: Int, high: Double, low: Double)] = []
    @Published var status = "Allow location access to see your local forecast."
    @Published var isLoading = false
    private let manager = CLLocationManager()
    override init() { super.init(); manager.delegate = self }
    func requestLocation() {
        switch manager.authorizationStatus {
        case .notDetermined: manager.requestWhenInUseAuthorization()
        case .authorizedAlways, .authorizedWhenInUse: manager.requestLocation()
        case .denied, .restricted: status = "Location is off. Enable it in iPad Settings to see local weather."
        @unknown default: status = "Location permission is unavailable."
        }
    }
    nonisolated func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        let authorizationStatus = manager.authorizationStatus
        Task { @MainActor [weak self] in
            guard let self else { return }
            if authorizationStatus == .authorizedAlways || authorizationStatus == .authorizedWhenInUse {
                self.manager.requestLocation()
            } else if authorizationStatus == .denied || authorizationStatus == .restricted {
                self.status = "Location is off. Enable it in iPad Settings to see local weather."
            }
        }
    }
    nonisolated func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        Task { @MainActor [weak self] in
            self?.status = "Could not determine your location. Check location permission and try again."
        }
    }
    nonisolated func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let location = locations.last else { return }
        let latitude = location.coordinate.latitude
        let longitude = location.coordinate.longitude
        Task { @MainActor [weak self] in
            await self?.load(latitude: latitude, longitude: longitude)
        }
    }
    func load(latitude: Double, longitude: Double) async {
        isLoading = true
        defer { isLoading = false }
        var components = URLComponents(string: "https://api.open-meteo.com/v1/forecast")!
        components.queryItems = [
            URLQueryItem(name: "latitude", value: String(latitude)),
            URLQueryItem(name: "longitude", value: String(longitude)),
            URLQueryItem(name: "current", value: "temperature_2m,apparent_temperature,relative_humidity_2m,weather_code,wind_speed_10m"),
            URLQueryItem(name: "daily", value: "weather_code,temperature_2m_max,temperature_2m_min"),
            URLQueryItem(name: "temperature_unit", value: "fahrenheit"),
            URLQueryItem(name: "wind_speed_unit", value: "mph"),
            URLQueryItem(name: "timezone", value: "auto"),
            URLQueryItem(name: "forecast_days", value: "7")
        ]
        do {
            let (data, _) = try await URLSession.shared.data(from: components.url!)
            let result = try JSONDecoder().decode(TodayWeatherResponse.self, from: data)
            current = result.current
            daily = result.daily.time.indices.map { i in
                (result.daily.time[i], result.daily.weather_code[i], result.daily.temperature_2m_max[i], result.daily.temperature_2m_min[i])
            }
            status = "Updated just now · Open-Meteo"
            let location = CLLocation(latitude: latitude, longitude: longitude)
            if let placemark = try? await CLGeocoder().reverseGeocodeLocation(location).first,
               let city = placemark.locality ?? placemark.subAdministrativeArea {
                place = city
            }
        } catch {
            status = current == nil ? "Weather is unavailable right now. Try refreshing when you are online." : "Showing the last forecast available."
        }
    }
    func refresh() { requestLocation() }
    func symbol(for code: Int) -> String {
        switch code {
        case 0: "sun.max.fill"
        case 1, 2: "cloud.sun.fill"
        case 3: "cloud.fill"
        case 45, 48: "cloud.fog.fill"
        case 51...67: "cloud.drizzle.fill"
        case 71...77: "cloud.snow.fill"
        case 80...82: "cloud.heavyrain.fill"
        case 85, 86: "cloud.snow.fill"
        case 95...99: "cloud.bolt.rain.fill"
        default: "cloud.sun.fill"
        }
    }
    func description(for code: Int) -> String {
        switch code {
        case 0: "Clear"
        case 1: "Mostly clear"
        case 2: "Partly cloudy"
        case 3: "Overcast"
        case 45, 48: "Fog"
        case 51...55: "Drizzle"
        case 56, 57: "Freezing drizzle"
        case 61...65: "Rain"
        case 66, 67: "Freezing rain"
        case 71...77: "Snow"
        case 80...82: "Rain showers"
        case 85, 86: "Snow showers"
        case 95...99: "Thunderstorms"
        default: "Weather"
        }
    }
}

private struct TodayWeatherCard: View {
    @StateObject private var weather = TodayWeatherModel()
    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("LOCAL WEATHER").font(.caption2.weight(.semibold)).tracking(1.5).foregroundStyle(LifePalette.bronze)
                    Text(weather.place).font(.system(size: 21, design: .serif)).foregroundStyle(LifePalette.cream)
                }
                Spacer()
                Button { weather.refresh() } label: {
                    Image(systemName: "arrow.clockwise").foregroundStyle(LifePalette.bronze)
                }.accessibilityLabel("Refresh weather").disabled(weather.isLoading)
            }
            if let current = weather.current {
                HStack(spacing: 18) {
                    Image(systemName: weather.symbol(for: current.weather_code))
                        .font(.system(size: 43)).foregroundStyle(LifePalette.bronze).frame(width: 58)
                    VStack(alignment: .leading, spacing: 3) {
                        Text("\(Int(current.temperature_2m.rounded()))°")
                            .font(.system(size: 43, weight: .regular, design: .serif)).foregroundStyle(LifePalette.cream)
                        Text(weather.description(for: current.weather_code)).font(.subheadline).foregroundStyle(LifePalette.muted)
                    }
                    Spacer()
                    VStack(alignment: .trailing, spacing: 4) {
                        Text("Feels \(Int(current.apparent_temperature.rounded()))°")
                        Text("Humidity \(current.relative_humidity_2m)%")
                        Text("Wind \(Int(current.wind_speed_10m.rounded())) mph")
                    }.font(.caption).foregroundStyle(LifePalette.muted)
                }
                if !weather.daily.isEmpty {
                    Divider().overlay(LifePalette.panelRaised)
                    HStack(spacing: 8) {
                        ForEach(Array(weather.daily.prefix(7).enumerated()), id: \.offset) { index, day in
                            VStack(spacing: 6) {
                                Text(index == 0 ? "Today" : Self.weekday(day.date))
                                    .font(.caption2.weight(.semibold)).foregroundStyle(LifePalette.muted)
                                Image(systemName: weather.symbol(for: day.code)).foregroundStyle(LifePalette.bronze)
                                Text("\(Int(day.high.rounded()))°").font(.caption.weight(.semibold)).foregroundStyle(LifePalette.cream)
                                Text("\(Int(day.low.rounded()))°").font(.caption2).foregroundStyle(LifePalette.muted)
                            }.frame(maxWidth: .infinity)
                        }
                    }
                }
            } else {
                HStack(spacing: 10) {
                    if weather.isLoading { ProgressView().tint(LifePalette.bronze) }
                    Text(weather.status).font(.subheadline).foregroundStyle(LifePalette.muted)
                    Spacer()
                    if !weather.isLoading {
                        Button("Enable location") { weather.requestLocation() }.font(.caption.weight(.semibold))
                    }
                }
            }
            Text(weather.status).font(.caption2).foregroundStyle(LifePalette.muted)
        }
        .padding(18).background(LifePalette.panel, in: RoundedRectangle(cornerRadius: 18))
        .overlay(RoundedRectangle(cornerRadius: 18).stroke(LifePalette.bronze.opacity(0.16), lineWidth: 1))
        .task { weather.requestLocation() }
        .accessibilityIdentifier("dashboard.weather")
    }
    private static func weekday(_ value: String) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        guard let date = formatter.date(from: value) else { return "—" }
        return date.formatted(.dateTime.weekday(.narrow))
    }
}

private struct NativeHabitsView: View {
    @EnvironmentObject private var workspace: NativeWorkspaceStore
    @State private var selectedDay = Calendar.current.startOfDay(for: .now)
    @State private var editorHabit: NativeHabit?
    @State private var showingEditor = false
    @State private var showingHistory = false

    private let calendar = Calendar.current
    private var week: [Date] {
        let today = calendar.startOfDay(for: .now)
        let weekday = calendar.component(.weekday, from: today)
        let start = calendar.date(byAdding: .day, value: 1 - weekday, to: today) ?? today
        return (0..<7).compactMap { calendar.date(byAdding: .day, value: $0, to: start) }
    }
    private var todaysHabits: [NativeHabit] {
        workspace.habits.filter { $0.isActive && $0.scheduledWeekdays.contains(calendar.component(.weekday, from: selectedDay)) }
    }
    private var completedCount: Int { todaysHabits.filter { workspace.isHabitComplete($0, on: selectedDay) }.count }
    private var completionRatio: Double { todaysHabits.isEmpty ? 0 : Double(completedCount) / Double(todaysHabits.count) }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("MY LIFE OS  /  SHOW UP FOR YOURSELF")
                        .font(.caption.weight(.semibold)).tracking(2).foregroundStyle(LifePalette.bronze)
                    Text("Small rituals. Real progress.")
                        .font(.system(size: 36, weight: .regular, design: .serif)).foregroundStyle(LifePalette.cream)
                    Text("Build routines that fit your life, then watch consistency add up.")
                        .font(.subheadline).foregroundStyle(LifePalette.muted)
                }
                weekPicker
                progressCard
                habitList
                historyCard
            }
            .padding(26).frame(maxWidth: 1080, alignment: .leading)
            .frame(maxWidth: .infinity, alignment: .topLeading)
        }
        .background(LifePalette.canvas).navigationTitle("Goals & Habits")
        .accessibilityIdentifier("habits.scroll")
        .sheet(isPresented: $showingEditor) {
            NativeHabitEditor(habit: editorHabit) { title, symbol, weekdays in
                if let existing = editorHabit {
                    workspace.updateHabit(existing, title: title, symbol: symbol, scheduledWeekdays: weekdays)
                } else {
                    workspace.addHabit(title: title, symbol: symbol, scheduledWeekdays: weekdays)
                }
            }
        }
        .sheet(isPresented: $showingHistory) { NativeHabitHistoryView() .environmentObject(workspace) }
    }

    private var weekPicker: some View {
        HStack(spacing: 8) {
            ForEach(week, id: \.self) { date in
                let selected = calendar.isDate(date, inSameDayAs: selectedDay)
                Button { selectedDay = date } label: {
                    VStack(spacing: 7) {
                        Text(date.formatted(.dateTime.weekday(.narrow)))
                            .font(.caption.weight(.semibold)).foregroundStyle(selected ? LifePalette.ink : LifePalette.muted)
                        Text(date.formatted(.dateTime.day()))
                            .font(.system(.body, design: .rounded).weight(.semibold))
                            .foregroundStyle(selected ? LifePalette.ink : LifePalette.cream)
                    }
                    .frame(maxWidth: .infinity).padding(.vertical, 12)
                    .background(selected ? LifePalette.bronze : LifePalette.panel, in: RoundedRectangle(cornerRadius: 13))
                }.buttonStyle(.plain)
                    .accessibilityLabel(date.formatted(date: .complete, time: .omitted))
                    .accessibilityAddTraits(selected ? .isSelected : [])
            }
        }
        .padding(12).background(LifePalette.panel.opacity(0.65), in: RoundedRectangle(cornerRadius: 17))
    }

    private var progressCard: some View {
        HStack(spacing: 18) {
            ZStack {
                Circle().stroke(LifePalette.panelRaised, lineWidth: 8)
                Circle().trim(from: 0, to: completionRatio).stroke(LifePalette.bronze, style: StrokeStyle(lineWidth: 8, lineCap: .round)).rotationEffect(.degrees(-90))
                Text("\(Int(completionRatio * 100))%").font(.system(.title3, design: .serif).weight(.semibold)).foregroundStyle(LifePalette.cream)
            }.frame(width: 76, height: 76)
            VStack(alignment: .leading, spacing: 5) {
                Text(calendar.isDateInToday(selectedDay) ? "TODAY'S MOMENTUM" : selectedDay.formatted(.dateTime.weekday(.wide)).uppercased())
                    .font(.caption2.weight(.semibold)).tracking(1.6).foregroundStyle(LifePalette.bronze)
                Text("\(completedCount) of \(todaysHabits.count) habits complete")
                    .font(.system(size: 22, weight: .regular, design: .serif)).foregroundStyle(LifePalette.cream)
                Text(todaysHabits.isEmpty ? "Add a habit or choose another day." : "Every check-in is a vote for the life you're building.")
                    .font(.caption).foregroundStyle(LifePalette.muted)
            }
            Spacer(minLength: 0)
        }
        .padding(18).background(LifePalette.panel, in: RoundedRectangle(cornerRadius: 18))
    }

    private var habitList: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("YOUR ROUTINES").font(.caption2.weight(.semibold)).tracking(1.8).foregroundStyle(LifePalette.bronze)
                    Text("The little things, consistently").font(.system(size: 23, weight: .regular, design: .serif)).foregroundStyle(LifePalette.cream)
                }
                Spacer()
                Button {
                    editorHabit = nil
                    showingEditor = true
                } label: { Label("Add habit", systemImage: "plus").font(.subheadline.weight(.semibold)) }
                    .accessibilityIdentifier("habits.add")
            }
            if todaysHabits.isEmpty {
                Text("No habits scheduled for this day. Add a routine or select another day.")
                    .font(.subheadline).foregroundStyle(LifePalette.muted)
                    .padding(18).frame(maxWidth: .infinity, alignment: .leading)
                    .background(LifePalette.panel, in: RoundedRectangle(cornerRadius: 14))
            }
            ForEach(todaysHabits) { habit in
                habitRow(habit)
            }
            if !workspace.habits.filter({ $0.isActive }).isEmpty {
                Text("Select a different day above to review or update its check-ins.")
                    .font(.caption).foregroundStyle(LifePalette.muted).padding(.top, 3)
            }
        }
    }

    private func habitRow(_ habit: NativeHabit) -> some View {
        let done = workspace.isHabitComplete(habit, on: selectedDay)
        return HStack(spacing: 13) {
            Button { workspace.toggleHabit(habit, on: selectedDay) } label: {
                Image(systemName: done ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 27)).foregroundStyle(done ? LifePalette.bronze : LifePalette.muted)
            }
            .buttonStyle(.plain).accessibilityLabel(done ? "Mark \(habit.title) incomplete" : "Complete \(habit.title)")
            Image(systemName: habit.symbol).font(.title3).foregroundStyle(LifePalette.bronze).frame(width: 28)
            VStack(alignment: .leading, spacing: 4) {
                Text(habit.title).font(.headline).foregroundStyle(LifePalette.cream)
                Text("\(habit.scheduledWeekdays.count == 7 ? "Every day" : "Custom schedule") · \(workspace.habitStreak(habit)) day streak")
                    .font(.caption).foregroundStyle(LifePalette.muted)
            }
            Spacer(minLength: 4)
            Menu {
                Button {
                    editorHabit = habit
                    showingEditor = true
                } label: {
                    Label("Edit habit", systemImage: "pencil")
                }
                Button(role: .destructive) {
                    workspace.deleteHabit(habit)
                } label: {
                    Label("Delete habit", systemImage: "trash")
                }
            } label: { Image(systemName: "ellipsis").foregroundStyle(LifePalette.muted).padding(8) }
                .accessibilityLabel("Manage \(habit.title)")
        }
        .padding(15).background(LifePalette.panel, in: RoundedRectangle(cornerRadius: 13))
        .opacity(done ? 0.78 : 1)
    }

    private var historyCard: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text("CONSISTENCY, OVER TIME").font(.caption2.weight(.semibold)).tracking(1.6).foregroundStyle(LifePalette.bronze)
                Text("Your progress has a history.").font(.system(size: 21, weight: .regular, design: .serif)).foregroundStyle(LifePalette.cream)
                Text("Review weekly totals, completion history, and your strongest streaks.")
                    .font(.caption).foregroundStyle(LifePalette.muted)
            }
            Spacer()
            Button { showingHistory = true } label: {
                Image(systemName: "chart.bar.xaxis").font(.title2).foregroundStyle(LifePalette.bronze).padding(12)
                    .background(LifePalette.panelRaised, in: Circle())
            }.accessibilityLabel("View habit history")
        }
        .padding(18).background(LifePalette.panel, in: RoundedRectangle(cornerRadius: 16))
    }
}

private struct NativeHabitEditor: View {
    @Environment(\.dismiss) private var dismiss
    let habit: NativeHabit?
    let onSave: (String, String, Set<Int>) -> Void
    @State private var title: String
    @State private var symbol: String
    @State private var weekdays: Set<Int>
    private let dayNames = [(1,"S"),(2,"M"),(3,"T"),(4,"W"),(5,"T"),(6,"F"),(7,"S")]

    init(habit: NativeHabit?, onSave: @escaping (String, String, Set<Int>) -> Void) {
        self.habit = habit
        self.onSave = onSave
        _title = State(initialValue: habit?.title ?? "")
        _symbol = State(initialValue: habit?.symbol ?? "sparkles")
        _weekdays = State(initialValue: habit?.scheduledWeekdays ?? Set(1...7))
    }
    var body: some View {
        NavigationStack {
            Form {
                Section("Routine") {
                    TextField("Habit name", text: $title)
                    TextField("SF Symbol (e.g. figure.run)", text: $symbol)
                }
                Section("Repeat on") {
                    HStack(spacing: 6) {
                        ForEach(dayNames.indices, id: \.self) { index in
                            let day = dayNames[index].0
                            let label = dayNames[index].1
                            let selected = weekdays.contains(day)
                            Button {
                                if selected { weekdays.remove(day) } else { weekdays.insert(day) }
                            } label: {
                                Text(label).font(.caption.weight(.semibold))
                                    .frame(maxWidth: .infinity).padding(.vertical, 11)
                                    .background(selected ? LifePalette.bronze : LifePalette.panelRaised, in: Circle())
                                    .foregroundStyle(selected ? LifePalette.ink : LifePalette.cream)
                            }.buttonStyle(.plain)
                            .accessibilityLabel(["Sunday","Monday","Tuesday","Wednesday","Thursday","Friday","Saturday"][day-1])
                        }
                    }
                    Text("Choose the days this routine belongs in your week.")
                        .font(.caption).foregroundStyle(LifePalette.muted)
                }
            }
            .navigationTitle(habit == nil ? "New habit" : "Edit habit").navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { onSave(title, symbol, weekdays); dismiss() }
                        .disabled(title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || weekdays.isEmpty)
                }
            }
        }.presentationDetents([.medium, .large])
    }
}

private struct NativeHabitHistoryView: View {
    @EnvironmentObject private var workspace: NativeWorkspaceStore
    @Environment(\.dismiss) private var dismiss
    private let calendar = Calendar.current
    private var lastSevenDays: [Date] {
        (0..<7).reversed().compactMap { calendar.date(byAdding: .day, value: -$0, to: calendar.startOfDay(for: .now)) }
    }
    private var activeHabits: [NativeHabit] { workspace.habits.filter { $0.isActive } }
    private var last30DayCompletions: Int {
        lastThirtyDays.reduce(0) { total, date in
            total + activeHabits.filter { $0.scheduledWeekdays.contains(calendar.component(.weekday, from: date)) && workspace.isHabitComplete($0, on: date) }.count
        }
    }
    private var lastThirtyDays: [Date] {
        (0..<30).reversed().compactMap { calendar.date(byAdding: .day, value: -$0, to: calendar.startOfDay(for: .now)) }
    }
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    Text("YOUR LAST SEVEN DAYS").font(.caption.weight(.semibold)).tracking(1.8).foregroundStyle(LifePalette.bronze)
                    HStack(alignment: .bottom, spacing: 10) {
                        ForEach(lastSevenDays, id: \.self) { date in
                            let total = activeHabits.filter { $0.scheduledWeekdays.contains(calendar.component(.weekday, from: date)) }.count
                            let done = activeHabits.filter { workspace.isHabitComplete($0, on: date) }.count
                            VStack(spacing: 7) {
                                Text("\(done)/\(total)").font(.caption2.monospacedDigit()).foregroundStyle(LifePalette.muted)
                                GeometryReader { proxy in
                                    VStack {
                                        Spacer()
                                        RoundedRectangle(cornerRadius: 5).fill(LifePalette.bronze)
                                            .frame(height: proxy.size.height * (total == 0 ? 0 : CGFloat(done) / CGFloat(total)))
                                    }
                                }.frame(height: 100).background(LifePalette.panelRaised, in: RoundedRectangle(cornerRadius: 6))
                                Text(date.formatted(.dateTime.weekday(.narrow))).font(.caption2).foregroundStyle(LifePalette.muted)
                            }.frame(maxWidth: .infinity)
                        }
                    }
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("MONTHLY CHECK-INS").font(.caption2.weight(.semibold)).tracking(1.5).foregroundStyle(LifePalette.bronze)
                            Text("\(last30DayCompletions) completed routines in the last 30 days")
                                .font(.system(size: 20, weight: .regular, design: .serif)).foregroundStyle(LifePalette.cream)
                        }
                        Spacer()
                    }.padding(15).background(LifePalette.panel, in: RoundedRectangle(cornerRadius: 13))
                    Text("HABIT STREAKS").font(.caption.weight(.semibold)).tracking(1.8).foregroundStyle(LifePalette.bronze).padding(.top, 8)
                    ForEach(activeHabits) { habit in
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(habit.title).font(.headline).foregroundStyle(LifePalette.cream)
                                Text("Current streak: \(workspace.habitStreak(habit)) days")
                                    .font(.caption).foregroundStyle(LifePalette.muted)
                            }
                            Spacer()
                            VStack(alignment: .trailing, spacing: 4) {
                                Text("\(workspace.habitBestStreak(habit))").font(.system(size: 25, design: .serif)).foregroundStyle(LifePalette.bronze)
                                Text("BEST").font(.caption2.weight(.semibold)).foregroundStyle(LifePalette.muted)
                            }
                        }.padding(15).background(LifePalette.panel, in: RoundedRectangle(cornerRadius: 13))
                    }
                    if activeHabits.isEmpty {
                        Text("Add your first habit to start building a history.")
                            .foregroundStyle(LifePalette.muted)
                    }
                }.padding(22)
            }
            .background(LifePalette.canvas).navigationTitle("Habit history").navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .confirmationAction) { Button("Done") { dismiss() } } }
        }
    }
}

private struct NativePlannerView: View {
    @EnvironmentObject private var workspace: NativeWorkspaceStore
    @State private var month = Calendar.current.dateInterval(of: .month, for: .now)?.start ?? .now
    @State private var selectedDay = Calendar.current.startOfDay(for: .now)
    @State private var showEventEditor = false
    @State private var showRoutineEditor = false
    private let cal = Calendar.current
    private let weekdays = Calendar.current.veryShortStandaloneWeekdaySymbols
    private let columns = Array(repeating: GridItem(.flexible(), spacing: 6), count: 7)

    private var days: [Date?] {
        guard let interval = cal.dateInterval(of: .month, for: month),
              let range = cal.range(of: .day, in: .month, for: month) else { return [] }
        let offset = (cal.component(.weekday, from: interval.start) - cal.firstWeekday + 7) % 7
        let dates = range.compactMap { cal.date(byAdding: .day, value: $0 - 1, to: interval.start) }
        return Array(repeating: nil, count: offset) + dates.map { Optional($0) }
    }
    private var events: [NativeCalendarEntry] {
        workspace.calendarEntries.filter { cal.isDate($0.date, inSameDayAs: selectedDay) }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("MY LIFE OS  /  PLAN WITH INTENTION")
                        .font(.caption.weight(.semibold)).tracking(2).foregroundStyle(LifePalette.bronze)
                    Text("Make time for what matters.")
                        .font(.system(size: 36, weight: .regular, design: .serif)).foregroundStyle(LifePalette.cream)
                    Text("Your calendar, daily agenda, and routines in one place.")
                        .font(.subheadline).foregroundStyle(LifePalette.muted)
                }
                calendarCard
                NativeWeeklyMealPlannerView()
                agenda
                routines
            }
            .padding(26).frame(maxWidth: 1080, alignment: .leading)
            .frame(maxWidth: .infinity, alignment: .topLeading)
        }
        .background(LifePalette.canvas).navigationTitle("Planner")
        .accessibilityIdentifier("planner.scroll")
        .sheet(isPresented: $showEventEditor) {
            NativePlannerEventEditor(initialDate: selectedDay) { date, title, notes in
                workspace.addCalendarEntry(date: date, title: title, notes: notes)
                selectedDay = cal.startOfDay(for: date)
                month = cal.dateInterval(of: .month, for: date)?.start ?? date
            }
        }
        .sheet(isPresented: $showRoutineEditor) {
            NativePlannerRoutineEditor { time, title in workspace.addScheduleItem(time: time, title: title) }
        }
    }

    private var calendarCard: some View {
        VStack(alignment: .leading, spacing: 15) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("YOUR CALENDAR").font(.caption2.weight(.semibold)).tracking(1.8).foregroundStyle(LifePalette.bronze)
                    Text(month.formatted(.dateTime.month(.wide).year()))
                        .font(.system(size: 25, weight: .regular, design: .serif)).foregroundStyle(LifePalette.cream)
                }
                Spacer()
                Button { changeMonth(-1) } label: {
                    Image(systemName: "chevron.left").frame(width: 36, height: 36)
                        .background(LifePalette.panelRaised, in: Circle())
                }.accessibilityLabel("Previous month")
                Button { changeMonth(1) } label: {
                    Image(systemName: "chevron.right").frame(width: 36, height: 36)
                        .background(LifePalette.panelRaised, in: Circle())
                }.accessibilityLabel("Next month")
            }
            LazyVGrid(columns: columns, spacing: 8) {
                ForEach(Array(weekdays.enumerated()), id: \.offset) { _, day in
                    Text(day.uppercased()).font(.caption2.weight(.semibold))
                        .foregroundStyle(LifePalette.muted).frame(maxWidth: .infinity)
                }
                ForEach(Array(days.enumerated()), id: \.offset) { _, date in
                    if let date {
                        dayCell(date)
                    } else { Color.clear.frame(height: 88) }
                }
            }
        }
        .padding(20).background(LifePalette.panel, in: RoundedRectangle(cornerRadius: 18))
    }

    private func dayCell(_ date: Date) -> some View {
        let selected = cal.isDate(date, inSameDayAs: selectedDay)
        let today = cal.isDateInToday(date)
        let dayEvents = workspace.calendarEntries
            .filter { cal.isDate($0.date, inSameDayAs: date) }
            .sorted { $0.date < $1.date }
        return Button { selectedDay = cal.startOfDay(for: date) } label: {
            VStack(alignment: .leading, spacing: 4) {
                Text(date.formatted(.dateTime.day()))
                    .font(.subheadline.weight(selected || today ? .semibold : .regular))
                    .foregroundStyle(selected ? LifePalette.ink : LifePalette.cream)
                ForEach(Array(dayEvents.prefix(2))) { event in
                    Text(event.title)
                        .font(.system(size: 9, weight: .medium))
                        .lineLimit(1).truncationMode(.tail)
                        .foregroundStyle(selected ? LifePalette.ink : LifePalette.cream)
                        .padding(.horizontal, 4).padding(.vertical, 3)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(selected ? LifePalette.ink.opacity(0.12) : LifePalette.rose.opacity(0.22),
                                    in: RoundedRectangle(cornerRadius: 4))
                }
                if dayEvents.count > 2 {
                    Text("+\(dayEvents.count - 2) more")
                        .font(.system(size: 8, weight: .semibold))
                        .foregroundStyle(selected ? LifePalette.ink : LifePalette.bronze)
                        .lineLimit(1)
                }
                Spacer(minLength: 0)
            }
            .padding(5)
            .frame(maxWidth: .infinity, minHeight: 88, alignment: .topLeading)
            .background(selected ? LifePalette.bronze : (today ? LifePalette.panelRaised : .clear),
                        in: RoundedRectangle(cornerRadius: 10))
        }
        .buttonStyle(.plain)
        .accessibilityLabel("\(date.formatted(date: .complete, time: .omitted)), \(dayEvents.map(\.title).joined(separator: ", "))")
        .accessibilityAddTraits(selected ? .isSelected : [])
    }

    private var agenda: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("DAILY AGENDA").font(.caption2.weight(.semibold)).tracking(1.8).foregroundStyle(LifePalette.bronze)
                    Text(selectedDay.formatted(.dateTime.weekday(.wide).month(.wide).day()))
                        .font(.system(size: 23, weight: .regular, design: .serif)).foregroundStyle(LifePalette.cream)
                }
                Spacer()
                Button { showEventEditor = true } label: {
                    Label("Add event", systemImage: "plus").font(.subheadline.weight(.semibold))
                        .padding(.horizontal, 13).padding(.vertical, 10)
                        .background(LifePalette.panelRaised, in: Capsule())
                }.accessibilityIdentifier("planner.addEvent")
            }
            if events.isEmpty {
                HStack(spacing: 12) {
                    Image(systemName: "calendar.badge.plus").font(.title2).foregroundStyle(LifePalette.bronze)
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Nothing planned yet").font(.headline).foregroundStyle(LifePalette.cream)
                        Text("Add an event to give this day a little structure.")
                            .font(.subheadline).foregroundStyle(LifePalette.muted)
                    }
                    Spacer(minLength: 0)
                }
                .padding(18).frame(maxWidth: .infinity, alignment: .leading)
                .background(LifePalette.panel, in: RoundedRectangle(cornerRadius: 14))
            } else {
                ForEach(events) { event in
                    HStack(alignment: .top, spacing: 12) {
                        RoundedRectangle(cornerRadius: 2).fill(LifePalette.rose).frame(width: 3)
                        VStack(alignment: .leading, spacing: 5) {
                            Text(event.title).font(.headline).foregroundStyle(LifePalette.cream)
                            Text(event.date.formatted(date: .omitted, time: .shortened))
                                .font(.caption.weight(.medium)).foregroundStyle(LifePalette.bronze)
                            if !event.notes.isEmpty {
                                Text(event.notes).font(.subheadline).foregroundStyle(LifePalette.muted)
                            }
                        }
                        Spacer(minLength: 4)
                        Button(role: .destructive) {
                            if let index = workspace.calendarEntries.firstIndex(where: { $0.id == event.id }) {
                                workspace.deleteCalendarEntries(at: IndexSet(integer: index))
                            }
                        } label: { Image(systemName: "trash").foregroundStyle(LifePalette.muted).padding(8) }
                        .accessibilityLabel("Delete \(event.title)")
                    }
                    .padding(14).background(LifePalette.panel, in: RoundedRectangle(cornerRadius: 12))
                }
            }
        }.accessibilityIdentifier("planner.agenda")
    }

    private var routines: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("DAILY RHYTHM").font(.caption2.weight(.semibold)).tracking(1.8).foregroundStyle(LifePalette.bronze)
                    Text("Your regular schedule").font(.system(size: 23, weight: .regular, design: .serif))
                        .foregroundStyle(LifePalette.cream)
                }
                Spacer()
                Button { showRoutineEditor = true } label: { Label("Add routine", systemImage: "plus").font(.subheadline.weight(.semibold)) }
                    .accessibilityIdentifier("planner.addRoutine")
            }
            if workspace.schedule.isEmpty {
                Text("Add regular blocks like work, workouts, and quiet time.")
                    .font(.subheadline).foregroundStyle(LifePalette.muted).padding(16)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(LifePalette.panel, in: RoundedRectangle(cornerRadius: 12))
            } else {
                ForEach(workspace.schedule) { item in
                    HStack(spacing: 14) {
                        Text(item.time).font(.caption.weight(.semibold).monospacedDigit())
                            .foregroundStyle(LifePalette.bronze).frame(width: 88, alignment: .leading)
                        Text(item.title).font(.subheadline.weight(.medium)).foregroundStyle(LifePalette.cream)
                        Spacer()
                        Button(role: .destructive) {
                            if let index = workspace.schedule.firstIndex(where: { $0.id == item.id }) {
                                workspace.deleteScheduleItems(at: IndexSet(integer: index))
                            }
                        } label: { Image(systemName: "trash").foregroundStyle(LifePalette.muted) }
                        .accessibilityLabel("Delete \(item.title)")
                    }
                    .padding(14).background(LifePalette.panel, in: RoundedRectangle(cornerRadius: 12))
                }
            }
        }.accessibilityIdentifier("planner.schedule")
    }

    private func changeMonth(_ offset: Int) {
        guard let next = cal.date(byAdding: .month, value: offset, to: month),
              let first = cal.dateInterval(of: .month, for: next)?.start else { return }
        month = first
        if !cal.isDate(selectedDay, equalTo: first, toGranularity: .month) { selectedDay = first }
    }
}

private struct NativePlannerEventEditor: View {
    @Environment(\.dismiss) private var dismiss
    @State private var title = ""
    @State private var date: Date
    @State private var notes = ""
    let onSave: (Date, String, String) -> Void
    init(initialDate: Date, onSave: @escaping (Date, String, String) -> Void) {
        _date = State(initialValue: initialDate)
        self.onSave = onSave
    }
    var body: some View {
        NavigationStack {
            Form {
                Section("Event details") {
                    TextField("Event title", text: $title)
                    DatePicker("Date and time", selection: $date)
                    TextField("Notes (optional)", text: $notes, axis: .vertical).lineLimit(3...6)
                }
            }
            .navigationTitle("New event").navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { onSave(date, title, notes); dismiss() }
                        .disabled(title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }.presentationDetents([.medium, .large])
    }
}

private struct NativePlannerRoutineEditor: View {
    @Environment(\.dismiss) private var dismiss
    @State private var title = ""
    @State private var time = ""
    let onSave: (String, String) -> Void
    var body: some View {
        NavigationStack {
            Form {
                Section("Routine details") {
                    TextField("Time (e.g. 8:00 AM)", text: $time)
                    TextField("Activity", text: $title)
                }
            }
            .navigationTitle("Add routine").navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { onSave(time, title); dismiss() }
                        .disabled(title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ||
                                  time.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }.presentationDetents([.medium, .large])
    }
}


@MainActor
private final class FitnessHealthKitSync: ObservableObject {
    @Published var status = "Not connected"
    @Published var isSyncing = false
    @Published var lastSynced: Date? = UserDefaults.standard.object(forKey: "native.fitness.healthkit.lastSync") as? Date
    private let store = HKHealthStore()
    var isAvailable: Bool { HKHealthStore.isHealthDataAvailable() }

    func sync(existing: [FitnessRun], completion: @escaping ([FitnessRun]) -> Void) {
        guard isAvailable,
              let distance = HKObjectType.quantityType(forIdentifier: .distanceWalkingRunning),
              let energy = HKObjectType.quantityType(forIdentifier: .activeEnergyBurned),
              let heartRate = HKObjectType.quantityType(forIdentifier: .heartRate) else {
            status = "Health data is unavailable on this device."; return
        }
        isSyncing = true
        status = "Requesting Apple Health access…"
        store.requestAuthorization(toShare: [], read: [HKObjectType.workoutType(), distance, energy, heartRate]) { [weak self] success, error in
            Task { @MainActor in
                guard let self else { return }
                guard success else { self.isSyncing = false; self.status = error?.localizedDescription ?? "Access was not granted."; return }
                let predicate = NSCompoundPredicate(orPredicateWithSubpredicates: [
                    HKQuery.predicateForWorkouts(with: .running),
                    HKQuery.predicateForWorkouts(with: .walking)
                ])
                let query = HKSampleQuery(sampleType: .workoutType(), predicate: predicate, limit: HKObjectQueryNoLimit,
                    sortDescriptors: [NSSortDescriptor(key: HKSampleSortIdentifierStartDate, ascending: false)]) { _, samples, queryError in
                    Task { @MainActor in
                        defer { self.isSyncing = false }
                        guard let workouts = samples as? [HKWorkout], queryError == nil else {
                            self.status = queryError?.localizedDescription ?? "Could not read workouts."; return
                        }
                        var merged = existing
                        var added = 0
                        for workout in workouts {
                            let identifier = workout.uuid.uuidString
                            guard !merged.contains(where: { $0.healthKitWorkoutID == identifier }),
                                  let meters = workout.totalDistance?.doubleValue(for: .meter()), meters > 0 else { continue }
                            let miles = meters / 1609.344
                            let minutes = max(1, Int((workout.duration / 60).rounded()))
                            let source = workout.sourceRevision.source.name
                            let label = source.localizedCaseInsensitiveContains("Nike") ? "Nike Run Club" : source
                            let kcal = workout.totalEnergyBurned?.doubleValue(for: .kilocalorie()) ?? 0
                            merged.append(FitnessRun(date: workout.startDate, distance: miles, durationMinutes: minutes,
                                notes: "Apple Health · \(label)", healthKitWorkoutID: identifier, sourceName: label, activeEnergyKcal: kcal))
                            added += 1
                        }
                        completion(merged.sorted { $0.date > $1.date })
                        self.lastSynced = .now
                        UserDefaults.standard.set(Date.now, forKey: "native.fitness.healthkit.lastSync")
                        self.status = added == 0 ? "Up to date · no new workouts" : "Synced \(added) new workout(s)"
                    }
                }
                self.store.execute(query)
            }
        }
    }
}

private struct FitnessRun: Identifiable, Codable, Equatable {
    var id: UUID = UUID()
    var date: Date
    var distance: Double
    var durationMinutes: Int
    var notes: String
    var healthKitWorkoutID: String? = nil
    var sourceName: String = "Manual"
    var activeEnergyKcal: Double = 0
    var pace: Double { distance > 0 ? Double(durationMinutes) / distance : 0 }
    enum CodingKeys: String, CodingKey { case id, date, distance, durationMinutes, notes, healthKitWorkoutID, sourceName, activeEnergyKcal }
    init(id: UUID = UUID(), date: Date, distance: Double, durationMinutes: Int, notes: String, healthKitWorkoutID: String? = nil, sourceName: String = "Manual", activeEnergyKcal: Double = 0) {
        self.id = id; self.date = date; self.distance = distance; self.durationMinutes = durationMinutes; self.notes = notes
        self.healthKitWorkoutID = healthKitWorkoutID; self.sourceName = sourceName; self.activeEnergyKcal = activeEnergyKcal
    }
    init(from decoder: Decoder) throws {
        let values = try decoder.container(keyedBy: CodingKeys.self)
        id = try values.decodeIfPresent(UUID.self, forKey: .id) ?? UUID()
        date = try values.decode(Date.self, forKey: .date)
        distance = try values.decode(Double.self, forKey: .distance)
        durationMinutes = try values.decode(Int.self, forKey: .durationMinutes)
        notes = try values.decodeIfPresent(String.self, forKey: .notes) ?? ""
        healthKitWorkoutID = try values.decodeIfPresent(String.self, forKey: .healthKitWorkoutID)
        sourceName = try values.decodeIfPresent(String.self, forKey: .sourceName) ?? "Manual"
        activeEnergyKcal = try values.decodeIfPresent(Double.self, forKey: .activeEnergyKcal) ?? 0
    }
}

private struct FitnessPlanItem: Identifiable, Codable, Equatable {
    var id: UUID = UUID()
    var title: String
    var detail: String
    var date: Date
}

private struct NativeHealthFitnessView: View {
    @EnvironmentObject private var workspace: NativeWorkspaceStore
    @State private var runs: [FitnessRun] = NativeHealthFitnessView.load("native.fitness.runs.v1")
    @State private var plan: [FitnessPlanItem] = NativeHealthFitnessView.load("native.fitness.plan.v1")
    @State private var raceName = UserDefaults.standard.string(forKey: "native.fitness.raceName.v1") ?? ""
    @State private var raceDate = UserDefaults.standard.object(forKey: "native.fitness.raceDate.v1") as? Date ?? Calendar.current.date(byAdding: .month, value: 3, to: .now) ?? .now
    @State private var showingRunEditor = false
    @State private var showingPlanEditor = false
    @State private var showingRaceEditor = false
    @StateObject private var healthSync = FitnessHealthKitSync()

    private static func load<T: Decodable>(_ key: String) -> T where T: ExpressibleByArrayLiteral {
        guard let data = UserDefaults.standard.data(forKey: key),
              let value = try? JSONDecoder().decode(T.self, from: data) else { return [] }
        return value
    }
    private func persist<T: Encodable>(_ value: T, key: String) {
        guard let data = try? JSONEncoder().encode(value) else { return }
        UserDefaults.standard.set(data, forKey: key)
    }
    private var weeklyMiles: Double {
        let start = Calendar.current.date(byAdding: .day, value: -6, to: Calendar.current.startOfDay(for: .now)) ?? .now
        return runs.filter { $0.date >= start }.reduce(0) { $0 + $1.distance }
    }
    private var monthlyMiles: Double {
        runs.filter { Calendar.current.isDate($0.date, equalTo: .now, toGranularity: .month) }.reduce(0) { $0 + $1.distance }
    }
    private var averagePace: Double {
        let distance = runs.reduce(0) { $0 + $1.distance }
        return distance > 0 ? Double(runs.reduce(0) { $0 + $1.durationMinutes }) / distance : 0
    }
    private var daysToRace: Int { max(0, Calendar.current.dateComponents([.day], from: Calendar.current.startOfDay(for: .now), to: Calendar.current.startOfDay(for: raceDate)).day ?? 0) }
    private func paceText(_ pace: Double) -> String {
        guard pace.isFinite, pace > 0 else { return "—" }
        let minutes = Int(pace)
        let seconds = Int((pace - Double(minutes)) * 60)
        return "\(minutes):" + String(format: "%02d", seconds) + " /mi"
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                Text("MY LIFE OS  /  HEALTH & FITNESS").font(.caption.weight(.semibold)).tracking(2).foregroundStyle(LifePalette.bronze)
                Text("Strength in every step.").font(.system(size: 36, weight: .regular, design: .serif)).foregroundStyle(LifePalette.cream)
                Text("Your running, training and everyday wellness in one place.").font(.subheadline).foregroundStyle(LifePalette.muted)
                WorkoutVideoLibraryView()
                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                    fitnessMetric("THIS WEEK", value: String(format: "%.1f mi", weeklyMiles), symbol: "figure.run")
                    fitnessMetric("THIS MONTH", value: String(format: "%.1f mi", monthlyMiles), symbol: "calendar")
                    fitnessMetric("RUNS LOGGED", value: "\(runs.count)", symbol: "shoeprints.fill")
                    fitnessMetric("AVERAGE PACE", value: paceText(averagePace), symbol: "speedometer")
                }
                VStack(alignment: .leading, spacing: 13) {
                    HStack {
                        Label("WELLNESS TODAY", systemImage: "heart.text.square").font(.caption.weight(.semibold)).tracking(1.3).foregroundStyle(LifePalette.bronze)
                        Spacer()
                        Text(Date.now.formatted(date: .abbreviated, time: .omitted)).font(.caption).foregroundStyle(LifePalette.muted)
                    }
                    HStack {
                        Label("Water", systemImage: "drop.fill").foregroundStyle(LifePalette.cream)
                        Spacer()
                        Text("\(workspace.wellness.waterOunces) oz").foregroundStyle(LifePalette.cream)
                        Button("+8") { workspace.updateWellness(waterOunces: workspace.wellness.waterOunces + 8) }.buttonStyle(.bordered).tint(LifePalette.bronze)
                    }
                    ProgressView(value: min(1, Double(workspace.wellness.waterOunces) / 64)).tint(LifePalette.rose)
                    Text("Daily hydration guide: 64 oz (adjust to your needs).").font(.caption).foregroundStyle(LifePalette.muted)
                }.padding(18).background(LifePalette.panel, in: RoundedRectangle(cornerRadius: 16))
                HStack {
                    Text("RUNNING LOG").font(.caption.weight(.semibold)).tracking(1.5).foregroundStyle(LifePalette.bronze)
                    Spacer()
                    Button { showingRunEditor = true } label: { Label("Log a run", systemImage: "plus") }.font(.subheadline.weight(.semibold)).tint(LifePalette.bronze)
                }
                VStack(alignment: .leading, spacing: 10) {
                    HStack {
                        Label("APPLE HEALTH SYNC", systemImage: "heart.fill").font(.caption.weight(.semibold)).tracking(1.2).foregroundStyle(LifePalette.rose)
                        Spacer()
                        if healthSync.isSyncing { ProgressView().tint(LifePalette.rose) }
                    }
                    Text(healthSync.status).font(.subheadline).foregroundStyle(LifePalette.cream)
                    if let last = healthSync.lastSynced {
                        Text("Last synced \(last.formatted(date: .abbreviated, time: .shortened))").font(.caption).foregroundStyle(LifePalette.muted)
                    }
                    Button {
                        healthSync.sync(existing: runs) { updated in
                            runs = updated
                            persist(runs, key: "native.fitness.runs.v1")
                        }
                    } label: {
                        Label(healthSync.isSyncing ? "Syncing…" : "Connect & sync runs", systemImage: "arrow.triangle.2.circlepath").frame(maxWidth: .infinity)
                    }.buttonStyle(.borderedProminent).tint(LifePalette.rose).disabled(healthSync.isSyncing || !healthSync.isAvailable)
                    Text("Read-only access. My Life OS never writes workouts to Apple Health.").font(.caption2).foregroundStyle(LifePalette.muted)
                }.padding(16).background(LifePalette.panel, in: RoundedRectangle(cornerRadius: 15))
                if runs.count > 1 {
                    VStack(alignment: .leading, spacing: 12) {
                        Label("PACE TREND", systemImage: "chart.line.uptrend.xyaxis").font(.caption.weight(.semibold)).tracking(1.4).foregroundStyle(LifePalette.bronze)
                        Chart(runs.sorted { $0.date < $1.date }.suffix(12)) { run in
                            LineMark(x: .value("Date", run.date), y: .value("Pace", run.pace)).foregroundStyle(LifePalette.rose.gradient).interpolationMethod(.catmullRom)
                            PointMark(x: .value("Date", run.date), y: .value("Pace", run.pace)).foregroundStyle(LifePalette.bronze)
                        }.chartYScale(domain: .automatic(includesZero: false)).frame(height: 170)
                    }.padding(16).background(LifePalette.panel, in: RoundedRectangle(cornerRadius: 15))
                }
                if runs.isEmpty {
                    emptyFitnessCard("Your running story starts here.", detail: "Log a run to build your mileage history and track your pace.")
                } else {
                    ForEach(runs.sorted { $0.date > $1.date }) { run in
                        VStack(alignment: .leading, spacing: 8) {
                            HStack {
                                Text(run.date.formatted(date: .abbreviated, time: .omitted)).font(.caption).foregroundStyle(LifePalette.bronze)
                                Spacer()
                                Menu {
                                    Button("Delete run", role: .destructive) {
                                        runs.removeAll { $0.id == run.id }
                                        persist(runs, key: "native.fitness.runs.v1")
                                    }
                                } label: { Image(systemName: "ellipsis").foregroundStyle(LifePalette.muted) }
                            }
                            HStack(alignment: .firstTextBaseline) {
                                Text(String(format: "%.2f mi", run.distance)).font(.system(size: 25, weight: .medium, design: .serif)).foregroundStyle(LifePalette.cream)
                                Spacer()
                                Text(paceText(run.pace)).font(.subheadline).foregroundStyle(LifePalette.muted)
                                Text("\(run.durationMinutes) min").font(.subheadline).foregroundStyle(LifePalette.cream)
                            }
                            HStack(spacing: 6) {
                                Text(run.sourceName).font(.caption2.weight(.semibold)).foregroundStyle(run.sourceName.localizedCaseInsensitiveContains("Nike") ? LifePalette.rose : LifePalette.muted)
                                if run.activeEnergyKcal > 0 { Text("· \(Int(run.activeEnergyKcal.rounded())) kcal").font(.caption2).foregroundStyle(LifePalette.muted) }
                            }
                            if !run.notes.isEmpty { Text(run.notes).font(.caption).foregroundStyle(LifePalette.muted) }
                        }.padding(16).background(LifePalette.panel, in: RoundedRectangle(cornerRadius: 14))
                    }
                }
                HStack {
                    Text("TRAINING PLAN").font(.caption.weight(.semibold)).tracking(1.5).foregroundStyle(LifePalette.bronze)
                    Spacer()
                    Button { showingPlanEditor = true } label: { Label("Add session", systemImage: "plus") }.font(.subheadline.weight(.semibold)).tint(LifePalette.bronze)
                }
                if plan.isEmpty {
                    emptyFitnessCard("Make your next run intentional.", detail: "Add training sessions with a date and workout focus.")
                } else {
                    ForEach(plan.sorted { $0.date < $1.date }) { item in
                        HStack(spacing: 12) {
                            VStack(spacing: 2) {
                                Text(item.date.formatted(.dateTime.month(.abbreviated))).font(.caption2.weight(.semibold)).foregroundStyle(LifePalette.bronze)
                                Text(item.date.formatted(.dateTime.day())).font(.title3.weight(.semibold)).foregroundStyle(LifePalette.cream)
                            }.frame(width: 42)
                            VStack(alignment: .leading, spacing: 3) {
                                Text(item.title).font(.subheadline.weight(.semibold)).foregroundStyle(LifePalette.cream)
                                Text(item.detail).font(.caption).foregroundStyle(LifePalette.muted)
                            }
                            Spacer()
                            Button(role: .destructive) {
                                plan.removeAll { $0.id == item.id }
                                persist(plan, key: "native.fitness.plan.v1")
                            } label: { Image(systemName: "trash") }.tint(LifePalette.muted)
                        }.padding(14).background(LifePalette.panel, in: RoundedRectangle(cornerRadius: 14))
                    }
                }
                VStack(alignment: .leading, spacing: 10) {
                    HStack {
                        Label("RACE COUNTDOWN", systemImage: "flag.checkered").font(.caption.weight(.semibold)).tracking(1.3).foregroundStyle(LifePalette.bronze)
                        Spacer()
                        Button("Edit") { showingRaceEditor = true }.font(.subheadline.weight(.semibold)).tint(LifePalette.bronze)
                    }
                    Text(raceName.isEmpty ? "Your next finish line" : raceName).font(.system(size: 23, design: .serif)).foregroundStyle(LifePalette.cream)
                    HStack(alignment: .firstTextBaseline, spacing: 8) {
                        Text("\(daysToRace)").font(.system(size: 38, weight: .medium, design: .serif)).foregroundStyle(LifePalette.cream)
                        Text("days to go · \(raceDate.formatted(date: .long, time: .omitted))").font(.caption).foregroundStyle(LifePalette.muted)
                    }
                }.padding(18).background(LifePalette.panel, in: RoundedRectangle(cornerRadius: 16))
            }.padding(26).frame(maxWidth: 1050, alignment: .leading).frame(maxWidth: .infinity, alignment: .topLeading)
        }
        .background(LifePalette.canvas)
        .navigationTitle("Health & Fitness")
        .accessibilityIdentifier("fitness.dashboard")
        .sheet(isPresented: $showingRunEditor) {
            FitnessRunEditor { run in
                runs.append(run)
                persist(runs, key: "native.fitness.runs.v1")
            }
        }
        .sheet(isPresented: $showingPlanEditor) {
            FitnessPlanEditor { item in
                plan.append(item)
                persist(plan, key: "native.fitness.plan.v1")
            }
        }
        .sheet(isPresented: $showingRaceEditor) {
            FitnessRaceEditor(name: raceName, date: raceDate) { name, date in
                raceName = name
                raceDate = date
                UserDefaults.standard.set(name, forKey: "native.fitness.raceName.v1")
                UserDefaults.standard.set(date, forKey: "native.fitness.raceDate.v1")
            }
        }
    }

    private func fitnessMetric(_ title: String, value: String, symbol: String) -> some View {
        VStack(alignment: .leading, spacing: 9) {
            Image(systemName: symbol).foregroundStyle(LifePalette.bronze)
            Text(title).font(.caption2.weight(.semibold)).tracking(1).foregroundStyle(LifePalette.muted)
            Text(value).font(.system(size: 25, weight: .medium, design: .serif)).foregroundStyle(LifePalette.cream)
        }.frame(maxWidth: .infinity, minHeight: 92, alignment: .leading).padding(16).background(LifePalette.panel, in: RoundedRectangle(cornerRadius: 15))
    }
    private func emptyFitnessCard(_ title: String, detail: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title).font(.system(size: 20, design: .serif)).foregroundStyle(LifePalette.cream)
            Text(detail).font(.subheadline).foregroundStyle(LifePalette.muted)
        }.frame(maxWidth: .infinity, alignment: .leading).padding(18).background(LifePalette.panel, in: RoundedRectangle(cornerRadius: 15))
    }
}

private struct FitnessRunEditor: View {
    @Environment(\.dismiss) private var dismiss
    @State private var date = Date.now
    @State private var distance = ""
    @State private var duration = ""
    @State private var notes = ""
    let onSave: (FitnessRun) -> Void
    var body: some View {
        NavigationStack {
            Form {
                DatePicker("Run date", selection: $date, displayedComponents: .date)
                TextField("Distance (miles)", text: $distance).keyboardType(.decimalPad)
                TextField("Duration (minutes)", text: $duration).keyboardType(.numberPad)
                TextField("Notes", text: $notes, axis: .vertical)
            }.navigationTitle("Log a run").toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        guard let miles = Double(distance), miles > 0, miles.isFinite,
                              let minutes = Int(duration), minutes > 0 else { return }
                        onSave(FitnessRun(date: date, distance: miles, durationMinutes: minutes, notes: notes.trimmingCharacters(in: .whitespacesAndNewlines)))
                        dismiss()
                    }.disabled((Double(distance) ?? 0) <= 0 || (Int(duration) ?? 0) <= 0)
                }
            }
        }.preferredColorScheme(.dark)
    }
}

private struct FitnessPlanEditor: View {
    @Environment(\.dismiss) private var dismiss
    @State private var date = Date.now
    @State private var title = ""
    @State private var detail = ""
    let onSave: (FitnessPlanItem) -> Void
    var body: some View {
        NavigationStack {
            Form {
                DatePicker("Session date", selection: $date, displayedComponents: .date)
                TextField("Workout (e.g. Easy 3 miles)", text: $title)
                TextField("Details", text: $detail)
            }.navigationTitle("Training session").toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        let clean = title.trimmingCharacters(in: .whitespacesAndNewlines)
                        guard !clean.isEmpty else { return }
                        onSave(FitnessPlanItem(title: clean, detail: detail.trimmingCharacters(in: .whitespacesAndNewlines), date: date))
                        dismiss()
                    }.disabled(title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }.preferredColorScheme(.dark)
    }
}

private struct FitnessRaceEditor: View {
    @Environment(\.dismiss) private var dismiss
    @State var name: String
    @State var date: Date
    let onSave: (String, Date) -> Void
    var body: some View {
        NavigationStack {
            Form {
                TextField("Race name", text: $name)
                DatePicker("Race date", selection: $date, displayedComponents: .date)
            }.navigationTitle("Race countdown").toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) { Button("Save") { onSave(name.trimmingCharacters(in: .whitespacesAndNewlines), date); dismiss() } }
            }
        }.preferredColorScheme(.dark)
    }
}


private struct NativeTripEditor: View {
    @Environment(\.dismiss) private var dismiss
    @State private var destination = ""
    @State private var start = Date.now
    @State private var end = Calendar.current.date(byAdding: .day, value: 3, to: .now) ?? .now
    @State private var notes = ""
    let onSave: (NativeTrip) -> Void

    var body: some View {
        NavigationStack {
            Form {
                TextField("Destination", text: $destination)
                DatePicker("Departure", selection: $start, displayedComponents: .date)
                DatePicker("Return", selection: $end, in: start..., displayedComponents: .date)
                TextField("Itinerary notes", text: $notes, axis: .vertical).lineLimit(3...6)
            }
            .navigationTitle("Plan a trip")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        let cleanDestination = destination.trimmingCharacters(in: .whitespacesAndNewlines)
                        let cleanNotes = notes.trimmingCharacters(in: .whitespacesAndNewlines)
                        onSave(NativeTrip(destination: cleanDestination, startDate: start, endDate: end, notes: cleanNotes))
                        dismiss()
                    }
                    .disabled(destination.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || end < start)
                }
            }
        }
        .preferredColorScheme(.dark)
    }
}
