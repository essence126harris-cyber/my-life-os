# My Life OS — Supabase Migration Plan

Status: approved target architecture; no Supabase project created, no production data copied, and no production app/backend changed.

## Target
Use Supabase for the native iPad app's authentication and cloud data layer. Keep the current AppDeploy React app and backend running unchanged during development and migration.

## Why Supabase
- Official Supabase Swift SDK supports SwiftUI/iOS.
- Native Apple sign-in uses AuthenticationServices and exchanges the provider ID token through Supabase Auth.
- Native Google sign-in uses GoogleSignIn-iOS and exchanges its ID token through Supabase Auth.
- Supabase Swift supports OAuth with ASWebAuthenticationSession, session restoration, and deep-link handling.
- PostgreSQL Row Level Security (RLS) provides per-user data isolation.

References:
- https://supabase.com/docs/guides/getting-started/quickstarts/ios-swiftui
- https://supabase.com/docs/reference/swift/v3/auth-signinwithidtoken
- https://supabase.com/docs/reference/swift/v3/auth-signinwithoauth
- https://supabase.com/docs/guides/auth/social-sign-in/auth-apple
- https://supabase.com/docs/guides/auth/social-sign-in/auth-google

## Migration phases

### Phase 0 — Freeze and inventory
- Keep all work on `native-ipad-private-build`.
- Do not edit production React or AppDeploy backend.
- Inventory existing workspace fields and media references.
- Capture a read-only export and record counts/checksums before any migration.
- Preserve original user IDs as an explicit legacy mapping; never assume AppDeploy IDs equal Supabase Auth UUIDs.

### Phase 1 — Supabase project and schema
- Create a separate development Supabase project (not production).
- Configure Apple and Google providers using owner-controlled Apple Developer and Google Cloud credentials.
- Register the development bundle ID and callback/deep-link URLs.
- Add schema migrations to source control.
- Store workspace payloads in a user-owned table initially to preserve unknown fields; normalize domains only after parity tests.
- Enable RLS and deny access unless `auth.uid() = user_id`.
- Use only the publishable key in the app. Never embed a service-role key.

### Phase 2 — Native auth
- Add official `supabase-swift` package to the Xcode app target.
- Implement Sign in with Apple using AuthenticationServices and nonce validation, then `signInWithIdToken`.
- Implement Google Sign-In using GoogleSignIn-iOS and exchange the ID token with Supabase Auth.
- Await Supabase auth initialization on launch; observe auth state changes.
- Keep sessions in SDK-managed secure storage; implement logout and account switching.
- Test cancelled, denied, expired, revoked, and restored sessions.

### Phase 3 — Data layer and compatibility
- Build a repository abstraction so SwiftUI views do not depend on backend implementation details.
- Add per-user local cache; never display one account's cached data to another.
- Preserve existing workspace JSON field names, identifiers, unknown fields, and media references during first migration.
- Use revision/version compare-and-swap for writes. Resolve conflicts explicitly; do not silently replace newer data.
- Queue offline changes as operations with stable IDs; do not blindly replay whole-workspace overwrites.
- Keep attachments in private storage buckets with RLS and signed URLs.

### Phase 4 — Shadow migration and validation
- Use dedicated test identity and synthetic workspace first.
- Export source workspace read-only, transform deterministically, import into development Supabase.
- Compare object counts, stable IDs, field-level hashes, and media references.
- Test create/update/delete, offline changes, reconnection, account switching, and conflict handling.
- Run native and existing web app side-by-side; no production writes during shadow testing.

### Phase 5 — Controlled cutover (future approval required)
- Only after acceptance tests pass, plan a user-visible migration and final verified backup.
- Do not cut over the web app automatically. Decide separately whether it remains on AppDeploy or later adopts Supabase.
- Require explicit owner approval before production data transfer, provider configuration change, DNS change, or production deployment.
- Maintain rollback path and retain original AppDeploy workspace until parity and recovery are proven.

## Required owner setup later
1. Create/own a Supabase organization and development project.
2. Configure Apple and Google provider credentials in their dashboards; never send secrets in chat.
3. Add app bundle ID and redirect configuration.
4. Provide non-secret project URL and publishable key through secure project configuration.

## Not yet done
- No Supabase account or project created.
- No credentials or provider secrets configured.
- No AppDeploy data copied.
- No production code, users, or backend settings changed.
