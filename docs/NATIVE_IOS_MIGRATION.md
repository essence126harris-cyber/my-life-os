# Native iPhone and iPad Migration

## Objective

Deliver My Life OS on iPhone and iPad first, then consider Apple Watch. Preserve the current React application and backend. Use private testing before any App Store release.

## Verified current architecture

- Frontend: React 19, Vite 8, TypeScript.
- Current app has a PWA manifest and service worker.
- Login methods configured: Apple and Google.
- Frontend imports `auth` and `api` from `@appdeploy/client`.
- Backend uses `@appdeploy/sdk`.
- Authenticated workspace is loaded from `GET /api/workspace` and saved with `PUT /api/workspace`.
- Backend stores workspace records by authenticated `userId`.
- Scrapbook media is stored under a per-user path.

## SDK contract findings

The current AppDeploy auth SDK documents:

1. `auth.getUser()` must be awaited on every app startup to restore the signed-in session.
2. `auth.signInWithRedirect()` navigates the current browser tab; code after the call must not be relied on to run.
3. `auth.getUser()` restores redirect results and refreshes expired tokens.
4. `api.*` calls automatically attach the bearer token after session restoration.
5. The documented client contract does not specify a native iOS callback, Universal Link handler, ASWebAuthenticationSession integration, or native token handoff.

## Responsive and PWA audit

Verified in the current source snapshot:
- The document viewport includes `viewport-fit=cover`, supporting safe-area-aware layouts.
- The stylesheet contains responsive breakpoints at 900px, 640px, and 600px.
- The app registers a service worker from `src/main.tsx`.
- The existing automated test definitions cover mobile and desktop viewports, but do not define a dedicated tablet/iPad viewport test.

This is a source audit only. It does not replace visual testing on a physical iPhone and iPad. The iPad-specific layout pass remains open.

## Native authentication decision

Do not assume the browser redirect flow will work inside a WKWebView or a Capacitor wrapper. Before implementing native login, obtain a supported native callback/session contract from the authentication provider/platform. A native proof of concept must verify:

- Apple sign-in on a real iPhone/iPad.
- Google sign-in on a real iPhone/iPad.
- Return from the external authentication user-agent to the app.
- Session restoration after force quit and relaunch.
- Authenticated API calls without exposing tokens to JavaScript logs or app storage.
- Sign-out and account switching.

Until that contract is confirmed, keep the existing web/PWA authentication path intact. Do not introduce an unverified custom token exchange.

## Staged work

### Stage 1 — Native foundation
- Confirm native authentication callback support.
- Select the native shell only after the auth path is validated.
- Preserve AppDeploy as the existing backend.
- Establish a separate iOS build/signing workspace.

### Stage 2 — Feature and data preservation
- Keep the existing workspace schema and feature identifiers.
- Preserve recipes, saved meals, grocery items, bills, planner events, habits, savings, travel, fitness, tarot journal, and trading journal.
- Add migration/version handling before changing persisted data structures.
- Verify media URLs and per-user ownership.
- Test conflict handling before enabling multi-device writes.

### Stage 3 — iPhone/iPad experience
- Test compact iPhone layouts and wide iPad layouts independently.
- Verify navigation, safe areas, keyboard behavior, scrolling, modals, and touch targets.
- Verify offline read access and a safe retry path for pending writes.
- Test install, update, and relaunch behavior.

## Known blocker

A native iOS build and signing operation requires an available macOS/Xcode environment and signing credentials. The current AppDeploy SDK reference alone does not establish a supported native authentication handoff. Do not describe the app as a native iOS build until those checks pass.
