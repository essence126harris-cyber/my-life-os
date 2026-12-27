import XCTest
@testable import MyLifeOSNativeApp

final class NativeWorkspaceAccountNamespaceTests: XCTestCase {
    func testDeviceLocalNamespacePreservesExistingDevelopmentKeys() throws {
        let namespace = NativeWorkspaceAccountNamespace.deviceLocal
        XCTAssertEqual(try namespace.storageKey(for: "native-dev.tasks.v1"), "native-dev.tasks.v1")
        XCTAssertEqual(try namespace.storageKey(for: "native-dev.notes.v1"), "native-dev.notes.v1")
    }

    func testDifferentAuthenticatedSubjectsReceiveDifferentStorageKeys() throws {
        let first = NativeWorkspaceAccountNamespace.account(subject: "user-001")
        let second = NativeWorkspaceAccountNamespace.account(subject: "user-002")
        XCTAssertEqual(try first.storageKey(for: "workspace.tasks.v1"), "workspace.tasks.v1.account.user-001")
        XCTAssertNotEqual(
            try first.storageKey(for: "workspace.tasks.v1"),
            try second.storageKey(for: "workspace.tasks.v1")
        )
    }

    func testEmailLikeOrUnsafeSubjectIsRejectedRatherThanUsedAsStorageIdentity() {
        XCTAssertThrowsError(
            try NativeWorkspaceAccountNamespace.account(subject: "person@example.com")
                .storageKey(for: "workspace.tasks.v1")
        ) { error in
            XCTAssertEqual(error as? NativeWorkspaceAccountNamespace.NamespaceError, .unsafeSubject)
        }
    }

    func testEmptySubjectIsRejected() {
        XCTAssertThrowsError(
            try NativeWorkspaceAccountNamespace.account(subject: "  ")
                .storageKey(for: "workspace.tasks.v1")
        ) { error in
            XCTAssertEqual(error as? NativeWorkspaceAccountNamespace.NamespaceError, .emptySubject)
        }
    }

    func testLegacyDeviceLocalDataIsNeverAutomaticallyAdoptedByAnAccount() {
        XCTAssertFalse(NativeWorkspaceAccountNamespace.deviceLocal.mayAdoptLegacyDeviceLocalData)
        XCTAssertFalse(NativeWorkspaceAccountNamespace.account(subject: "user-001").mayAdoptLegacyDeviceLocalData)
    }
}

@MainActor
final class NativeWorkspaceStoreNamespaceTests: XCTestCase {
    private func makeDefaults() -> (UserDefaults, String) {
        let suite = "MyLifeOS-NamespaceTests-\\(UUID().uuidString)"
        return (UserDefaults(suiteName: suite)!, suite)
    }

    func testDeviceLocalStoreContinuesReadingExistingDevelopmentRecords() {
        let (defaults, suite) = makeDefaults()
        defer { defaults.removePersistentDomain(forName: suite) }
        let existing = [NativeTask(title: "Keep my existing task")]
        defaults.set(try! JSONEncoder().encode(existing), forKey: "native-dev.tasks.v1")

        let store = NativeWorkspaceStore(defaults: defaults)

        XCTAssertEqual(store.tasks, existing)
    }

    func testAccountStoresAreIsolatedAndDoNotAdoptLegacyRecords() {
        let (defaults, suite) = makeDefaults()
        defer { defaults.removePersistentDomain(forName: suite) }
        defaults.set(try! JSONEncoder().encode([NativeTask(title: "Legacy local task")]), forKey: "native-dev.tasks.v1")

        let first = NativeWorkspaceStore(defaults: defaults, namespace: .account(subject: "user-001"))
        let second = NativeWorkspaceStore(defaults: defaults, namespace: .account(subject: "user-002"))
        first.addTask("Account one task")

        XCTAssertTrue(first.tasks.contains(where: { $0.title == "Account one task" }))
        XCTAssertTrue(second.tasks.isEmpty)
        XCTAssertFalse(first.tasks.contains(where: { $0.title == "Legacy local task" }))
        XCTAssertEqual(
            try? JSONDecoder().decode([NativeTask].self, from: defaults.data(forKey: "native-dev.tasks.v1") ?? Data()),
            [NativeTask(title: "Legacy local task")]
        )
    }

    func testInvalidAccountSubjectCannotFallBackToDeviceLocalStorage() {
        let (defaults, suite) = makeDefaults()
        defer { defaults.removePersistentDomain(forName: suite) }
        defaults.set(try! JSONEncoder().encode([NativeTask(title: "Private legacy task")]), forKey: "native-dev.tasks.v1")

        let store = NativeWorkspaceStore(defaults: defaults, namespace: .account(subject: "user@example.com"))
        store.addTask("Must not be persisted")

        XCTAssertTrue(store.tasks.isEmpty)
        XCTAssertEqual(
            try? JSONDecoder().decode([NativeTask].self, from: defaults.data(forKey: "native-dev.tasks.v1") ?? Data()),
            [NativeTask(title: "Private legacy task")]
        )
    }
}
