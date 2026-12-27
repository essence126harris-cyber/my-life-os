import Foundation

/// Stable UserDefaults key namespace for local workspace isolation.
///
/// The device-local namespace deliberately preserves the existing development
/// keys. Account namespaces are opt-in and must use a stable authenticated
/// subject identifier; email addresses and display names are not identities.
public enum NativeWorkspaceAccountNamespace: Equatable, Sendable {
    case deviceLocal
    case account(subject: String)

    public enum NamespaceError: Error, Equatable {
        case emptySubject
        case unsafeSubject
    }

    public func storageKey(for baseKey: String) throws -> String {
        let base = baseKey.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !base.isEmpty else { throw NamespaceError.unsafeSubject }

        switch self {
        case .deviceLocal:
            return base
        case let .account(subject):
            let normalized = subject.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !normalized.isEmpty else { throw NamespaceError.emptySubject }
            guard normalized.unicodeScalars.allSatisfy({
                CharacterSet.alphanumerics.union(CharacterSet(charactersIn: "-._")).contains($0)
            }) else {
                throw NamespaceError.unsafeSubject
            }
            return "\(base).account.\(normalized)"
        }
    }

    /// Existing unscoped development data must never be silently assigned to
    /// a newly signed-in account. Migration requires explicit user review.
    public var mayAdoptLegacyDeviceLocalData: Bool { false }
}
