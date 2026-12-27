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
