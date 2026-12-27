# My Life OS Release Checklist

## Current verified baseline

- [x] Private GitHub repository created.
- [x] Production source snapshot copied into the repository.
- [x] Five visual asset files copied.
- [x] AppDeploy production status reports deployment ready.
- [x] Latest AppDeploy validation reports valid source with no frontend or backend errors.
- [x] Existing Apple and Google login methods confirmed.
- [x] PWA manifest and service worker present.

## Required before private native testing

- [ ] Confirm supported native Apple and Google authentication callback/session flow.
- [ ] Build and sign an iOS app with Xcode.
- [ ] Install on a physical iPhone.
- [ ] Install on a physical iPad.
- [ ] Test login, logout, relaunch, and session restoration.
- [ ] Verify workspace read/write for the signed-in user.
- [ ] Verify no cross-account data exposure.
- [ ] Verify offline read behavior and safe sync recovery.
- [ ] Verify all core feature screens and their data.
- [ ] Verify scrapbook media upload, display, and deletion.
- [ ] Test portrait/landscape, keyboard, safe areas, and touch targets.

## Data integrity checks

- [ ] Export or otherwise preserve the current workspace before any schema migration.
- [ ] Never replace a user's workspace with an empty seed/default object.
- [ ] Test older workspace records against any new schema.
- [ ] Test two-device edits and conflict handling.
- [ ] Confirm media paths remain scoped to the authenticated user.

## Release gates

- No production deployment without explicit approval.
- No App Store submission until private-device testing passes.
- No claim of native readiness based solely on a successful web/PWA deployment.
