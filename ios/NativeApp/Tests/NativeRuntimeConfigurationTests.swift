import XCTest
@testable import MyLifeOSNativeApp

@MainActor
final class NativeRuntimeConfigurationTests: XCTestCase {
    func testDevelopmentShellHasNoBackendConnectionConfigured() {
        XCTAssertNil(NativeRuntimeConfiguration.supabaseURL)
        XCTAssertNil(NativeRuntimeConfiguration.supabasePublishableKey)
        XCTAssertFalse(NativeRuntimeConfiguration.canAccessBackend)
    }

    func testTasksAndNotesPersistLocally() {
        let suite = "native-dev-tests-\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suite)!
        defer { defaults.removePersistentDomain(forName: suite) }

        let workspace = NativeWorkspaceStore(defaults: defaults)
        workspace.addTask("Plan sprint")
        workspace.addNote("Offline test note")

        let restored = NativeWorkspaceStore(defaults: defaults)
        XCTAssertEqual(restored.tasks.map(\.title), ["Plan sprint"])
        XCTAssertEqual(restored.notes.map(\.text), ["Offline test note"])
    }
}
