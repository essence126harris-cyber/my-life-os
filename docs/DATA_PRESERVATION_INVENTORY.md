# My Life OS — Data Preservation Inventory

**Scope:** Read-only source audit of the private `native-ipad-private-build` branch. This document is an inventory and migration guardrail, not a schema change. It does not alter the production app, backend, or user data.

**Audited source files**
- `src/App.tsx` — `Workspace` type, local persistence, cloud synchronization, media handling.
- `backend/index.ts` — authenticated workspace and media API routes.
- `capacitor.config.ts` — current private-shell configuration.
- `docs/NATIVE_IOS_MIGRATION.md` — migration constraints and staged plan.

## 1. Current persisted workspace inventory

The current frontend `Workspace` object contains these top-level fields. Preserve field names and existing nested identifiers during the first native migration; do not silently rename, drop, or reinterpret them.

| Area | Persisted fields |
|---|---|
| Running / races | `races` (race name, date, location, distance, status, registration, goal/finish time, pace, notes) |
| Recipes / meals | `savedRecipes`, `weeklyMeals` (date, slot, recipeId, recipeName) |
| Travel | `trips`, `travelPlaces` (tripId, category, visited, mapsUrl, address) |
| Groceries | `pantry`, `groceryItems` (id, name, category, done) |
| Planner | `tasks`, `schedule`, `events`, `priorities`, `notes` |
| Habits / wellness | `habits` (id, title, done, streak), `water`, `miles` |
| Money | `savings`, `goal`, `bills` (id, name, amount, due, paid, optional frequency/timing) |
| Personal / creative | `zodiac`, `tarotJournal`, `stickers`, `photos` |
| Trading journal | `tradingJournal` (id, date, instrument, account, direction, setup, risk, pnl, notes, checks), `tradingVideos` |
| Presentation / navigation | `theme`, `layout`, `animalPrint`, `widgets`, `navOrder`, `hiddenNav`, `bottom` |
| Sync metadata | `updatedAt` |

The recipe catalog itself is source-controlled in `src/recipeCatalog.ts`; `savedRecipes` and `weeklyMeals` are workspace references and should be retained even if the catalog is reorganized.

## 2. Existing persistence and API behavior

### Local copy
- The app serializes the entire workspace JSON into browser `localStorage`.
- Key format: `life-os-${userId}` for an authenticated account and `life-os-guest` for guest data.
- Each workspace update writes a local copy and updates `updatedAt`.
- Local storage is therefore an important offline copy, but it is browser-origin scoped and is not automatically a native database or a guaranteed cross-install backup.

### Cloud copy
- `GET /api/workspace` is authenticated and reads the record keyed by the authenticated `userId`.
- `PUT /api/workspace` is authenticated and writes the supplied `data` object to the same user-keyed record with a server-side `updatedAt`.
- The backend rejects a missing/non-object data payload and rejects serialized workspace payloads larger than 180,000 characters.
- On load, the frontend compares local and cloud `updatedAt` and chooses the newer copy; when local is newer or cloud is absent, it uploads the chosen copy.
- When offline or a cloud request fails, the frontend falls back to local data and displays an offline/saved status.

### Media
- Photo metadata is stored in the workspace as `Photo { id, path, url, caption }`.
- Image bytes are uploaded separately through authenticated `POST /api/media`; allowed MIME types are JPEG, PNG, and WebP, and the request content string is limited to 650,000 characters.
- Storage paths are user-scoped under `scrapbook/<userId>/`.
- `POST /api/media/urls` resolves signed URLs for up to 30 validated paths; URLs should be treated as refreshable display references, not permanent identifiers.
- `POST /api/media/delete` deletes a validated user-scoped object.
- Cloud workspace sync filters photo records to those with a non-empty `path`; local workspace records can still include the URL and metadata.

## 3. Migration risks identified by source inspection

1. **No explicit workspace schema version is present.** Current loading spreads stored JSON over the seed defaults. A native client needs a versioned migration layer before it writes a changed shape.
2. **Local storage is not a native persistence strategy.** A Capacitor/WKWebView origin or app-shell change can change the storage context. Do not assume the existing browser localStorage will automatically appear in a new native app container.
3. **Last-write-wins is timestamp based.** The current client selects a local or cloud snapshot using `updatedAt`; no field-level merge, server revision, or conflict record is visible in the audited routes. Avoid enabling simultaneous native and web edits until conflict behavior is tested.
4. **Workspace and media are separate writes.** Photo bytes, photo metadata, and workspace sync are not one transaction. A migration must preserve storage paths and verify signed URL refresh. Deletion failures can leave an unreferenced object; do not bulk-delete media as part of migration.
5. **Payload ceiling.** The backend's 180,000-character workspace limit can be reached as the workspace grows. Native migration should not embed image bytes in workspace JSON.
6. **Guest and authenticated namespaces differ.** Do not merge `life-os-guest` into an account automatically without an explicit, reviewable import step.
7. **Default-data enrichment exists.** Loading can add default bills and normalize grocery categories. Preserve existing records and IDs when applying equivalent native defaults; do not overwrite user-entered bill values.

## 4. Required preservation rules for the native client

- Keep the existing backend endpoints and authenticated `userId` ownership model for the first migration.
- Read and retain unknown workspace fields when possible, so a newer web client does not lose data written by an older native client.
- Add an explicit `schemaVersion` in a backwards-compatible envelope or migration metadata only after confirming the server accepts the chosen shape; do not change production data as part of scaffolding.
- Before any native write, fetch the cloud workspace, create a local backup/export, validate JSON decoding, and show a recoverable error rather than replacing an unreadable record with seed data.
- Keep guest data separate. Offer an explicit user-confirmed import only after identity is established.
- Preserve photo `path` values; refresh signed URLs using the existing endpoint. Never treat a signed URL as the media's durable identity.
- Do not delete, compact, or rewrite cloud records during initial read-only validation.
- Do not run native and web write paths concurrently until a conflict test demonstrates safe behavior.

## 5. Next implementation sequence

1. **Read-only native data adapter:** define Codable DTOs for the audited workspace shape, with tolerant decoding for optional/unknown fields. Do not write to the backend yet.
2. **Golden-fixture tests:** create synthetic, non-user test fixtures covering every top-level field, legacy missing optional fields, unknown fields, and photo references. Assert decode/encode round trips preserve values.
3. **Backup and restore tests:** use synthetic data only; verify export, import preview, and failed-decode handling.
4. **Read-only cloud contract test:** after the Mac/Xcode environment is available, authenticate through the approved provider flow and fetch the current user's workspace without writing it.
5. **Conflict and media tests:** only after the authentication handoff is supported; test concurrent edits, offline recovery, signed URL refresh, and failed media deletion.

## 6. Evidence and limitations

This inventory is based on source files in the private GitHub branch and does not inspect production database contents, actual user workspace records, or media objects. It does not prove that every production record matches the current source type. No production data was read or changed. No Xcode build, simulator, or physical-device test was performed in this audit.
