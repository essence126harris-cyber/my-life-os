import Foundation

/// Native authentication boundary for My Life OS.
///
/// IMPORTANT: This is deliberately provider-agnostic. Do not implement an
/// AppDeploy token exchange, copy browser cookies, or persist bearer tokens
/// until AppDeploy documents and confirms its native session contract.
public enum NativeAuthProvider: String, Codable, Sendable {
    case apple
    case google
}

public struct NativeAccount: Codable, Equatable, Sendable {
    public let userID: String
    public let email: String?

    public init(userID: String, email: String? = nil) {
        self.userID = userID
        self.email = email
    }
}

public enum NativeAuthState: Equatable, Sendable {
    case signedOut
    case awaitingProvider(NativeAuthProvider)
    case signedIn(NativeAccount)
    case unavailable(reason: String)
}

public enum NativeAuthError: Error, Equatable {
    case providerNotConfigured(NativeAuthProvider)
    case unsupportedSessionHandoff
    case invalidCallback
    case sessionExpired
}

/// Implement only after the provider's native callback, refresh, logout,
/// and authenticated API handoff are documented and verified.
public protocol NativeAuthentication: Sendable {
    func restoreSession() async throws -> NativeAccount?
    func signIn(using provider: NativeAuthProvider) async throws -> NativeAccount
    func signIn(provider: NativeAuthProvider, idToken: String, nonce: String?) async throws -> NativeAccount
    func signOut() async throws
}

/// Safe default: the app remains signed out instead of simulating success
/// or inventing a credential exchange.
public struct UnconfiguredNativeAuthentication: NativeAuthentication {
    public init() {}

    public func restoreSession() async throws -> NativeAccount? {
        nil
    }

    public func signIn(using provider: NativeAuthProvider) async throws -> NativeAccount {
        throw NativeAuthError.providerNotConfigured(provider)
    }

    public func signIn(provider: NativeAuthProvider, idToken: String, nonce: String?) async throws -> NativeAccount {
        throw NativeAuthError.providerNotConfigured(provider)
    }

    public func signOut() async throws {}
}
