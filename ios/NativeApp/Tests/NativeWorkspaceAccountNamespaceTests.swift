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
        let suite = "MyLifeOS-NamespaceTests-\(UUID().uuidString)"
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
        let preserved = try? JSONDecoder().decode([NativeTask].self, from: defaults.data(forKey: "native-dev.tasks.v1") ?? Data())
        XCTAssertEqual(preserved?.map(\.title), ["Legacy local task"])
    }

    func testDailyHabitCheckInsPersistAndRemainAccountScoped() {
        let suite = "MyLifeOS-HabitTests-\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suite)!
        defer { defaults.removePersistentDomain(forName: suite) }

        let first = NativeWorkspaceStore(defaults: defaults, namespace: .account(subject: "habit-user-1"))
        first.toggleHabit("water")
        XCTAssertTrue(first.completedHabitIDs.contains("water"))

        let restored = NativeWorkspaceStore(defaults: defaults, namespace: .account(subject: "habit-user-1"))
        let other = NativeWorkspaceStore(defaults: defaults, namespace: .account(subject: "habit-user-2"))
        XCTAssertTrue(restored.completedHabitIDs.contains("water"))
        XCTAssertFalse(other.completedHabitIDs.contains("water"))

        restored.toggleHabit("water")
        let cleared = NativeWorkspaceStore(defaults: defaults, namespace: .account(subject: "habit-user-1"))
        XCTAssertFalse(cleared.completedHabitIDs.contains("water"))
    }


    func testTasksPersistAcrossStoreRecreationAndCanBeCompletedAndDeleted() {
        let (defaults, suite) = makeDefaults()
        defer { defaults.removePersistentDomain(forName: suite) }

        let first = NativeWorkspaceStore(defaults: defaults)
        first.addTask("Plan the week")
        guard let task = first.tasks.first else {
            XCTFail("Expected newly added task")
            return
        }

        let restored = NativeWorkspaceStore(defaults: defaults)
        XCTAssertEqual(restored.tasks, first.tasks)
        restored.toggleTask(task)

        let completed = NativeWorkspaceStore(defaults: defaults)
        XCTAssertEqual(completed.tasks.first?.isComplete, true)
        completed.deleteTasks(at: IndexSet(integer: 0))

        let afterDelete = NativeWorkspaceStore(defaults: defaults)
        XCTAssertTrue(afterDelete.tasks.isEmpty)
    }

    func testNotesPersistAcrossStoreRecreationAndCanBeDeleted() {
        let (defaults, suite) = makeDefaults()
        defer { defaults.removePersistentDomain(forName: suite) }

        let first = NativeWorkspaceStore(defaults: defaults)
        first.addNote("Remember the appointment")
        XCTAssertEqual(first.notes.first?.text, "Remember the appointment")

        let restored = NativeWorkspaceStore(defaults: defaults)
        XCTAssertEqual(restored.notes, first.notes)
        restored.deleteNotes(at: IndexSet(integer: 0))

        let afterDelete = NativeWorkspaceStore(defaults: defaults)
        XCTAssertTrue(afterDelete.notes.isEmpty)
    }

    func testTaskAndNoteInputsIgnoreWhitespaceOnlyValues() {
        let (defaults, suite) = makeDefaults()
        defer { defaults.removePersistentDomain(forName: suite) }

        let store = NativeWorkspaceStore(defaults: defaults)
        store.addTask("  \n ")
        store.addNote(" \t ")

        XCTAssertTrue(store.tasks.isEmpty)
        XCTAssertTrue(store.notes.isEmpty)
    }


    func testScheduleCalendarBillsSavingsAndWellnessPersistLocally() {
        let (defaults, suite) = makeDefaults()
        defer { defaults.removePersistentDomain(forName: suite) }
        let store = NativeWorkspaceStore(defaults: defaults)
        let eventDate = Date(timeIntervalSince1970: 1_800_000_000)
        store.addScheduleItem(time: "08:00", title: "Focus time")
        store.addCalendarEntry(date: eventDate, title: "Appointment", notes: "Bring documents")
        store.addBill(title: "Electric", amount: Decimal(85), dueDate: eventDate)
        store.updateSavings(NativeSavingsRecord(goalName: "Emergency fund", targetAmount: 5000, savedAmount: 250, weeklyContribution: 50))
        store.updateWellness(waterOunces: 64, runningMiles: 3.5)

        let restored = NativeWorkspaceStore(defaults: defaults)
        XCTAssertEqual(restored.schedule.first?.title, "Focus time")
        XCTAssertEqual(restored.calendarEntries.first?.notes, "Bring documents")
        XCTAssertEqual(restored.bills.first?.amount, Decimal(85))
        XCTAssertEqual(restored.savings.savedAmount, Decimal(250))
        XCTAssertEqual(restored.wellness.waterOunces, 64)
        XCTAssertEqual(restored.wellness.runningMiles, 3.5)
    }

    func testFinancialAndCalendarRecordsAreAccountScoped() {
        let (defaults, suite) = makeDefaults()
        defer { defaults.removePersistentDomain(forName: suite) }
        let first = NativeWorkspaceStore(defaults: defaults, namespace: .account(subject: "owner-1"))
        let second = NativeWorkspaceStore(defaults: defaults, namespace: .account(subject: "owner-2"))
        first.addBill(title: "Rent", amount: 700, dueDate: .now)
        first.addCalendarEntry(date: .now, title: "Private event")
        first.updateSavings(NativeSavingsRecord(goalName: "Private goal", targetAmount: 1000, savedAmount: 300))

        XCTAssertTrue(second.bills.isEmpty)
        XCTAssertTrue(second.calendarEntries.isEmpty)
        XCTAssertEqual(second.savings.savedAmount, 0)
    }

    func testBillPaidStatePersistsAfterStoreRecreation() {
        let (defaults, suite) = makeDefaults()
        defer { defaults.removePersistentDomain(forName: suite) }
        let store = NativeWorkspaceStore(defaults: defaults)
        store.addBill(title: "Phone", amount: 50, dueDate: .now)
        guard let bill = store.bills.first else { XCTFail("Expected bill"); return }
        store.toggleBillPaid(bill)
        XCTAssertTrue(NativeWorkspaceStore(defaults: defaults).bills.first?.isPaid == true)
    }


    func testRecoveryBackupCanRestoreAllRecordsAfterStoreRecreation() throws {
        let (defaults, suite) = makeDefaults()
        defer { defaults.removePersistentDomain(forName: suite) }
        let original = NativeWorkspaceStore(defaults: defaults)
        original.addTask("Back up task")
        original.addNote("Back up note")
        original.addScheduleItem(time: "07:30", title: "Morning reset")
        original.addCalendarEntry(date: .now, title: "Appointment")
        original.addBill(title: "Internet", amount: 60, dueDate: .now)
        original.updateSavings(NativeSavingsRecord(goalName: "Reserve", targetAmount: 1000, savedAmount: 125, weeklyContribution: 25))
        original.updateWellness(waterOunces: 48, runningMiles: 2)
        let backup = try original.makeRecoveryBackup()

        let otherSuite = "MyLifeOS-Restore-\(UUID().uuidString)"
        let otherDefaults = UserDefaults(suiteName: otherSuite)!
        defer { otherDefaults.removePersistentDomain(forName: otherSuite) }
        let restored = NativeWorkspaceStore(defaults: otherDefaults)
        try restored.restoreRecoveryBackup(backup)

        XCTAssertEqual(restored.tasks.map(\.title), ["Back up task"])
        XCTAssertEqual(restored.notes.map(\.text), ["Back up note"])
        XCTAssertEqual(restored.schedule.first?.title, "Morning reset")
        XCTAssertEqual(restored.calendarEntries.first?.title, "Appointment")
        XCTAssertEqual(restored.bills.first?.title, "Internet")
        XCTAssertEqual(restored.savings.savedAmount, Decimal(125))
    }

    func testRecoveryRestoreRejectsInvalidPayloadWithoutChangingExistingData() throws {
        let (defaults, suite) = makeDefaults()
        defer { defaults.removePersistentDomain(forName: suite) }
        let store = NativeWorkspaceStore(defaults: defaults)
        store.addTask("Keep this")
        XCTAssertThrowsError(try store.restoreRecoveryBackup(Data("not-json".utf8)))
        XCTAssertEqual(store.tasks.map(\.title), ["Keep this"])
    }

    func testInvalidAccountSubjectCannotFallBackToDeviceLocalStorage() {
        let (defaults, suite) = makeDefaults()
        defer { defaults.removePersistentDomain(forName: suite) }
        defaults.set(try! JSONEncoder().encode([NativeTask(title: "Private legacy task")]), forKey: "native-dev.tasks.v1")

        let store = NativeWorkspaceStore(defaults: defaults, namespace: .account(subject: "user@example.com"))
        store.addTask("Must not be persisted")

        XCTAssertTrue(store.tasks.isEmpty)
        let preserved = try? JSONDecoder().decode([NativeTask].self, from: defaults.data(forKey: "native-dev.tasks.v1") ?? Data())
        XCTAssertEqual(preserved?.map(\.title), ["Private legacy task"])
    }
}


private struct NativeAuthTestProvider: NativeAuthentication {
    let restoredAccount: NativeAccount?
    let signedInAccount: NativeAccount?
    let restoreFails: Bool

    func restoreSession() async throws -> NativeAccount? {
        if restoreFails { throw NativeAuthError.sessionExpired }
        return restoredAccount
    }

    func signIn(using provider: NativeAuthProvider) async throws -> NativeAccount {
        guard let signedInAccount else { throw NativeAuthError.providerNotConfigured(provider) }
        return signedInAccount
    }

    func signIn(provider: NativeAuthProvider, idToken: String, nonce: String?) async throws -> NativeAccount {
        try await signIn(using: provider)
    }

    func signOut() async throws {}
}

@MainActor
final class NativeAuthenticationControllerTests: XCTestCase {
    func testRestoreWithNoSessionRemainsSignedOut() async {
        let controller = NativeAuthenticationController(
            provider: NativeAuthTestProvider(restoredAccount: nil, signedInAccount: nil, restoreFails: false)
        )
        await controller.restoreSession()
        XCTAssertEqual(controller.state, .signedOut)
        XCTAssertFalse(controller.isBusy)
    }

    func testRestoreFailureFailsClosedToSignedOut() async {
        let controller = NativeAuthenticationController(
            provider: NativeAuthTestProvider(restoredAccount: nil, signedInAccount: nil, restoreFails: true)
        )
        await controller.restoreSession()
        XCTAssertEqual(controller.state, .signedOut)
    }

    func testSuccessfulSignInRequiresStableNonemptySubject() async {
        let account = NativeAccount(userID: "stable-subject-123", email: "private@example.com")
        let controller = NativeAuthenticationController(
            provider: NativeAuthTestProvider(restoredAccount: nil, signedInAccount: account, restoreFails: false)
        )
        await controller.signIn(using: .apple)
        XCTAssertEqual(controller.state, .signedIn(account))
    }

    func testUnconfiguredSignInNeverPretendsToAuthenticate() async {
        let controller = NativeAuthenticationController()
        await controller.signIn(using: .google)
        XCTAssertEqual(controller.state, .unavailable(reason: "Native sign-in is not configured yet."))
    }

    func testSignOutClearsLocalSignedInState() async {
        let account = NativeAccount(userID: "stable-subject-123")
        let controller = NativeAuthenticationController(
            provider: NativeAuthTestProvider(restoredAccount: account, signedInAccount: account, restoreFails: false)
        )
        await controller.restoreSession()
        XCTAssertEqual(controller.state, .signedIn(account))
        await controller.signOut()
        XCTAssertEqual(controller.state, .signedOut)
    }
}
