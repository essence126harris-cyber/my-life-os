# AppDeploy Native Authentication Handoff — Verified Findings

Status: **not yet implementable as a direct native token handoff**. This is a source-verified blocker, not a reason to substitute another identity provider.

## Verified existing application contract

The React app imports `auth` and `api` from `@appdeploy/client`.
- `auth.getUser()` restores the AppDeploy web session during app startup.
- `auth.signInWithRedirect()` initiates the AppDeploy sign-in flow in the current browser tab.
- `auth.getAccessToken()` returns a refreshed AppDeploy access token to the browser client.
- The `api.*` client automatically attaches the bearer token to backend requests.
- The backend protects `GET /api/workspace` and `PUT /api/workspace` with `requireAuth()`, and scopes records by `ctx.user!.userId`.

The AppDeploy SDK reference returned for the `auth` feature documents the JavaScript client contract above. It does **not** document a Swift/iOS SDK, a native OAuth client registration for deployed-app users, a native callback URI, or a supported way to transfer the app user's session from a browser context to a native process.

## Important distinction: MCP device authorization

AppDeploy's public MCP documentation describes OAuth 2.0 Device Authorization Grant for **custom MCP clients** authenticating to the AppDeploy MCP server at `/mcp`. That flow authorizes access to MCP tools and the approving AppDeploy account's apps/plan/credits. It is not documented as an end-user sign-in flow for a deployed My Life OS app and must not be repurposed as one.

## Safe implementation decision

1. Do not use Supabase identity as a substitute for AppDeploy `userId`.
2. Do not copy WKWebView cookies, scrape browser storage, or invent a token exchange.
3. Do not embed a client secret or persist AppDeploy bearer/refresh tokens in UserDefaults.
4. Keep the existing React AppDeploy auth and backend unchanged.
5. A WebKit-hosted AppDeploy sign-in may be evaluated as a bridge only after confirming a supported browser-session lifecycle and a deliberate, narrowly scoped data handoff. The bridge must keep tokens inside the web context and deliver only the authenticated workspace payload to native code. No such bridge is implemented or assumed here.
6. Direct native sign-in requires AppDeploy to publish/confirm an end-user native OAuth contract: client ID/registration, authorization and token endpoints, PKCE, redirect URI, scopes/audience, refresh/revocation, logout, and authenticated API transport.

## WKWebView validation plan

- Test sign-in using the existing React app's AppDeploy login UI in a dedicated WKWebView data store; do not use a shared production browser profile.
- Verify cancel, provider denial, network loss, redirect return, app relaunch, session expiry, logout, and account switching.
- Confirm that the authenticated web session resolves the same stable AppDeploy `userId` used by the original backend.
- Fetch only `GET /api/workspace` through the existing authenticated web SDK; keep the access token and cookies inside the web context.
- Hand the JSON response to native only after a documented and reviewed bridge design; validate JSON decode, payload size, complete top-level key preservation, photo paths, and collection counts.
- Keep all native writes disabled until snapshot/backup, field-level review, and conflict-safe server semantics are available.

## Public references checked 2026-12-27

- AppDeploy SDK reference (`auth`) returned through the connected AppDeploy developer tool: browser client API and bearer-token auto-attachment described above.
- [AppDeploy MCP documentation](https://appdeploy.ai/mcp-docs): Device Authorization Grant is explicitly under custom MCP clients.
- [AppDeploy Developer Hub](https://appdeploy.ai/developers): publishes MCP/OpenAPI/OAuth metadata for the MCP server; does not supply a deployed-app native Swift authentication contract.
- [AppDeploy security](https://appdeploy.ai/security): app owners remain responsible for app-level authentication and authorization.

## Current blocker

A supported direct native end-user authentication handoff is not documented in the sources available for this app. The next valid step is an AppDeploy-confirmed native contract or approval of a WebKit-hosted sign-in + isolated workspace-payload bridge. Until then, the native app must fail closed and must not call the original backend with Supabase credentials.
