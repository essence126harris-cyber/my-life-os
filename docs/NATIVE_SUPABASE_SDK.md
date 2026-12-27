# Native Supabase SDK integration

## SDK selection
The iPad app pins the stable Supabase Swift SDK 2.x line (minimum 2.56.0) through Xcode Swift Package Manager. It intentionally does not use the v3 alpha line because the current native CI workflow uses the Xcode 16 generation toolchain; Supabase v3 requires Xcode 26 / Swift 6.2.

Package: https://github.com/supabase/supabase-swift.git
Product: `Supabase`

## Configuration
The app reads two Info.plist values:
- `SUPABASE_URL`
- `SUPABASE_PUBLISHABLE_KEY`

Supply them only for a dedicated development project using local Xcode build settings or a developer-only xcconfig that is not committed. The app must use a publishable key only. Never put a secret/service-role key in the app, repository, CI logs, or chat.

If either value is missing or invalid, `SupabaseNativeAuthentication` cannot be initialized and the app remains disconnected. No production AppDeploy URL is used as a fallback.

## Authentication boundary
`SupabaseNativeAuthentication` implements the shared native authentication protocol:
- restore a previously stored Supabase session using the SDK-managed auth storage;
- sign in with Apple or Google by exchanging a platform-issued OIDC ID token through `signInWithIdToken`;
- observe initial session and subsequent auth changes;
- sign out through the SDK.

The platform UI must obtain the provider token. Apple must use a fresh cryptographic nonce: send the SHA-256 hash to Apple and pass the raw nonce with the ID token to Supabase. Google must pass the ID token returned by the official Google Sign-In SDK. The adapter does not fake a sign-in and will not start provider sign-in without a token.

## Not yet enabled
- No Supabase project URL or publishable key has been configured.
- Apple/Google provider credentials and callback/deep-link configuration are not set.
- No native sign-in UI has been connected to the provider token callbacks.
- No workspace repository is connected to the Supabase RPC yet.
- No data has been copied; AppDeploy production remains untouched.

## Verification still required
The native CI build must resolve the pinned package and compile the adapter. Then, against a disposable development project, test first launch without a session, session restoration, Apple/Google ID-token exchange, cancellation and provider errors, token refresh, sign-out, and account switching. Only after those checks should the workspace repository be wired.
