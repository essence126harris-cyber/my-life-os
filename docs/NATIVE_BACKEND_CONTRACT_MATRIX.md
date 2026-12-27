# Native Backend Contract Matrix

Date: 2026-12-27
Branch: native-ipad-private-build
Status: source-backed planning artifact; no live requests, credentials, or user records used.

## Decision summary

The React/AppDeploy stack remains the system of record. The native app must not enable Supabase reads or writes as a substitute: the repository contains a Supabase client, a `workspaces` table query, and a `save_workspace` RPC, but the reviewed React contract does not establish that these are connected to the existing AppDeploy identity, workspace store, or media store.

Until a documented identity-preserving AppDeploy native contract exists, keep native workspace operations local-only and keep authenticated cloud access in the existing React/PWA path. Do not configure production Supabase credentials, copy workspace records, or implement a custom token bridge.

## Contract matrix

| Capability | Existing React/AppDeploy contract verified in repository docs | Native implementation observed | Gap / safe next action |
|---|---|---|---|
| Provider sign-in | Apple and Google configured; client awaits `auth.getUser()` at startup; `auth.signInWithRedirect()` navigates the current browser tab | Provider-neutral `NativeAuthentication` boundary plus a separate Supabase OIDC implementation | AppDeploy native callback/session handoff is undocumented in reviewed source. Keep native auth unavailable until official support and callback behavior are verified. Do not assume WKWebView redirect support. |
| Session restore / refresh | `auth.getUser()` restores redirect results and refreshes expired tokens | Supabase session restore reads Supabase auth session | Different session issuer and identity namespace. No evidence of AppDeploy-to-Supabase identity equivalence. Keep these session stores isolated. |
| Workspace read | Authenticated `GET /api/workspace`; backend scopes by AppDeploy `userId` | Supabase `workspaces` table filtered by Supabase UUID `user_id`; expects `data,revision,updated_at` | API, schema, ownership and identity are not equivalent by evidence. Do not route native reads to Supabase or invent a new AppDeploy client adapter. |
| Workspace write | Authenticated `PUT /api/workspace`; bearer token attached by AppDeploy client after session restoration | Supabase RPC `save_workspace` with `p_data`, `p_expected_revision`; expects saved row response | RPC existence/authorization/schema and conflict semantics are unverified against production. Keep writes disabled. |
| Workspace shape | Existing app workspace is a user-scoped object; migration docs enumerate existing feature keys and require unknown keys retained | Native sample snapshot currently models only tasks and notes; separate payload scaffold preserves JSON fields | Do not map production workspace into the narrow sample snapshot. Use the lossless payload envelope and add field mappings only after source audit and round-trip fixtures. |
| Media / scrapbook | Media stored under a per-user path in existing backend | No matching AppDeploy native media adapter established by reviewed native source | Preserve existing media URLs and owner scoping. No uploads/deletes until supported upload/read/delete contract is documented. |
| Offline / conflict | Existing backend contract documents GET/PUT; detailed cross-device conflict semantics not established here | Local tasks/notes UserDefaults store and pure revision policy exist | Keep local-only data clearly separated from server state. Before enabling sync, specify conflict UI, retry/idempotency, backup/export and two-device tests. |
| Account switching | Server workspace is scoped to authenticated AppDeploy userId | Supabase auth uses a different UUID; local store currently has no account partition | Must prove logout clears or partitions local account data and that account B cannot see account A data before any sync enablement. |

## Source evidence reviewed

- `docs/NATIVE_IOS_MIGRATION.md`: React 19/Vite/TypeScript, AppDeploy client/backend, Apple/Google sign-in, `GET /api/workspace`, `PUT /api/workspace`, AppDeploy `userId` ownership, per-user scrapbook media, documented SDK session behavior and missing native callback contract.
- `docs/AUTH_WKWEBVIEW_VALIDATION_PLAN.md`: synthetic-account-only validation matrix, no token logging/injection, no custom exchange, gates for callback, lifecycle and account isolation.
- `ios/NativeApp/Sources/NativeAuthentication.swift`: provider-neutral interface and safe unconfigured implementation.
- `ios/NativeApp/Sources/SupabaseNativeAuthentication.swift`: Supabase OIDC sign-in and Supabase session restore.
- `ios/NativeApp/Sources/SupabaseNativeWorkspaceRepository.swift`: Supabase `workspaces` table read and `save_workspace` RPC.
- `ios/NativeApp/Sources/NativeWorkspaceStore.swift`: local UserDefaults task/note store, not a production workspace adapter.
- `ios/NativeApp/Sources/NativeWorkspaceSyncPolicy.swift`: pure first-sync/revision decision logic.
- `ios/NativeApp/MyLifeOSNative.xcodeproj/project.pbxproj`: Supabase package linked to native target; development bundle identifier and Supabase Info.plist build settings.

## Required gates before cloud integration

1. **Provider contract:** obtain official AppDeploy documentation or written provider confirmation for iOS authentication, callback/deep-link handling, refresh, logout, and secure session handoff. Explicitly determine whether WKWebView is supported or whether a system authentication session is required.
2. **Identity contract:** prove the native session resolves to the same server-side AppDeploy user identity as the React app. Never infer equivalence from matching email addresses.
3. **Workspace contract:** document request/response schema, authorization, revision/ETag behavior, conflict responses, and error semantics for GET and PUT.
4. **Media contract:** document upload, download, delete, URL lifetime, and per-user path authorization.
5. **Isolation contract:** use two synthetic accounts to prove read/write isolation, account switching, logout cleanup, and no cross-account cache leakage.
6. **Preservation contract:** use fixtures containing every audited workspace key plus unknown fields, large integers, nulls, booleans, nested arrays/objects and media references. Require exact round-trip preservation before migration.
7. **Physical-device validation:** run signed builds on an iPhone and iPad after the supported signing environment and device pairing are available.

## Work allowed while blocked

- Continue native UI layout, navigation, accessibility, safe-area, keyboard and responsive tests using synthetic/local data.
- Keep the existing React/PWA authentication and backend unchanged.
- Add tests for lossless payload handling and account-partitioning logic without real credentials.
- Prepare an AppDeploy API contract request/checklist; do not guess SDK methods or call undocumented endpoints.

## Explicit non-goals

- No Supabase production provisioning or migration.
- No duplicate workspace database.
- No production API writes or media changes.
- No custom token exchange, cookie copying, or JavaScript token injection.
- No AppDeploy deployment or production source edits.
