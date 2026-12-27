# Local Mac Compatibility and Remote Native Build Plan

Date: 2026-12-27
Branch: native-ipad-private-build
Status: source-verified environment assessment; no production app or data touched.

## User-side environment verified

The attached About This Mac screenshot shows:
- MacBook Air (Retina, 13-inch, 2019)
- 1.6 GHz dual-core Intel Core i5
- 8 GB memory
- macOS Sonoma 14.8.10
- Xcode 16.2 (16C5032a)

The connected device screenshot shows:
- iPad model identified by Xcode as iPad
- iPadOS 27.0.1 (24A446)
- Xcode detects the device, but reports that the developer disk image cannot be mounted because the required device-support variant is missing.

Do not record device serial numbers or UDIDs in this document.

## Compatibility findings

Apple's current Xcode system requirements list Xcode 27.3 as requiring macOS Tahoe 26.6 or later and providing iPadOS 27.3 device support. Apple's Xcode 27 release notes also state that Xcode 27 runs only on Apple silicon Macs.

Apple's official macOS Sequoia compatibility list excludes the 2019 MacBook Air; the official macOS Tahoe compatibility list also excludes it. Therefore this Mac cannot officially install the macOS generation required by Xcode 27, and its current Xcode 16.2 cannot mount the iPadOS 27.0.1 developer image. Do not attempt an unsupported macOS patch as part of this project.

References:
- https://developer.apple.com/xcode/system-requirements/
- https://developer.apple.com/documentation/xcode-release-notes/xcode-27-release-notes
- https://support.apple.com/en-ph/120282
- https://support.apple.com/en-la/122867

## Existing remote build path

The repository already has `.github/workflows/native-ipad-build.yml` and `scripts/build-native-ipad.sh`.

Verified workflow behavior:
- Triggered manually or by relevant changes on `native-ipad-private-build`.
- Uses a GitHub-hosted `macos-15` runner.
- Runs the Swift package tests and Xcode XCTest suite.
- Builds an iOS Simulator app with `CODE_SIGNING_ALLOWED=NO`.
- Installs and launches the app in an iPad Simulator and captures a screenshot.
- Uploads a simulator artifact; it is not a signed physical-device IPA.

GitHub currently documents an `xcode-27` hosted runner label on Apple silicon for standard macOS runners. For private repositories, GitHub-hosted macOS jobs draw from included compute usage and are charged at the applicable per-minute rates. Changing the existing workflow to that label must be an explicit cost decision; do not change it or trigger extra builds just to experiment.

Reference:
- https://docs.github.com/en/actions/reference/runners/github-hosted-runners

## Safe path forward

1. Keep source changes and automated simulator testing in the existing private GitHub branch.
2. Keep the current workflow unchanged until a deliberate decision is made about the cost of an Xcode 27 runner.
3. If Xcode 27 CI is authorized later, use a separate manually triggered compatibility workflow or an explicitly reviewed workflow change; preserve the existing Xcode 16.4-era simulator baseline and do not make the newer runner a production deployment path.
4. Treat a successful simulator build as simulator evidence only. It does not prove that the physical iPad can be installed, signed, or debugged.
5. Before physical installation, separately validate a supported signing and provisioning route, including Apple Account/team access and the target device's registration or distribution eligibility. Never put signing certificates, private keys, provisioning profiles, or tokens in source control.
6. Do not connect production AppDeploy authentication or workspace data for layout tests. Continue using synthetic/local records until native authentication, account isolation, and sync gates pass.

## Current blockers and non-goals

- Physical iPadOS 27 debugging from the user's 2019 Intel MacBook Air is blocked by Apple's Xcode/macOS/hardware requirements.
- The user has said a new computer is not affordable; do not make purchasing hardware a prerequisite for continuing source work.
- No current-turn physical-device install, signing, provisioning, or native authentication test was performed.
- No GitHub Actions workflow was triggered by this documentation task.
- No AppDeploy credits were used; no production source, backend, deployment, or user workspace data was changed.

## Next engineering task

Continue with source-level native authentication and workspace-isolation validation scaffolding, then use the existing simulator CI for regressions. Revisit physical-device signing only when a verified, affordable compatible build/signing route is available.
