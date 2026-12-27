# Native Single-Profile Decision

Date: 2026-12-27
Branch: native-ipad-private-build
Status: accepted product scope; implementation remains gated by the provider contract.

## Product scope

My Life OS is for one person and one profile in the initial release. The native app does not need profile selection, family/member accounts, shared workspaces, invitations, role management, or multi-user collaboration.

“One profile” means one active personal workspace for the signed-in owner. It does not mean authentication can be skipped, that the device owner is automatically trusted, or that credentials can be shared between the React and native apps without a supported provider contract.

## Initial-release behavior

- Support one signed-in account and one personal workspace.
- Keep the account identity opaque; use the authenticated provider subject as the stable owner key only after the provider contract is verified.
- Do not expose profile switching or multi-account UI in the initial release.
- Provide sign-in, session restoration, and sign-out when a supported native authentication handoff is available.
- Keep local-only use possible while native authentication is unavailable.
- Do not silently merge local device data into a cloud workspace. First cloud connection must present an explicit review/restore decision.
- On sign-out, protect private workspace data: clear in-memory authenticated state and either retain it in an explicitly local-only area or quarantine it. Never attach it to a later account implicitly.

## Architecture constraints

1. **Single profile, not a second identity system.** The existing React/AppDeploy identity and workspace remain authoritative until a documented native contract proves that native sessions resolve to the same server-side user identity.
2. **No improvised token bridge.** Do not copy WebView cookies, inject JavaScript tokens, store bearer/refresh tokens in UserDefaults, or invent an exchange endpoint.
3. **Supabase remains isolated.** The current Supabase native adapter is not proof of AppDeploy identity parity. Do not enable it against production or treat its UUID as interchangeable with AppDeploy's user ID.
4. **No multi-profile product work now.** Keep internal seams testable, but defer account pickers, shared workspaces, member roles, invitations, and collaboration.
5. **Safe local persistence.** Local data must remain clearly identified as device-local until authenticated ownership is established. Do not migrate existing device-local records automatically.
6. **Cloud writes stay blocked.** The current AppDeploy workspace PUT is last-write-wins in the reviewed source. Do not enable native writes until the server has revision/ETag compare-and-swap and conflict handling.

## Release gates

- Obtain AppDeploy's supported iOS authentication/session handoff contract, including callback validation, restore/refresh, logout/revocation, and authenticated API transport.
- Prove that the native session maps to the same AppDeploy user identity as the existing React app.
- Verify one-account workspace isolation with synthetic data.
- Add server-side revision preconditions and explicit 409/412 conflict behavior before native cloud writes.
- Test sign-in cancellation, cold launch, session expiry, sign-out, offline local use, and first-sync review on a physical iPad.
- Keep the existing React app and production backend unchanged until all gates pass.

## Deferred

Multi-profile support, account switching, shared/family workspaces, invitations, role-based permissions, and cross-user sharing are explicitly out of scope for the initial release. Revisit only when the product requires a second person or shared access.
