#!/usr/bin/env bash
set -Eeuo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
PROJECT="$ROOT/ios/NativeApp/MyLifeOSNative.xcodeproj"
DERIVED_DATA="${DERIVED_DATA:-$ROOT/build/NativeDerivedData}"
DESTINATION="${IOS_DESTINATION:-generic/platform=iOS Simulator}"
SCHEME="${IOS_SCHEME:-MyLifeOSNativeApp}"

cd "$ROOT"
echo "== My Life OS native SwiftUI iPad build =="
echo "Project: $PROJECT"
echo "Scheme: $SCHEME"
echo "Destination: $DESTINATION"

command -v xcodebuild >/dev/null || { echo "ERROR: Xcode is required." >&2; exit 1; }
xcodebuild -version
swift --version

echo "== Validate Swift package and data-preservation scaffold =="
swift test --package-path "$ROOT"

echo "== Discover Xcode targets and schemes =="
xcodebuild -list -project "$PROJECT"

echo "== Build native SwiftUI app for iPad Simulator =="
xcodebuild \
  -project "$PROJECT" \
  -scheme "$SCHEME" \
  -destination "$DESTINATION" \
  -configuration Debug \
  -derivedDataPath "$DERIVED_DATA" \
  CODE_SIGNING_ALLOWED=NO \
  build

APP="$DERIVED_DATA/Build/Products/Debug-iphonesimulator/MyLifeOSNativeApp.app"
if [[ ! -d "$APP" ]]; then
  echo "ERROR: Expected native app bundle not found: $APP" >&2
  find "$DERIVED_DATA/Build/Products" -maxdepth 4 -name '*.app' -print || true
  exit 1
fi

mkdir -p "$ROOT/artifacts"
ARCHIVE="$ROOT/artifacts/My-Life-OS-Native-iPad-Simulator.zip"
ditto -c -k --sequesterRsrc --keepParent "$APP" "$ARCHIVE"
echo "BUILD SUCCESS"
echo "App: $APP"
echo "Archive: $ARCHIVE"
