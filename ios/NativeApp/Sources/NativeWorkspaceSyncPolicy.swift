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
            let hasLocalContent = !local.tasks.isEmpty || !local.notes.isEmpty || !local.schedule.isEmpty || !local.calendarEntries.isEmpty || !local.bills.isEmpty || local.savings.targetAmount > 0 || local.savings.savedAmount > 0 || local.wellness != nil || !local.completedHabitIDs.isEmpty
            return hasLocalContent
                ? .offerLocalUpload(snapshot: local, expectedRevision: 0)
                : .noRemoteWorkspace
        }

        guard let localRevision else {
            let hasLocalContent = !local.tasks.isEmpty || !local.notes.isEmpty || !local.schedule.isEmpty || !local.calendarEntries.isEmpty || !local.bills.isEmpty || local.savings.targetAmount > 0 || local.savings.savedAmount > 0 || local.wellness != nil || !local.completedHabitIDs.isEmpty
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

    public init(repository: (any NativeWorkspaceRepository)? = NativeWorkspaceRepositoryFactory.makeDevelopmentRepository()) {
        self.repository = repository
    }

    public func synchronize(accountID: String, store: NativeWorkspaceStore) async {
        guard let repository, let userID = UUID(uuidString: accountID) else {
            status = .unavailable("Cloud sync is not configured for this account.")
            return
        }
        status = .checking
        let local = store.makeCloudSnapshot()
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
            localRevision: nil,
            hasPendingLocalChanges: true,
            remote: remote
        )
        switch decision {
        case .restoreRemote(let snapshot, _):
            store.restoreCloudSnapshot(snapshot)
            status = .restored
        case .noChanges:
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

    /// Called only after the user confirms that their local workspace should
    /// become the initial cloud copy. The RPC's expected revision prevents races.
    public func uploadLocalAfterApproval(accountID: String, store: NativeWorkspaceStore) async {
        guard let repository, let userID = UUID(uuidString: accountID) else {
            status = .unavailable("Cloud sync is not configured for this account.")
            return
        }
        status = .checking
        do {
            _ = try await repository.save(store.makeCloudSnapshot(), userID: userID, expectedRevision: 0)
            status = .current
        } catch {
            status = .unavailable("The cloud save did not complete. Local records remain safe.")
        }
    }
}
