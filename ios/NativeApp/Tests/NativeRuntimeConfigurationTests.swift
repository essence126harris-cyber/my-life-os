import XCTest
@testable import MyLifeOSNativeApp

@MainActor
final class NativeRuntimeConfigurationTests: XCTestCase {
    func testRuntimeConfigurationRejectsUnexpandedBuildSettingPlaceholders() {
        XCTAssertNil(NativeRuntimeConfiguration.validatedProjectURL("$(SUPABASE_URL)"))
        XCTAssertNil(NativeRuntimeConfiguration.validatedPublishableKey("$(SUPABASE_PUBLISHABLE_KEY)"))
    }

    func testRuntimeConfigurationAcceptsValidSupabaseSettings() {
        XCTAssertEqual(
            NativeRuntimeConfiguration.validatedProjectURL("https://example.supabase.co")?.absoluteString,
            "https://example.supabase.co"
        )
        XCTAssertEqual(
            NativeRuntimeConfiguration.validatedPublishableKey("sb_publishable_test-key"),
            "sb_publishable_test-key"
        )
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
