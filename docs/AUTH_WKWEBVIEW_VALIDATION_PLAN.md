# Native Authentication and WKWebView Validation Plan

Status: preparation only. No authentication behavior is changed by this document.

## Purpose

Validate whether the existing AppDeploy Apple/Google sign-in and authenticated workspace API can be used safely from the proposed iPhone/iPad native shell. The React app and AppDeploy backend remain the system of record throughout this work.

## Source-verified baseline

The repository's `docs/NATIVE_IOS_MIGRATION.md` records these findings from the current source/SDK audit:

- The React client restores a session with awaited `auth.getUser()` during startup.
- `auth.signInWithRedirect()` navigates the current browser tab.
- `auth.getUser()` restores redirect results and refreshes expired tokens.
- Authenticated `api.*` calls attach the bearer token after session restoration.
- The documented client contract does not specify native iOS callback handling, Universal Links, `ASWebAuthenticationSession`, or a native token handoff.
- The app's workspace contract is `GET /api/workspace` and `PUT /api/workspace`, scoped by authenticated user identity.

These findings do not establish that redirect sign-in works inside WKWebView.

## Non-negotiable safety rules

1. Use synthetic accounts and synthetic workspace records only.
2. Never copy access tokens, refresh tokens, cookies, authorization codes, or full auth callback URLs into logs, screenshots, test reports, or analytics.
3. Do not inject tokens into JavaScript, localStorage, URL query strings, or message-handler payloads.
4. Do not add a custom token exchange or undocumented SDK calls.
5. Do not enable workspace writes until account isolation, session restoration, and conflict behavior have passed.
6. Keep the existing web/PWA sign-in path unchanged as the fallback.

## Validation matrix

| Case | Environment | Action | Pass condition |
|---|---|---|---|
| A1 | Safari / current web app | Apple sign-in, return, reload | Existing web flow still restores the intended user |
| A2 | Safari / current web app | Google sign-in, return, reload | Existing web flow still restores the intended user |
| W1 | WKWebView, synthetic account | Open login screen and initiate Apple sign-in | Provider-supported behavior is documented; no assumption that an embedded redirect is supported |
| W2 | WKWebView, synthetic account | Initiate Google sign-in | Provider-supported behavior is documented; external user-agent return is deterministic |
| W3 | Native shell | Complete provider sign-in and return to app | Only a documented callback mechanism is used; state/nonce validation is enforced by the supported SDK/provider flow |
| S1 | Native shell | Force quit and relaunch | Session restoration succeeds without manually persisting credentials in app code |
| S2 | Native shell | Expired session then authenticated API request | SDK refresh behavior is confirmed; no token appears in logs |
| S3 | Native shell | Sign out, then sign in as a second synthetic account | Prior account data is not visible to the second account |
| API1 | Native shell | Read synthetic workspace | GET returns only the authenticated account's workspace |
| API2 | Native shell, write-disabled first | Attempt a controlled test write only after approval gate | PUT is scoped to the same account; no production records are touched |
| NET1 | Native shell | Disable network during startup and restore it | UI reports offline state; no empty/default workspace is written |
| SEC1 | Debug build | Inspect app logs and Web Inspector output | No credentials, callback codes, or sensitive callback parameters are exposed |

## Decision gates

### Gate 0 — Provider contract

Before implementing native login, obtain official provider/platform documentation that explicitly supports the selected iOS architecture. Confirm whether authentication must occur in the system browser or `ASWebAuthenticationSession`, and how the supported SDK returns the session to the app.

**Stop condition:** If no documented native callback/session contract exists, keep authentication in the existing Safari/PWA path. Do not improvise a WKWebView bridge.

### Gate 1 — Redirect and callback proof

Using synthetic accounts, verify Apple and Google sign-in independently. Record only non-sensitive outcomes: provider, OS version, app build, success/failure stage, and sanitized error category.

### Gate 2 — Session lifecycle

Verify startup restoration, force-quit/relaunch, expiry/refresh, sign-out, and account switching. The native shell must not create a parallel credential store.

### Gate 3 — API identity and isolation

Verify GET and approved synthetic PUT requests against two separate test accounts. Confirm server-side user scoping and ensure the second account cannot read or overwrite the first account's workspace.

### Gate 4 — Enablement

Only after Gates 0–3 pass may the native shell enable authenticated workspace operations. Keep the web app available and preserve the existing backend contract.

## Required evidence record

For each run, capture:

- Device/simulator model and iOS version
- App build identifier and commit SHA
- Provider (Apple or Google)
- Test case ID
- Result and sanitized failure category
- Whether the test used a simulator or physical device
- Confirmation that only synthetic accounts/data were used

Never include raw credentials, session cookies, tokens, auth codes, or private workspace exports.

## Current blockers

- Official AppDeploy native callback/session documentation has not been verified in this repository.
- Physical iPhone/iPad validation requires available devices and a signed install workflow.
- The previous native scaffold test workflow was cancelled; test results must be rerun and observed before relying on the new payload regression tests.

## Exit criteria

The native auth path is considered validated only when all provider, callback, lifecycle, API identity, and account-isolation cases pass on supported iOS devices. A successful simulator compilation alone is not auth validation.
