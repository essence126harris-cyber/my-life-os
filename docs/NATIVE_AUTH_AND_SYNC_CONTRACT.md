# Native Authentication and Workspace Sync Contract

Status: implementation foundation only. No provider sign-in or cloud sync is enabled until the required platform contract and server safeguards are verified.

## Authentication boundary
- Native UI talks only to the `NativeAuthentication` protocol.
- The default implementation is `UnconfiguredNativeAuthentication`; it always remains signed out and never fabricates a session.
- Apple and Google are provider choices, not proof that AppDeploy accepts a native callback.
- Do not copy WKWebView cookies, store bearer/refresh tokens in UserDefaults, log credentials, or create a custom token-exchange endpoint.
- Replace the default adapter only after AppDeploy documents: supported user-agent, exact callback URI, callback validation/state/nonce, session restoration, secure token storage, refresh/revocation, logout, account switching, and authenticated API transport.

## Workspace sync safety requirements
Current backend contract is authenticated `GET /api/workspace` and `PUT /api/workspace`, scoped by authenticated user ID. The current PUT is last-write-wins and has no version precondition. Therefore native writes must remain disabled until the server supports optimistic concurrency (ETag/version or equivalent compare-and-swap), plus:
1. Account-scoped local cache and cache purge/quarantine on logout or account switch.
2. Fetch-before-write and merge that preserves unknown workspace fields and media references.
3. Conflict response (HTTP 409/412) with explicit reload/merge; never silently overwrite.
4. Retry queue only for idempotent operations; no blind replay of whole-workspace PUTs.
5. Test-only account and synthetic workspace; snapshot before migration.
6. Redacted logs; no tokens, cookies, or personal workspace content.

## Acceptance gates
- Apple and Google sign-in, cancel/deny, cold launch, session restore, expired/revoked session, logout, account switch, and callback recovery tested on physical iPad.
- Authenticated GET and conflict-safe write tested with synthetic data.
- Offline read/write behavior and reconnection merge tested without data loss.
- Production React app/backend unchanged until all gates pass.

## AppDeploy native handoff verification (2026-12-27)

The reviewed AppDeploy public documentation describes:
- The deployed-app browser SDK flow: `auth.getUser()` restores the browser session; `auth.signInWithRedirect()` redirects the current browser tab; `api.*` attaches the AppDeploy session credential after restoration.
- OAuth 2.0 Device Authorization Grant for **custom MCP clients connecting to the AppDeploy MCP server**. That access token authorizes MCP calls; it is not documented as a deployed-app end-user session and must not be sent to `GET /api/workspace`.
- No public native iOS end-user SDK or contract was found for `@appdeploy/client`: no native authorization endpoint/client identifier, callback URI, authorization-code exchange, PKCE rules, native session restore/refresh/revocation, Keychain storage guidance, or supported bearer transport for the existing app API.

Apple's `ASWebAuthenticationSession` is only a generic mechanism for a provider-defined web authentication flow. It does not define AppDeploy's callback URI, token format, validation or API authorization. Therefore it is not sufficient evidence to implement the handoff.

**Decision: native AppDeploy authentication remains blocked, not implemented.** Keep `UnconfiguredNativeAuthentication` as the safe provider until AppDeploy supplies the provider-specific contract in writing. Do not use the AppDeploy MCP device-code flow as an app login, do not copy browser cookies, and do not substitute Supabase identity.

Provider confirmation required from `support@appdeploy.ai`:
1. Is native iOS end-user authentication supported for deployed apps using `@appdeploy/client`?
2. If supported, provide the official SDK/API and supported iOS user-agent.
3. Provide exact authorize/token endpoints, client ID, scopes, PKCE requirements, redirect URI and callback validation rules.
4. Specify session restore, refresh, revocation, logout, Keychain handling, and authenticated `/api/*` transport.
5. Confirm that the resulting identity is the same AppDeploy `userId` used by the current React backend.

Until those answers are received and validated against a synthetic account, no native authenticated workspace read or write is permitted.
