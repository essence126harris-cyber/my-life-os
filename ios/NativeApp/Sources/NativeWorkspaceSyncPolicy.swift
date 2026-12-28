import Foundation

/// Pure first-sync and reconciliation rules. This layer never performs I/O
/// and deliberately refuses to choose a winner when both sides have changes.
public enum NativeWorkspaceSyncDecision: Equatable, Sendable {
    case signInRequired
    case noRemoteWorkspace
    case restoreRemote(snapshot: NativeWorkspaceSnapshot, revision: Int)
    case offerLocalUpload(snapshot: NativeWorkspaceSnapshot, expectedRevision: Int)
    case noChanges
    case reviewFirstSync(local: NativeWorkspaceSnapshot, remote: NativeWorkspaceSnapshot, remoteRevision: Int)
    case resolveConflict(local: NativeWorkspaceSnapshot, remote: NativeWorkspaceSnapshot, localRevision: Int, remoteRevision: Int)
}

public enum NativeWorkspaceSyncPolicy {
    public static func decide(
        isAuthenticated: Bool,
        local: NativeWorkspaceSnapshot,
        localRevision: Int?,
        hasPendingLocalChanges: Bool,
        remote: NativeWorkspaceRevision?
    ) -> NativeWorkspaceSyncDecision {
        guard isAuthenticated else { return .signInRequired }

        guard let remote else {
            let hasLocalContent = !local.tasks.isEmpty || !local.notes.isEmpty || !local.schedule.isEmpty || !local.calendarEntries.isEmpty || !local.bills.isEmpty || local.savings.targetAmount > 0 || local.savings.savedAmount > 0 || (local.wellness.map { $0.waterOunces > 0 || $0.runningMiles > 0 } ?? false) || !local.completedHabitIDs.isEmpty || !local.habits.isEmpty || !local.habitCompletionHistory.isEmpty
            return hasLocalContent
                ? .offerLocalUpload(snapshot: local, expectedRevision: 0)
                : .noRemoteWorkspace
        }

        guard let localRevision else {
            let hasLocalContent = !local.tasks.isEmpty || !local.notes.isEmpty || !local.schedule.isEmpty || !local.calendarEntries.isEmpty || !local.bills.isEmpty || local.savings.targetAmount > 0 || local.savings.savedAmount > 0 || (local.wellness.map { $0.waterOunces > 0 || $0.runningMiles > 0 } ?? false) || !local.completedHabitIDs.isEmpty || !local.habits.isEmpty || !local.habitCompletionHistory.isEmpty
            if !hasLocalContent && !hasPendingLocalChanges {
                return .restoreRemote(snapshot: remote.snapshot, revision: remote.revision)
            }
            return .reviewFirstSync(local: local, remote: remote.snapshot, remoteRevision: remote.revision)
        }

        if localRevision == remote.revision {
            return hasPendingLocalChanges
                ? .offerLocalUpload(snapshot: local, expectedRevision: remote.revision)
                : .noChanges
        }

        if !hasPendingLocalChanges {
            return .restoreRemote(snapshot: remote.snapshot, revision: remote.revision)
        }

        return .resolveConflict(
            local: local,
            remote: remote.snapshot,
            localRevision: localRevision,
            remoteRevision: remote.revision
        )
    }
}


import Combine

@MainActor
public final class NativeWorkspaceSyncCoordinator: ObservableObject {
    public enum Status: Equatable {
        case idle
        case checking
        case current
        case restored
        case localUploadNeedsApproval
        case firstSyncNeedsReview
        case conflictNeedsReview
        case noRemoteData
        case unavailable(String)
    }

    @Published public private(set) var status: Status = .idle
    private let repository: (any NativeWorkspaceRepository)?
    private let defaults: UserDefaults

    public init(repository: (any NativeWorkspaceRepository)? = NativeWorkspaceRepositoryFactory.makeDevelopmentRepository(), defaults: UserDefaults = .standard) {
        self.repository = repository
        self.defaults = defaults
    }

    func synchronize(accountID: String, store: NativeWorkspaceStore) async {
        guard let repository, let userID = UUID(uuidString: accountID) else {
            status = .unavailable("Cloud sync is not configured for this account.")
            return
        }
        status = .checking
        let local = store.makeCloudSnapshot()
        let revisionKey = "native-cloud.revision.\(accountID)"
        let baselineKey = "native-cloud.baseline.\(accountID)"
        let localRevision = defaults.object(forKey: revisionKey) as? Int
        let baseline = defaults.data(forKey: baselineKey).flatMap { try? JSONDecoder().decode(NativeWorkspaceSnapshot.self, from: $0) }
        let hasPendingLocalChanges = baseline.map { $0 != local } ?? Self.hasContent(local)
        let remote: NativeWorkspaceRevision?
        do {
            remote = try await repository.fetch(userID: userID)
        } catch NativeWorkspaceRepositoryError.workspaceNotFound {
            remote = nil
        } catch {
            status = .unavailable("Cloud workspace could not be reached. Local records remain safe.")
            return
        }

        let decision = NativeWorkspaceSyncPolicy.decide(
            isAuthenticated: true,
            local: local,
            localRevision: localRevision,
            hasPendingLocalChanges: hasPendingLocalChanges,
            remote: remote
        )
        switch decision {
        case .restoreRemote(let snapshot, _):
            store.restoreCloudSnapshot(snapshot)
            persistBaseline(snapshot, revision: remote?.revision, revisionKey: revisionKey, baselineKey: baselineKey)
            status = .restored
        case .noChanges:
            if let remote { persistBaseline(local, revision: remote.revision, revisionKey: revisionKey, baselineKey: baselineKey) }
            status = .current
        case .noRemoteWorkspace:
            status = .noRemoteData
        case .offerLocalUpload:
            status = .localUploadNeedsApproval
        case .reviewFirstSync:
            status = .firstSyncNeedsReview
        case .resolveConflict:
            status = .conflictNeedsReview
        case .signInRequired:
            status = .unavailable("Sign in is required before cloud sync.")
        }
    }

    private static func hasContent(_ snapshot: NativeWorkspaceSnapshot) -> Bool {
        !snapshot.tasks.isEmpty || !snapshot.notes.isEmpty || !snapshot.schedule.isEmpty ||
        !snapshot.calendarEntries.isEmpty || !snapshot.bills.isEmpty ||
        snapshot.savings.targetAmount > 0 || snapshot.savings.savedAmount > 0 ||
        (snapshot.wellness.map { $0.waterOunces > 0 || $0.runningMiles > 0 } ?? false) || !snapshot.completedHabitIDs.isEmpty || !snapshot.habits.isEmpty || !snapshot.habitCompletionHistory.isEmpty
    }

    private func persistBaseline(_ snapshot: NativeWorkspaceSnapshot, revision: Int?, revisionKey: String, baselineKey: String) {
        guard let revision, let data = try? JSONEncoder().encode(snapshot) else { return }
        defaults.set(revision, forKey: revisionKey)
        defaults.set(data, forKey: baselineKey)
    }

    /// Called only after the user confirms that their local workspace should
    /// become the initial cloud copy. The RPC's expected revision prevents races.
    func uploadLocalAfterApproval(accountID: String, store: NativeWorkspaceStore) async {
        guard let repository, let userID = UUID(uuidString: accountID) else {
            status = .unavailable("Cloud sync is not configured for this account.")
            return
        }
        status = .checking
        do {
            let saved = try await repository.save(store.makeCloudSnapshot(), userID: userID, expectedRevision: 0)
            persistBaseline(saved.snapshot, revision: saved.revision, revisionKey: "native-cloud.revision.\(accountID)", baselineKey: "native-cloud.baseline.\(accountID)")
            status = .current
        } catch {
            status = .unavailable("The cloud save did not complete. Local records remain safe.")
        }
    }
}
