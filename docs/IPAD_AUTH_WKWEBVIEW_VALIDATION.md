# My Life OS — iPad Authentication and WKWebView Validation Plan

Status: preparation plan only; no native build or device test has been run.
Target: private iPad-only first release. This plan follows the approved iPad-only scope and does not expand the first release to iPhone or Apple Watch.

## Source-verified application facts

The private branch source and migration notes establish:

- The current web app is React 19 + Vite 8 + TypeScript.
- `src/App.tsx` imports `auth` and `api` from `@appdeploy/client`.
- The current web login screen has Apple and Google sign-in configured.
- The backend workspace contract is `GET /api/workspace` and `PUT /api/workspace`, scoped to the authenticated `userId`.
- The current startup contract documented in `docs/NATIVE_IOS_MIGRATION.md` requires awaiting `auth.getUser()` to restore a session before relying on authenticated API calls.
- The documented `auth.signInWithRedirect()` navigates the current browser tab.
- The reviewed SDK documentation does not specify a native iOS callback, Universal Link handler, `ASWebAuthenticationSession` integration, or native token handoff.
- The current temporary Capacitor configuration loads the existing hosted app URL in WKWebView and allows navigation to the app host and `api-v2.appdeploy.ai`. This is a remote-web-shell experiment, not the final native SwiftUI app.

## Decision gate

Do not implement a custom native token exchange, copy browser cookies into native storage, or assume that a redirect flow works in WKWebView.

Before native sign-in is selected, obtain written/documented provider support for the complete iOS flow, including:
1. Which authentication user-agent is supported (WKWebView, system browser, or ASWebAuthenticationSession).
2. Exact redirect/callback URI format and how the app receives the callback.
3. How the native app restores the authenticated session after force quit.
4. How the existing AppDeploy client/backend receives an authenticated request without exposing tokens to logs, JavaScript storage, or app preferences.
5. Logout, account switching, token refresh, and revoked-session behavior.

If the platform does not support a native handoff, retain the existing web/PWA sign-in path until a supported solution is confirmed. Do not change the production React login flow.

## Validation matrix

Run only in a separate development build and a test account/workspace. Never use a production user's data as a destructive test fixture.

| Case | Procedure | Pass condition | Evidence to record |
|---|---|---|---|
| Cold launch, signed out | Launch app with no existing session | Sign-in UI appears; no protected workspace data is shown | App logs with secrets redacted; screen recording |
| Existing session restore | Sign in through the supported flow, force quit, relaunch | Startup awaits session restoration; correct account loads | Timestamped startup trace and account identity |
| Apple sign-in | Start Apple flow on the physical iPad and complete/cancel it | Callback returns to the app; authenticated workspace loads only after session restoration | Callback route, result, and redacted API trace |
| Google sign-in | Repeat with Google | Same guarantees as Apple; no stuck redirect or blank WKWebView | Callback route, result, and redacted API trace |
| API authorization | Request `GET /api/workspace` after session restore | Correct user's workspace is returned; unauthenticated request is rejected | HTTP status and redacted response metadata |
| Workspace write | Modify a harmless test record and call `PUT /api/workspace` | Write is scoped to the test user and survives relaunch | Before/after record IDs and timestamps |
| External navigation | Open an identity-provider page and a normal external link | Provider flow follows the supported system-browser/callback path; ordinary external links do not strand the app | Navigation decision trace |
| Cancel / deny | Cancel sign-in and deny any requested permission | App returns to a usable signed-out state without partial authenticated UI | Screen recording and app state |
| Expired/revoked session | Use a test session that has expired or been revoked | Refresh or reauthentication follows the documented SDK behavior; no stale private data is exposed | Redacted auth/API trace |
| Logout / account switch | Sign out, then sign in as a second test account | First account's cached data is not visible to the second account | Distinct test record IDs and account-scoped cache check |
| Network loss during auth | Disable connectivity during the redirect/callback | Clear recoverable error; no false authenticated state | Error state and recovery trace |
| Process restart | Force quit during/after callback and relaunch | App resolves to a valid signed-in or signed-out state, never a half-session | Relaunch trace |

## WKWebView navigation and session checks

- Confirm whether the identity provider permits authentication in WKWebView; do not infer this from ordinary website rendering.
- If the provider requires a system authentication session, validate the exact callback/universal-link configuration with the provider before coding it.
- Verify cookies/session state are not assumed to be shared between WKWebView and the system browser.
- Verify redirects to every required auth host are handled intentionally. Keep a narrow allowlist; do not broadly allow arbitrary navigation.
- Verify the WKWebView process termination/reload path does not lose or misrepresent auth state.
- Check safe-area layout, keyboard presentation, autofill/password-manager behavior, and return-to-app behavior on the actual iPad.

## Data preservation and privacy safeguards

- Use a dedicated test account and synthetic records for all write/delete tests.
- Export or snapshot the test workspace before migration experiments.
- Preserve existing workspace field names and identifiers until a versioned migration is designed.
- Never seed an empty default workspace over an existing user workspace.
- Keep caches partitioned by authenticated user; clear or quarantine account-specific cache on logout/account switch.
- Redact authorization headers, cookies, access/refresh tokens, and personal workspace values from logs.
- Keep the existing React app and backend as the rollback path until all acceptance gates pass.

## Current blockers and prerequisites

- A Mac with Xcode and command-line tools selected is required to produce and inspect the iOS build.
- The user's Xcode installation was reported as expanding in the last setup exchange; successful installation and `xcodebuild -version` have not been verified.
- A physical iPad and a test Apple/Google identity-provider flow are required for the decisive callback and session tests.
- The AppDeploy native callback/token-handoff contract remains undocumented in the reviewed source material. This is the primary technical decision blocker.

## Exit criteria

Authentication is accepted only after Apple and Google flows, callback handling, cold launch, session restoration, logout/account switching, authenticated workspace access, and failure recovery pass on the physical iPad with redacted evidence. Until then, native authentication and the temporary remote WKWebView shell remain unvalidated.
