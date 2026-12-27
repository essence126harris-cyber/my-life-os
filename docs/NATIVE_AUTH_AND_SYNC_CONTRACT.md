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
