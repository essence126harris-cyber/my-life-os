# Native Workspace Account Lifecycle Contract

Status: design gate; no authentication provider is connected to the native UI.

## Source-verified current state

- `ContentView` constructs one `NativeWorkspaceStore()` with `@StateObject` and injects it into the workspace screens.
- `NativeWorkspaceStore` loads its tasks and notes once during initialization.
- The store accepts a `NativeWorkspaceAccountNamespace`, but its namespace and storage keys are immutable for that instance.
- The UI currently labels the workspace as a development-only, on-device workspace and shows “Backend disconnected”.
- No native sign-in, sign-out, or authenticated-subject observer is present in the inspected app entry point or `ContentView`.
- Account namespace tests prove distinct storage keys and no automatic adoption of legacy device-local records. These tests do not yet prove live account switching.

## Required lifecycle contract (before wiring authentication)

1. **Unauthenticated startup:** create only the existing device-local development store. Do not infer an account.
2. **Authenticated startup:** accept a stable, opaque subject identifier from the approved auth adapter. Reject missing, empty, email-like, or otherwise unsafe identifiers. Never use email as the storage identity.
3. **Account transition:** stop mutations, detach the old store from the view tree, release its in-memory state, then create a new store scoped to the new subject. Do not copy, merge, or migrate data between namespaces.
4. **Sign-out:** detach the account store and return to an explicitly unauthenticated state. Do not silently expose the prior account's data through the device-local namespace.
5. **Auth refresh:** a token refresh for the same stable subject must not change the workspace namespace or clear local data.
6. **Auth failure / unknown identity:** fail closed; show no account workspace and do not fall back to shared device-local keys.
7. **Cloud sync:** remains disabled until AppDeploy's supported native auth/session contract and existing workspace API identity mapping are source-verified.

## Acceptance tests required

- A starts, adds a task; sign out; B signs in; B cannot see A's tasks or notes.
- B signs out; A signs in again; A's own local namespace is restored.
- Missing/invalid subject cannot read or write either account or legacy keys.
- Same subject after token refresh resolves to the same namespace.
- Sign-out clears visible in-memory tasks and notes before another identity can render.
- App relaunch with no valid session never displays the last account's workspace.
- Legacy `native-dev.*` records remain byte-for-byte untouched; no automatic adoption or deletion.

## Implementation gate

Do not implement a mutable account switcher or connect an auth SDK until the native authentication provider is selected and its stable subject contract is documented. The current store is initialized once and is not designed for in-place identity changes; prefer replacing the store instance at an explicit auth-state boundary rather than mutating namespace keys on a live store.

## Safety boundary

This document changes no production code, backend configuration, credentials, user records, or workspace data. It is a native migration design artifact only.
