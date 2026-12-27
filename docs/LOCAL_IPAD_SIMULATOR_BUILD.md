# Build My Life OS for the iPad Simulator (local Mac)

This workflow uses the Mac's installed Xcode and does not depend on GitHub-hosted runners.

## Requirements

- macOS with Xcode installed and selected in `xcode-select`
- iOS Simulator runtime installed in Xcode
- Node.js 20+ and npm
- A checkout of branch `native-ipad-private-build`

## Build

From the repository root:

```bash
chmod +x scripts/build-ipad-simulator.sh
./scripts/build-ipad-simulator.sh
```

The script runs the Swift scaffold tests, installs the repository's JavaScript dependencies, builds the **real React/Vite application** into `dist`, adds/synchronizes the Capacitor iOS shell using `capacitor.config.native-dev.ts`, builds an unsigned iOS Simulator app, and packages it under `artifacts/`.

The native development config deliberately uses a distinct bundle ID (`com.essence.mylifeos.dev`) and a local web bundle. It does not set a production server URL or modify the production Capacitor config.

## Install and launch

Boot an iPad simulator in Xcode, then from the repository root run:

```bash
xcrun simctl install booted build/DerivedData/Build/Products/Debug-iphonesimulator/App.app
xcrun simctl launch booted com.essence.mylifeos.dev
```

## Important scope

This produces a simulator build of the current React application inside a native Capacitor WebView. It does **not** by itself migrate features to native Swift, configure Apple/Google sign-in, or validate cloud sync. Those require separate implementation and testing. No App Store signing or production deployment is performed.
