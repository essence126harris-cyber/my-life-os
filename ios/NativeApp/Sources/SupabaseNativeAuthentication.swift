import Foundation
import Supabase

/// Supabase-backed implementation of the native auth boundary.
/// Provider UI must obtain an ID token before calling signIn(provider:idToken:nonce:).
/// This type never accepts or stores a service-role/secret key.
public final class SupabaseNativeAuthentication: NativeAuthentication, @unchecked Sendable {
    private let client: SupabaseClient

    public init(client: SupabaseClient) {
        self.client = client
    }

    public convenience init?(projectURL: URL?, publishableKey: String?) {
        guard let projectURL, let publishableKey,
              !publishableKey.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            return nil
        }
        self.init(client: SupabaseClient(supabaseURL: projectURL, supabaseKey: publishableKey))
    }

    public func restoreSession() async throws -> NativeAccount? {
        do {
            let session = try await client.auth.session
            return Self.account(from: session)
        } catch {
            // A missing/expired session is a signed-out state. Network and
            // server errors are not silently converted into successful auth.
            if let authError = error as? AuthError, authError == .sessionMissing {
                return nil
            }
            throw error
        }
    }

    /// The UI layer (AuthenticationServices / GoogleSignIn) supplies the
    /// provider's short-lived ID token. The SDK manages the Supabase session.
    public func signIn(
        provider: NativeAuthProvider,
        idToken: String,
        nonce: String?
    ) async throws -> NativeAccount {
        guard !idToken.isEmpty else { throw NativeAuthError.invalidCallback }
        let oidcProvider: OpenIDConnectCredentials.Provider = provider == .apple ? .apple : .google
        let credentials = OpenIDConnectCredentials(
            provider: oidcProvider,
            idToken: idToken,
            nonce: nonce
        )
        let session = try await client.auth.signInWithIdToken(credentials: credentials)
        return Self.account(from: session)
    }

    /// Deliberately prevents a caller from initiating provider auth without
    /// first obtaining a valid native ID token from the platform SDK.
    public func signIn(using provider: NativeAuthProvider) async throws -> NativeAccount {
        throw NativeAuthError.providerNotConfigured(provider)
    }

    public func accessToken() async throws -> String { try await client.auth.session.accessToken }

    public func signOut() async throws {
        try await client.auth.signOut()
    }

    /// Emits the initial session and subsequent auth changes. The consumer
    /// should cancel the task when its owning view model is released.
    public func observeAuthChanges(
        _ handler: @escaping @Sendable (NativeAccount?) -> Void
    ) -> Task<Void, Never> {
        Task {
            for await (_, session) in client.auth.authStateChanges {
                handler(session.map(Self.account(from:)))
            }
        }
    }

    private static func account(from session: Session) -> NativeAccount {
        NativeAccount(
            userID: session.user.id.uuidString,
            email: session.user.email
        )
    }
}


/// AppDeploy has not published a supported native end-user session handoff.
/// Keep the app fail-closed instead of accidentally signing into a separate
/// Supabase identity that cannot access the legacy AppDeploy workspace.
public enum NativeAuthenticationFactory {
    @MainActor
    public static func makeDevelopmentController(
        projectURL: URL?,
        publishableKey: String?
    ) -> NativeAuthenticationController {
        guard let provider = SupabaseNativeAuthentication(
            projectURL: projectURL,
            publishableKey: publishableKey
        ) else {
            return NativeAuthenticationController(provider: UnconfiguredNativeAuthentication())
        }
        return NativeAuthenticationController(provider: provider)
    }
}
