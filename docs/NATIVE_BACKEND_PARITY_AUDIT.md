# Native Backend Parity Audit

Date: 2026-12-27
Branch: native-ipad-private-build
Scope: source-only review; no production connection, credentials, or user data used.

## Executive finding

**The current native scaffold is not yet backend-compatible with the existing React/AppDeploy application. Do not enable native cloud reads or writes.**

The source documentation identifies the current production system of record as:
- React frontend using `@appdeploy/client`
- AppDeploy backend using `@appdeploy/sdk`
- Authenticated workspace endpoints `GET /api/workspace` and `PUT /api/workspace`
- Workspace ownership scoped by the authenticated AppDeploy `userId`
- Scrapbook media stored under a per-user path

The native app source currently contains a separate Supabase implementation:
- `SupabaseNativeAuthentication` constructs a Supabase client and uses `signInWithIdToken` for Apple/Google OIDC.
- `SupabaseNativeWorkspaceRepository` reads a Supabase `workspaces` table and invokes an RPC named `save_workspace`.
- The native repository expects a `data`, `revision`, and `updated_at` row shape and uses a Supabase auth UUID.
- Native project build settings expose `SUPABASE_URL` and `SUPABASE_PUBLISHABLE_KEY` as Info.plist build settings.
- The current React/AppDeploy source contract does not establish that this Supabase project, table, RPC, identity, or media store is the existing production backend.

No source evidence was found in the reviewed files proving that the Supabase schema/RPC is deployed, that it maps to the AppDeploy workspace, or that AppDeploy user identities map safely to Supabase identities. A successful simulator build does not prove any of these.

## Required decision and safety hold

1. Keep the React/AppDeploy app and backend as the system of record.
2. Keep native backend sync disabled. Do not populate Supabase credentials or run live account tests against production.
3. Do not create a second production workspace store or copy user records into Supabase.
4. Before any native cloud integration, obtain a documented, approved bridge/contract that preserves the existing AppDeploy user identity, workspace schema, media ownership, and account isolation.
5. If no supported native AppDeploy session/API contract exists, continue local-only native UI development and use the existing web/PWA for authenticated cloud access. Do not improvise a token exchange or silently switch backends.

## Source files reviewed

- `README.md`
- `docs/NATIVE_IOS_MIGRATION.md`
- `docs/AUTH_WKWEBVIEW_VALIDATION_PLAN.md`
- `ios/NativeApp/MyLifeOSNative.xcodeproj/project.pbxproj`
- `ios/NativeApp/Sources/NativeAuthentication.swift`
- `ios/NativeApp/Sources/SupabaseNativeAuthentication.swift`
- `ios/NativeApp/Sources/NativeRuntimeConfiguration.swift`
- `ios/NativeApp/Sources/SupabaseNativeWorkspaceRepository.swift`
- `ios/NativeApp/Sources/NativeWorkspaceSyncPolicy.swift`
- `ios/NativeApp/Sources/ContentView.swift`

## Next concrete task

Create a source-backed backend contract matrix mapping each native capability to the current AppDeploy API/auth/media contract. Resolve the identity and persistence architecture before implementing or enabling cloud sync. Keep native UI and local-only tests moving independently.
