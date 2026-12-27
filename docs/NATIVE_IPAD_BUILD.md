# Native iPad build

The canonical native build is the SwiftUI Xcode project at `ios/NativeApp/MyLifeOSNative.xcodeproj`.

Run on a Mac with Xcode:

```sh
chmod +x scripts/build-native-ipad.sh
./scripts/build-native-ipad.sh
```

This runs the lossless workspace-payload Swift tests, then builds the SwiftUI app for the iOS Simulator without signing. The resulting app is packaged at `artifacts/My-Life-OS-Native-iPad-Simulator.zip`.

GitHub Actions runs the same script on a hosted macOS runner. A successful simulator build is not an installable signed device build; physical iPad installation requires signing. The current SwiftUI app is still a foundation (Today, tasks, notes, roadmap), not yet the complete React feature set. Native authentication, remote workspace sync, and offline conflict handling remain gated and are not enabled by this build.
