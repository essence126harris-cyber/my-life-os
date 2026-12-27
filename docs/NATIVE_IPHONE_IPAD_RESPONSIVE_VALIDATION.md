# Native iPhone and iPad Responsive Validation Matrix

Date: 2026-12-27
Branch: native-ipad-private-build
Status: source-backed QA specification; no production app or data touched.

## Scope and current source state

The current native shell is SwiftUI. `ContentView` uses a two-column `NavigationSplitView`, a sidebar `List` with four destinations (Today, Tasks, Notes, Workspace), and a detail region. The detail content is width-constrained to 860 points on Today. Task and note entry use native SwiftUI controls.

This is a responsive starting point, not proof of a finished iPhone experience. The app currently has only four native sample sections; the full My Life OS feature set is not yet migrated. Authentication and cloud sync remain disconnected.

## Platform guidance verified

Apple documents that `NavigationSplitView` collapses into a single navigation stack at narrow sizes such as iPhone and iPad Slide Over. Apple also provides `preferredCompactColumn` to control which column is visible first when collapsed. See:

- https://developer.apple.com/documentation/swiftui/navigationsplitview
- https://developer.apple.com/documentation/technotes/tn3154-adopting-swiftui-navigation-split-view
- https://developer.apple.com/design/human-interface-guidelines/split-views

Apple's split-view guidance recommends using multiple panes in regular-width environments and accounting for narrow, compact, and intermediate iPad window widths. This means simulator compilation alone is not responsive QA.

## Device and window matrix

| ID | Device / environment | Required behavior | Evidence |
|---|---|---|---|
| R1 | iPhone compact portrait | Sidebar and detail collapse into a navigable stack; user can reach all four sections and return to the section list | Simulator screenshot + navigation test |
| R2 | iPhone landscape / wider compact | No clipped navigation, controls, or text; forms remain usable with keyboard visible | Screenshot + keyboard test |
| R3 | iPad portrait regular width | Sidebar and detail remain understandable; detail content uses available width without awkward stretching | Screenshot |
| R4 | iPad landscape regular width | Sidebar remains usable and detail content is centered/constrained; no excessive whitespace in forms | Screenshot |
| R5 | iPad Slide Over / narrow window | Split view collapses cleanly; back navigation returns to the sidebar | Screenshot + navigation test |
| R6 | iPad Stage Manager / resized window | At intermediate widths, sidebar and detail remain legible; no overlapping or clipped content | Three window-width screenshots |
| R7 | iPad external keyboard | Tab/focus order is logical; Return submits task entry; Escape/back behavior is predictable where supported | Manual test record |
| R8 | Dynamic Type / accessibility text | Larger text does not truncate section names, task titles, notes, or primary actions | Accessibility-size screenshots |
| R9 | Safe areas and device rotation | Content does not sit under system bars, camera housing, or home indicator; state survives rotation | Portrait/landscape screenshots |
| R10 | Touch and pointer | Controls have comfortable touch targets and remain operable with pointer/trackpad | Manual test record |

## Required navigation behavior

1. Keep the current four-section selection model as the initial shell; do not introduce a second navigation architecture during this pass.
2. Evaluate binding `NavigationSplitView`'s `preferredCompactColumn` so compact devices consistently open on the intended destination and the back action returns to the sidebar.
3. On regular iPad widths, keep the sidebar visible by default unless a documented user preference says otherwise.
4. Preserve selected section when rotating or resizing the window.
5. Confirm every section can be reached from both compact and regular layouts.

## Screen-level checks

- Today: summary cards wrap or stack without horizontal scrolling; text remains readable at compact widths.
- Tasks: task entry field and add button remain visible with the keyboard; long task names wrap; swipe/delete remains discoverable and accessible.
- Notes: multiline editor expands vertically; save action remains reachable while editing; long notes scroll without clipping.
- Workspace: planned-area rows wrap and remain readable; status labels do not collide with icons.
- All screens: scrolling is vertical where expected; no fixed-width layout forces horizontal scrolling on iPhone.

## Automated test plan

Add UI tests after a runnable Xcode/iOS simulator environment is available:

- Launch on a compact iPhone simulator and assert the sidebar destinations can be opened and returned from.
- Launch on iPad portrait and landscape and assert the selected destination remains visible.
- Resize iPad window through narrow/intermediate/regular widths and assert no navigation destination becomes unreachable.
- Enter a long task title and multiline note; assert controls remain hittable and content is scrollable.
- Rotate during task/notes navigation and assert selected section and unsaved input behavior are intentional.
- Run accessibility audit for labels, identifiers, Dynamic Type and contrast.

Tests must use synthetic/local records only. Do not connect AppDeploy, Supabase, production authentication, or production workspace data for layout tests.

## Acceptance gate

Responsive migration is not complete until R1-R10 have recorded results on iPhone and iPad simulators and a physical iPhone/iPad smoke test has been completed. Record device model, OS version, app commit SHA, window size/orientation, test ID, result, and screenshot path. Do not claim physical-device validation based on simulator results.

## Current blockers

- The latest branch-head workflow run for commit `035e1ba8813fac4e644e263f102c8c33949d1d4b` was cancelled before any build steps ran.
- The prior full native Xcode build #40 for commit `b35d21a38356dbd55b465ebb23779ced62ad59da` succeeded, but it predates the current documentation-only head.
- No connected local Mac or physical iPhone/iPad session is available in this run. A new iOS simulator run must be started and observed before this responsive matrix can be marked tested.

No app source, production backend, deployment, AppDeploy credits, or user workspace data were changed by this QA specification.
