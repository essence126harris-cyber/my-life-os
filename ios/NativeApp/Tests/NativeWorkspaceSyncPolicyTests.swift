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


    func testSnapshotRoundTripsAllNativeIPadSections() throws {
        let snapshot = NativeWorkspaceSnapshot(
            tasks: [NativeTask(title: "Task")],
            notes: [NativeNote(text: "Note")],
            schedule: [NativeScheduleItem(time: "08:00", title: "Work")],
            calendarEntries: [NativeCalendarEntry(date: Date(timeIntervalSince1970: 1_800_000_000), title: "Appointment")],
            bills: [NativeBill(title: "Electric", amount: 75, dueDate: Date(timeIntervalSince1970: 1_800_000_000))],
            savings: NativeSavingsRecord(goalName: "Emergency fund", targetAmount: 5000, savedAmount: 200, weeklyContribution: 50),
            wellness: NativeWellnessRecord(day: "2026-12-27", waterOunces: 64, runningMiles: 3),
            completedHabitIDs: ["water", "movement"],
            habitDay: "2026-12-27"
        )
        let data = try JSONEncoder().encode(snapshot)
        let decoded = try JSONDecoder().decode(NativeWorkspaceSnapshot.self, from: data)
        XCTAssertEqual(decoded, snapshot)
    }

    func testUnknownLegacyFieldsSurviveCloudSnapshotDecodeAndEncode() throws {
        let source = #"{"schemaVersion":1,"tasks":[],"notes":[],"legacyRecipes":[{"name":"Pasta"}],"futureModule":{"enabled":true}}"#.data(using: .utf8)!
        let decoded = try JSONDecoder().decode(NativeWorkspaceSnapshot.self, from: source)
        let reencoded = try JSONEncoder().encode(decoded)
        let object = try XCTUnwrap(JSONSerialization.jsonObject(with: reencoded) as? [String: Any])
        XCTAssertNotNil(object["legacyRecipes"])
        XCTAssertNotNil(object["futureModule"])
    }

    func testLegacyCloudSnapshotDecodesWithoutLosingCompatibility() throws {
        let legacy = #"{"schemaVersion":1,"tasks":[],"notes":[]}"#.data(using: .utf8)!
        let decoded = try JSONDecoder().decode(NativeWorkspaceSnapshot.self, from: legacy)
        XCTAssertEqual(decoded.schemaVersion, 1)
        XCTAssertTrue(decoded.schedule.isEmpty)
        XCTAssertTrue(decoded.calendarEntries.isEmpty)
        XCTAssertTrue(decoded.bills.isEmpty)
        XCTAssertEqual(decoded.savings.savedAmount, 0)
        XCTAssertTrue(decoded.completedHabitIDs.isEmpty)
    }

    func testFirstSyncTreatsScheduleAndBillsAsLocalContent() {
        let snapshot = NativeWorkspaceSnapshot(
            schedule: [NativeScheduleItem(time: "09:00", title: "Focus")],
            bills: [NativeBill(title: "Rent", amount: 700, dueDate: .now)]
        )
        let decision = NativeWorkspaceSyncPolicy.decide(
            isAuthenticated: true, local: snapshot, localRevision: nil,
            hasPendingLocalChanges: true, remote: remoteRevision()
        )
        XCTAssertEqual(decision, .reviewFirstSync(local: snapshot, remote: remote, remoteRevision: 3))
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

    func testEmptyStoreWithDefaultZeroWellnessDoesNotCountAsLocalContent() {
        let emptyStoreSnapshot = NativeWorkspaceSnapshot(
            wellness: NativeWellnessRecord(day: "2026-12-27", waterOunces: 0, runningMiles: 0)
        )
        let noRemoteDecision = NativeWorkspaceSyncPolicy.decide(
            isAuthenticated: true, local: emptyStoreSnapshot, localRevision: nil,
            hasPendingLocalChanges: false, remote: nil
        )
        XCTAssertEqual(noRemoteDecision, .noRemoteWorkspace)

        let remoteDecision = NativeWorkspaceSyncPolicy.decide(
            isAuthenticated: true, local: emptyStoreSnapshot, localRevision: nil,
            hasPendingLocalChanges: false, remote: remoteRevision(3)
        )
        XCTAssertEqual(remoteDecision, .restoreRemote(snapshot: remote, revision: 3))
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
