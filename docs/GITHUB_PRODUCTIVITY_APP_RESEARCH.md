# GitHub Research: Native iPad Productivity App Patterns

Research date: 2026-12-26

Purpose: identify reusable architecture and UX patterns for My Life OS. These repositories are references, not code to copy wholesale. Review each repository's current license and dependencies before reusing any code or assets.

## Repositories reviewed

### 1. FreeHabits — https://github.com/jonasgunklach/FreeHabits
- SwiftUI + SwiftData; first-party Apple frameworks; no external dependencies.
- Habit grid/list, flexible schedules, streaks, 30-day stats, month history, reminders, archive, drag reorder, dark mode, onboarding.
- Useful for: Fitness/habit module, reusable cards, completion history, notification behavior, schema migration.
- Limitation: focused habit tracker, not a complete life-management app. README describes license as "as-is for personal use"; verify rights before reuse.

### 2. Task-Board — https://github.com/Rashikapoonacha/Task-Board
- SwiftUI + MVVM + Core Data local source of truth + Firestore remote sync.
- Durable outbox, single SyncEngine actor, retry handling, tombstones, stale-write protection, conflict resolution, and manual two-device tests.
- Useful for: offline-first task/grocery/finance mutation patterns and test cases.
- Limitations stated by project: no authentication, no realtime listeners, no background sync, simple client-clock last-write-wins. Treat as an architecture study, not production-ready sync to transplant.

### 3. Lattice — https://github.com/m1guelpf/Lattice
- Native local-first iOS/iPad/macOS app; SwiftUI with GRDB/SQLite and CloudKit synchronization.
- Local data is fully usable offline; no app server. iPad adapts to keyboard/trackpad.
- Useful for: local-first philosophy, iPad-specific interaction, SQLite + iCloud direction.
- Limitation: knowledge/block note-taking app; custom CloudKit sync implementation is specialized and adds complexity.

### 4. Lazyflow — https://github.com/connectwithprakash/lazyflow
- MIT-licensed open-source calendar-first todo app.
- SwiftUI, Core Data + CloudKit, EventKit calendar integration; quick capture, task planning, focus timer, calendar sync, daily summaries, iPad support.
- Useful for: Planner UX, calendar integration, focus workflows, navigation, and a mature feature organization.
- Limitation: task/planning focused; not a complete personal finance, recipe, grocery, travel, or trading system.

### 5. Local First Notes — https://github.com/gupta29470/local-first-notes
- SwiftUI/SwiftData/CloudKit, clean architecture + MVVM, private CloudKit database, zero third-party dependencies.
- Field-level conflict resolution, attachments, search, tags, widgets, background cleanup, sync status.
- Useful for: journal/notes, attachment model, search, robust conflict resolution and app layering.
- Limitation: notes-specific data model and synchronization.

### 6. Planner365 — https://github.com/kv34dev/Planner365
- Small SwiftUI planner project with calendar, notes, timers and settings.
- Useful for: basic screen decomposition and Xcode project structure.
- Limitation: smaller feature scope and limited evidence of production-grade sync.

## Findings and recommendations for My Life OS

1. **Use one local-first data access boundary.** SwiftUI views should call repositories/use cases, not talk directly to CloudKit or the existing web backend.
2. **Keep local storage authoritative for immediate interaction.** Create/edit/delete must save locally first and remain available after app termination.
3. **Persist pending sync operations.** Use a durable outbox, retry/backoff, deletion tombstones, sync status, and conflict tests.
4. **Separate domain models from storage and remote DTOs.** This will let us migrate the existing AppDeploy data without making SwiftUI depend on its web API shapes.
5. **Use native Apple integrations selectively.** EventKit for calendar access; UserNotifications for reminders; PhotosUI for attachments; WidgetKit only after core flows are stable.
6. **Design for iPad.** Sidebar + detail navigation, adaptive split views, keyboard shortcuts, pointer/trackpad behavior, and generous multi-column layouts.
7. **Keep the visual identity original.** My Life OS dark moody palette, leopard/zebra accents, and serif/handwritten typography should be implemented as our own design system. Do not copy another app's assets or branding.

## Storage decision: refine before implementation

For an iPad-only personal app with a $0/month goal, Apple's local persistence + private CloudKit is the strongest starting direction. Two viable implementations surfaced:
- SwiftData + CloudKit: less custom infrastructure and good fit for a new app.
- GRDB/SQLite + custom CloudKit sync: more control and SQL flexibility, but materially more synchronization engineering.

**Recommended next step:** prototype the SwiftData + CloudKit path first, verify it on the user's free Apple Account/Personal Team and target iPad OS, and test backup/restore and offline behavior. If the data model, query requirements, or migration constraints prove unsuitable, evaluate GRDB/SQLite. Do not promise that CloudKit is a general-purpose server API or that it can transparently replace the existing AppDeploy backend.

The existing production app and backend must remain untouched until a verified migration and rollback plan exists. Preserve the current React app and data. No source code from these public repositories has been copied into My Life OS.
