# My Life OS — Native iPad Product Plan

## Product decisions (approved 2026-12-27)

- Scope: complete life-management feature set.
- Primary visual direction: dark, moody, eclectic; leopard/zebra accents; blush pink and warm neutral highlights; elegant serif plus playful handwritten typography.
- Offline: full offline access with automatic synchronization when connectivity returns.
- Initial platform: iPad only. Do not scope iPhone, Apple Watch, App Store, or public distribution into the first release.
- Priority: build the complete foundation in a logical sequence.
- Preserve the current React app, AppDeploy backend, authenticated workspace, media, and existing user data. Do not deploy to production or change production data without explicit approval.

## Product promise

A private, iPad-first personal operating system that brings daily planning, household management, finances, meals, fitness, travel, trading journaling, and personal reflection into one coherent app.

## Information architecture

1. Home — date and greeting, daily schedule, top three priorities, tasks, habit tracker, monthly calendar, savings progress, upcoming bills, water tracker, fitness snapshot, quote, quick notes, and weather.
2. Planner — month/week/day views, events, tasks, reminders, recurring items, and calendar integration.
3. Meals & Groceries — recipe library (initial target: 300 recipes), recipe search and filters, weekly meal selection, non-repeating meal suggestions, grocery lists, quantities/categories, and Kroger integration with review-before-cart-write.
4. Finances — bills and due dates, payment status, budget, account allocations, savings goals, and progress.
5. Fitness — running log, mileage, training plans, race countdowns, workouts, and progress.
6. Travel — trip countdowns, itineraries, budgets, packing lists, and saved travel details.
7. Trading Journal — manual trade records, screenshots, setup tags, risk/reward, performance summaries, and lessons learned. This is a journal only; it must not connect to or control the separate trading bot.
8. Journal & Notes — daily entries, reflections, quick notes, and searchable saved ideas.
9. Daily Inspiration — Virgo horoscope, tarot journal/card, and daily motivational quote.
10. Settings — account, appearance, notifications, integrations, data export, privacy, and sync status.

## Design system

- Default to a dark theme with high-contrast readable surfaces.
- Use leopard and zebra patterns as controlled accents on headers, widget frames, and selected decorative elements; do not place busy patterns behind body text.
- Use blush pink for selected states and emphasis, supported by charcoal, espresso, taupe, and warm cream.
- Pair a readable serif display face with a restrained handwritten accent face and a highly legible body face.
- Define reusable spacing, typography, color, corner-radius, elevation, icon, and component tokens before feature screens.
- Design for iPad landscape and portrait, split-view/resizing where practical, keyboard, pointer, touch, safe areas, and accessible text sizing.

## Native architecture direction

- Build the production interface in SwiftUI for iPad.
- Reuse the existing AppDeploy backend and authenticated per-user workspace where supported; do not duplicate or replace backend records casually.
- Introduce a typed domain/repository layer between SwiftUI screens and remote APIs.
- Store app data locally using a durable on-device database (evaluate SwiftData versus SQLite based on schema and migration needs).
- Add an outbox for pending writes, retry with backoff, idempotency keys, per-record version/timestamps, and explicit conflict resolution.
- Cache images/media safely and retain per-user ownership boundaries.
- Never store credentials or bearer tokens in plaintext app data or logs; use supported platform authentication/session mechanisms.
- Keep the current React app as the working production experience until the native app passes release gates.

## Offline-first requirements

Full offline means:
- Previously synchronized core data remains readable without a network.
- Create, edit, and delete operations are saved locally immediately.
- Pending mutations are queued and visibly marked as waiting to sync.
- Sync resumes automatically when connectivity returns.
- Retries are safe and idempotent; duplicate writes are prevented.
- Conflicts are detected and handled deliberately rather than silently overwriting newer data.
- Users can see last successful sync, pending changes, and sync errors.
- First login, initial data download, external sign-in, live weather, Kroger catalog/cart, and other remote-only services may require connectivity; communicate this clearly.
- Do not claim full offline capability until airplane-mode tests and conflict/recovery tests pass.

## Authentication and integration gates

The current web SDK documents redirect-based sign-in but does not establish a native iOS callback/token handoff. Before relying on native Apple or Google login, validate a supported native authentication flow on a physical iPad. Do not invent a token exchange or expose tokens to JavaScript logs/storage.

External services:
- Apple Calendar: explicit permission and clear import/write behavior.
- Notifications: local reminders first; remote push only if supported and needed.
- Kroger: use authorized OAuth and review/confirm before cart writes.
- Weather and horoscope: cache the last successful result; refresh online.
- Trading bot: remain completely separate.

## Delivery phases and acceptance gates

### Phase 1 — Product and technical foundation
Deliver: approved information architecture, design tokens, domain model, data inventory, API/auth contract, offline/sync design, and risk register.
Gate: existing production data and feature coverage are mapped; no destructive migration assumptions.

### Phase 2 — Native app foundation
Deliver: SwiftUI iPad project, app navigation shell, theme system, authentication proof of concept, local persistence, repository layer, sync engine skeleton, and diagnostics.
Gate: signed app launches on the physical iPad; login/session restoration is proven; local data survives force quit.

### Phase 3 — Core life management
Build: Home, Planner, Finances, Meals, and Groceries.
Gate: create/read/update/delete, scrolling, filtering, reminders, and data preservation tests pass; offline edits queue and recover correctly.

### Phase 4 — Lifestyle modules
Build: Fitness, Travel, Trading Journal, Journal & Notes, and Daily Inspiration.
Gate: all module data persists, searches correctly, and respects offline/sync behavior.

### Phase 5 — Native iPad integrations
Build: Apple Calendar integration, notifications, share/import flows, media caching, and supported external integrations.
Gate: permissions, denied-permission states, offline behavior, and recovery are tested.

### Phase 6 — Quality, migration, and private release
Deliver: iPad portrait/landscape QA, accessibility pass, performance tuning, backup/export, migration verification, and private install guide.
Gate: no critical data-loss, authentication, privacy, or sync defects; production React app remains available as rollback until acceptance.

## Explicit non-goals for first release

- iPhone and Apple Watch versions.
- Public App Store release or TestFlight distribution.
- Replacing the existing backend without evidence it is necessary.
- Connecting the trading journal to the separate automated trading bot.
- Claiming the existing Capacitor remote-WebView shell is the completed SwiftUI app.

## Current status

- Product decisions: approved.
- Existing React/AppDeploy architecture: source-audited at a high level.
- Temporary Capacitor setup branch exists for installation/build exploration, but it is not the final native SwiftUI architecture.
- Xcode installation on the user's Mac: in progress.
- SwiftUI implementation, native authentication, offline database/sync, and physical-iPad validation: not yet completed.
