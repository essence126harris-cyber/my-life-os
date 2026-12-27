#!/usr/bin/env bash
set -Eeuo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

CONFIG="capacitor.config.native-dev.ts"
DERIVED_DATA="${DERIVED_DATA:-$ROOT/build/DerivedData}"
SCHEME="${IOS_SCHEME:-App}"
DESTINATION="${IOS_DESTINATION:-generic/platform=iOS Simulator}"

echo "== My Life OS native iPad simulator build =="
echo "Repository: $ROOT"
echo "Configuration: $CONFIG"
echo "Production app/backend will not be modified."

command -v xcodebuild >/dev/null || { echo "ERROR: Xcode command-line tools not found." >&2; exit 1; }
command -v node >/dev/null || { echo "ERROR: Node.js not found." >&2; exit 1; }
command -v npm >/dev/null || { echo "ERROR: npm not found." >&2; exit 1; }

echo
echo "== Toolchain =="
xcodebuild -version
node --version
npm --version
swift --version

echo
echo "== Native scaffold tests =="
swift test --package-path "$ROOT"

echo
echo "== Install JavaScript dependencies =="
if [[ -f package-lock.json ]]; then
  npm ci
else
  npm install
fi
npm install --save-dev @capacitor/ios@^7.4.3

echo
echo "== Build the actual React application =="
npm run build

echo
echo "== Prepare Capacitor iOS project =="
if [[ ! -d ios/App/App.xcodeproj ]]; then
  npx cap add ios --config "$CONFIG"
fi
npx cap sync ios --config "$CONFIG"

PROJECT="$ROOT/ios/App/App.xcodeproj"
if [[ ! -d "$PROJECT" ]]; then
  echo "ERROR: Capacitor did not create $PROJECT" >&2
  exit 1
fi

echo
echo "== Build unsigned iOS Simulator app =="
xcodebuild \
  -project "$PROJECT" \
  -scheme "$SCHEME" \
  -destination "$DESTINATION" \
  -configuration Debug \
  -derivedDataPath "$DERIVED_DATA" \
  CODE_SIGNING_ALLOWED=NO \
  build

APP="$DERIVED_DATA/Build/Products/Debug-iphonesimulator/App.app"
if [[ ! -d "$APP" ]]; then
  echo "ERROR: Build completed without expected app bundle: $APP" >&2
  exit 1
fi

mkdir -p "$ROOT/artifacts"
ARCHIVE="$ROOT/artifacts/My-Life-OS-iPad-Simulator.zip"
ditto -c -k --sequesterRsrc --keepParent "$APP" "$ARCHIVE"

echo
echo "BUILD SUCCESS"
echo "Simulator app: $APP"
echo "Archive: $ARCHIVE"
echo "Install on a booted simulator with:"
echo "xcrun simctl install booted \"$APP\""
echo "Launch with:"
echo "xcrun simctl launch booted com.essence.mylifeos.dev"
