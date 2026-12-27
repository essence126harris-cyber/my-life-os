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
