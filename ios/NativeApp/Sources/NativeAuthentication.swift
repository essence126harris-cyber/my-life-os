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


import Combine

/// Owns the UI-facing lifecycle around a provider implementation.
/// It deliberately stores no credentials and never treats an account identifier
/// as proof that remote API access is configured.
@MainActor
public final class NativeAuthenticationController: ObservableObject {
    @Published public private(set) var state: NativeAuthState = .signedOut
    @Published public private(set) var isBusy = false

    private let provider: any NativeAuthentication
    private var authObservation: Task<Void, Never>? = nil

    public init(provider: any NativeAuthentication = UnconfiguredNativeAuthentication()) {
        self.provider = provider
    }

    public func startObservingAuthChanges() {
        guard authObservation == nil, let supabase = provider as? SupabaseNativeAuthentication else { return }
        authObservation = supabase.observeAuthChanges { [weak self] account in
            Task { @MainActor in
                self?.state = account.map(NativeAuthState.signedIn) ?? .signedOut
            }
        }
    }

    public func restoreSession() async {
        guard !isBusy else { return }
        isBusy = true
        defer { isBusy = false }

        do {
            if let account = try await provider.restoreSession() {
                state = .signedIn(account)
            } else {
                state = .signedOut
            }
        } catch {
            // A failed restore must never leave a stale signed-in UI state.
            state = .signedOut
        }
    }

    public func signIn(using selectedProvider: NativeAuthProvider) async {
        guard !isBusy else { return }
        isBusy = true
        state = .awaitingProvider(selectedProvider)
        defer { isBusy = false }

        do {
            let account = try await provider.signIn(using: selectedProvider)
            guard !account.userID.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
                state = .unavailable(reason: "The identity provider returned no stable account identifier.")
                return
            }
            state = .signedIn(account)
        } catch NativeAuthError.providerNotConfigured(_) {
            state = .unavailable(reason: "Native sign-in is not configured yet.")
        } catch {
            // Do not expose provider error payloads, tokens, or callback data in UI.
            state = .signedOut
        }
    }

    public func signIn(provider selectedProvider: NativeAuthProvider, idToken: String, nonce: String?) async {
        guard !isBusy else { return }
        isBusy = true
        state = .awaitingProvider(selectedProvider)
        defer { isBusy = false }

        do {
            let account = try await provider.signIn(
                provider: selectedProvider,
                idToken: idToken,
                nonce: nonce
            )
            guard UUID(uuidString: account.userID) != nil else {
                state = .unavailable(reason: "The identity provider returned an invalid account identifier.")
                return
            }
            state = .signedIn(account)
        } catch {
            state = .signedOut
        }
    }

    public func authenticatedAccessToken() async throws -> String? {
        guard let supabase = provider as? SupabaseNativeAuthentication else { return nil }
        return try await supabase.accessToken()
    }

    public func signOut() async {
        guard !isBusy else { return }
        isBusy = true
        defer { isBusy = false }

        do {
            try await provider.signOut()
            state = .signedOut
        } catch {
            // Fail closed locally even if remote revocation is unavailable.
            state = .signedOut
        }
    }
}
