import XCTest
@testable import MyLifeOSNativeApp

final class NativeWorkspaceSyncPolicyTests: XCTestCase {
    private let local = NativeWorkspaceSnapshot(
        tasks: [NativeTask(title: "Local task")],
        notes: [NativeNote(text: "Local note")]
    )
    private let remote = NativeWorkspaceSnapshot(
        tasks: [NativeTask(title: "Cloud task")],
        notes: [NativeNote(text: "Cloud note")]
    )

    private func remoteRevision(_ revision: Int = 3) -> NativeWorkspaceRevision {
        NativeWorkspaceRevision(revision: revision, updatedAt: Date(timeIntervalSince1970: 1_700_000_000), snapshot: remote)
    }

    func testSignedOutNeverStartsSync() {
        let decision = NativeWorkspaceSyncPolicy.decide(
            isAuthenticated: false, local: local, localRevision: nil,
            hasPendingLocalChanges: true, remote: remoteRevision()
        )
        XCTAssertEqual(decision, .signInRequired)
    }

    func testEmptyLocalWorkspaceDoesNotCreateCloudRowAutomatically() {
        let decision = NativeWorkspaceSyncPolicy.decide(
            isAuthenticated: true, local: NativeWorkspaceSnapshot(), localRevision: nil,
            hasPendingLocalChanges: false, remote: nil
        )
        XCTAssertEqual(decision, .noRemoteWorkspace)
    }

    func testExistingLocalDataRequiresReviewBeforeFirstSync() {
        let decision = NativeWorkspaceSyncPolicy.decide(
            isAuthenticated: true, local: local, localRevision: nil,
            hasPendingLocalChanges: true, remote: remoteRevision()
        )
        XCTAssertEqual(decision, .reviewFirstSync(local: local, remote: remote, remoteRevision: 3))
    }

    func testEmptyLocalWorkspaceCanRestoreExistingCloudWorkspace() {
        let decision = NativeWorkspaceSyncPolicy.decide(
            isAuthenticated: true, local: NativeWorkspaceSnapshot(), localRevision: nil,
            hasPendingLocalChanges: false, remote: remoteRevision()
        )
        XCTAssertEqual(decision, .restoreRemote(snapshot: remote, revision: 3))
    }

    func testLocalDataWithoutCloudRowOffersUploadAtRevisionZero() {
        let decision = NativeWorkspaceSyncPolicy.decide(
            isAuthenticated: true, local: local, localRevision: nil,
            hasPendingLocalChanges: true, remote: nil
        )
        XCTAssertEqual(decision, .offerLocalUpload(snapshot: local, expectedRevision: 0))
    }

    func testMatchingRevisionWithNoPendingChangesIsNoOp() {
        let decision = NativeWorkspaceSyncPolicy.decide(
            isAuthenticated: true, local: local, localRevision: 3,
            hasPendingLocalChanges: false, remote: remoteRevision(3)
        )
        XCTAssertEqual(decision, .noChanges)
    }

    func testMatchingRevisionWithLocalChangesOffersCompareAndSwapUpload() {
        let decision = NativeWorkspaceSyncPolicy.decide(
            isAuthenticated: true, local: local, localRevision: 3,
            hasPendingLocalChanges: true, remote: remoteRevision(3)
        )
        XCTAssertEqual(decision, .offerLocalUpload(snapshot: local, expectedRevision: 3))
    }

    func testRemoteAdvanceWinsOnlyWhenThereAreNoPendingLocalChanges() {
        let decision = NativeWorkspaceSyncPolicy.decide(
            isAuthenticated: true, local: local, localRevision: 2,
            hasPendingLocalChanges: false, remote: remoteRevision(3)
        )
        XCTAssertEqual(decision, .restoreRemote(snapshot: remote, revision: 3))
    }

    func testDivergentRevisionsWithPendingLocalChangesRequireConflictResolution() {
        let decision = NativeWorkspaceSyncPolicy.decide(
            isAuthenticated: true, local: local, localRevision: 2,
            hasPendingLocalChanges: true, remote: remoteRevision(3)
        )
        XCTAssertEqual(
            decision,
            .resolveConflict(local: local, remote: remote, localRevision: 2, remoteRevision: 3)
        )
    }
}
