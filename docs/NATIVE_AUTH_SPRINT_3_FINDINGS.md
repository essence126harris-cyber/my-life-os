# Sprint 3 — Native Authentication Readiness Findings

Date: 2026-12-27
Branch: native-ipad-private-build
Status: investigation complete; native provider implementation blocked pending AppDeploy confirmation.

## Scope

Initial release has one profile and one personal workspace. This sprint validates whether the existing AppDeploy end-user authentication can be safely completed from a native iOS app without creating a second identity or changing production.

## Evidence reviewed

### Existing My Life OS integration (repository source audit)

- React uses `@appdeploy/client` and restores the end-user session with `auth.getUser()`.
- Existing Apple/Google login uses `auth.signInWithRedirect()`.
- Authenticated client API calls attach the AppDeploy session credential after restoration.
- Workspace API calls are authenticated and scoped by AppDeploy's user ID.
- Existing native authentication boundary is deliberately unconfigured and remains signed out; it does not fabricate a session.
- A separate Supabase native adapter exists in the project, but it uses a Supabase identity/session and is not proven equivalent to the AppDeploy end-user identity. It must not be treated as the production login.

### Official public documentation checked

- AppDeploy public MCP documentation describes OAuth sign-in for the AppDeploy MCP connection (Google, Apple, X, Email) and OAuth 2.0 Device Authorization Grant for custom MCP clients. This is authentication of the AI/client connection to AppDeploy's MCP server, not documentation of end-user login inside a deployed My Life OS iOS app.
- AppDeploy public product/security pages describe deployed-app authentication as an app service, but the reviewed public pages do not specify an iOS SDK, native callback URI, `ASWebAuthenticationSession` flow, native session restore/refresh API, or a native authenticated API transport for `@appdeploy/client`.
- Apple's Authentication Services documentation confirms that `ASWebAuthenticationSession` can present a web authentication service and return a provider-defined callback URL to the calling app. Apple explicitly leaves the callback URL format and returned value parsing to the authentication provider. Apple's API does not supply AppDeploy's callback scheme, validate AppDeploy's session, or establish identity equivalence.

## Sprint decision

**Do not implement a speculative native login adapter in this sprint.** There is not enough provider-specific information to safely configure the authentication URL, callback scheme/host/path, response format, state/nonce validation, session exchange, refresh, revocation, or API bearer transport.

The correct safe default remains:
- Native app stays signed out of cloud services and works in local-only mode.
- Existing React/PWA login remains unchanged and available.
- Do not copy WKWebView cookies, extract tokens from browser storage, inject tokens into JavaScript, or create a custom exchange endpoint.
- Do not use Supabase credentials or a Supabase UUID as a substitute for the existing AppDeploy identity.
- Do not enable native workspace reads/writes until identity parity and server write-conflict protection are verified.

## Provider questions required to unblock implementation

Request written confirmation from AppDeploy support/engineering for the following:

1. Is native iOS end-user authentication supported for apps built with `@appdeploy/client`? If yes, which supported native SDK/API and minimum versions?
2. Is the supported user agent `ASWebAuthenticationSession`, Safari/system browser, or another officially supported flow? Is WKWebView explicitly unsupported?
3. What exact authorization URL, client/app identifier, scopes, redirect URI and callback matching rules must the native app use?
4. What callback response is returned (authorization code, app session, or other)? What exact SDK method validates and completes it? Where are state and nonce checked?
5. How does the native app obtain the same server-side AppDeploy end-user identity used by `GET /api/workspace` and `PUT /api/workspace`?
6. What official SDK/API restores sessions after relaunch, refreshes expired credentials, handles revocation, signs out, and securely stores credentials in iOS Keychain?
7. What supported transport attaches the authenticated session to the existing AppDeploy app API? Are bearer tokens available to native code, and if so, what are their lifetime and storage rules?
8. Are there documented iOS sample projects, deep-link/Universal Link setup steps, and synthetic test accounts/environments?

## Acceptance tests after provider confirmation

- Apple sign-in and Google sign-in independently using synthetic accounts.
- User cancellation and provider denial.
- Callback mismatch, invalid state/nonce, duplicate callback, and interrupted callback.
- Cold launch and force-quit session restoration.
- Expired, revoked, and invalid session handling.
- Sign-out and local data protection.
- Authenticated workspace GET returns the same AppDeploy user identity as the existing React app.
- No credential, callback code, or private workspace content in logs.
- Physical iPad validation on a signed build.

Cloud workspace writes remain a separate later gate: add server-side revision/ETag compare-and-swap and explicit conflict handling before enabling writes.

## Sources

- Repository: `docs/NATIVE_IOS_MIGRATION.md`
- Repository: `docs/AUTH_WKWEBVIEW_VALIDATION_PLAN.md`
- Repository: `docs/NATIVE_AUTH_AND_SYNC_CONTRACT.md`
- Repository: `docs/NATIVE_BACKEND_CONTRACT_MATRIX.md`
- AppDeploy MCP docs: https://appdeploy.ai/mcp-docs
- AppDeploy features: https://appdeploy.ai/features
- Apple Authentication Services: https://developer.apple.com/documentation/authenticationservices/aswebauthenticationsession
- Apple authenticating a user through a web service: https://developer.apple.com/documentation/authenticationservices/authenticating-a-user-through-a-web-service

## Outcome

Sprint 3 completed as a provider-contract investigation and implementation safety gate. No production code, credentials, AppDeploy deployment, Supabase project, or user data were changed. Native sign-in implementation is intentionally blocked until AppDeploy supplies the provider-specific answers above.