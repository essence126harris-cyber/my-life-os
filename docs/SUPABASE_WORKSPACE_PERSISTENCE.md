# Supabase workspace persistence contract

This contract is for the isolated native-app development project only. It does not authorize production migration or changes to the AppDeploy application.

## Table

`public.workspaces` stores one JSON object per Supabase Auth user:
- `user_id`: primary key and foreign key to `auth.users(id)`
- `data`: complete workspace JSON object (preserves legacy and unknown fields)
- `revision`: monotonically increasing integer, starting at 1
- `updated_at`: server timestamp

RLS is enabled. Authenticated users can select only their own row. Direct client writes are revoked; all writes use the RPC below.

## Write protocol

Call `public.save_workspace(p_data, p_expected_revision)` with the current session:
- New workspace: pass expected revision `0`; the RPC inserts revision `1`.
- Existing workspace: pass the revision last read; the RPC updates only if it still matches and increments it by one.
- A stale revision returns SQLSTATE `40001`. The client must reload and reconcile; it must not retry by replacing the whole workspace blindly.
- The function derives ownership from `auth.uid()`; callers cannot select another user's ID.

The function is SECURITY DEFINER only so it can perform the restricted write after validating the authenticated UID. It uses a fixed search path, fully qualified table references, and is executable only by the authenticated role.

## Development verification checklist

Run these checks against a disposable Supabase project before wiring the app:
1. Unauthenticated RPC call is rejected.
2. User A can read their own workspace; User B cannot read it.
3. User A can create with expected revision 0; returned revision is 1.
4. User A can update with expected revision 1; returned revision is 2.
5. A second update using stale revision 1 fails with SQLSTATE 40001 and leaves stored data unchanged.
6. User B cannot update User A's row through the RPC.
7. Direct INSERT/UPDATE/DELETE from the authenticated client role is denied.
8. Non-object JSON and null data are rejected.
9. Deleting the auth user cascades to the workspace row.
10. Unknown legacy workspace keys survive a read/write round trip unchanged.

Do not run production imports or configure production identity providers as part of these checks.

## Native repository implementation

The native app now includes `SupabaseNativeWorkspaceRepository` behind the `NativeWorkspaceRepository` protocol:
- Reads the authenticated user's row from `workspaces` and decodes the versioned Tasks/Notes snapshot.
- Saves through `save_workspace(p_data, p_expected_revision)`; it does not issue direct table writes.
- Returns the server revision and timestamp after a successful save.
- Uses only the configured project URL and publishable key. Supabase Auth supplies the user's session token to database requests.
- Is created only when both development configuration values are present.

This is a persistence adapter, not yet an automatic sync rollout. The existing `NativeWorkspaceStore` remains local-first and does not silently upload local data. The next integration step is an authenticated sync coordinator that compares local and remote state, explicitly handles first-run/import and stale-revision conflicts, and reports pending/offline changes in the UI. Do not enable automatic first-sync overwrite until conflict UX and merge behavior are tested.

## Native app build configuration

Both Debug and Release app configurations receive `SUPABASE_URL` and `SUPABASE_PUBLISHABLE_KEY` through build settings. Supply these as local/Xcode or CI development build settings; do not commit project-specific credentials. The values are non-secret client configuration, but should still point only to the isolated development project until cutover approval.
