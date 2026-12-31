#!/usr/bin/env bash
set -Eeuo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
PROJECT="$ROOT/ios/NativeApp/MyLifeOSNative.xcodeproj"
DERIVED_DATA="${DERIVED_DATA:-$ROOT/build/NativeDerivedData}"
DESTINATION="${IOS_DESTINATION:-generic/platform=iOS Simulator}"
SCHEME="${IOS_SCHEME:-MyLifeOSNativeApp}"

cd "$ROOT"

if [[ -z "${SUPABASE_URL:-}" || -z "${SUPABASE_PUBLISHABLE_KEY:-}" ]]; then
  echo "ERROR: SUPABASE_URL and SUPABASE_PUBLISHABLE_KEY must be provided to build the native app." >&2
  exit 1
fi

# Keep credentials out of the xcodebuild command line and inject them only into
# the generated app's Info.plist through temporary, private build settings.
BACKEND_XCCONFIG="$(mktemp "${TMPDIR:-/tmp}/mylifeos-supabase.XXXXXX")"
chmod 600 "$BACKEND_XCCONFIG"
printf 'SUPABASE_URL = %s\nSUPABASE_PUBLISHABLE_KEY = %s\n' "$SUPABASE_URL" "$SUPABASE_PUBLISHABLE_KEY" > "$BACKEND_XCCONFIG"
cleanup_backend_config() { rm -f "$BACKEND_XCCONFIG"; }
trap cleanup_backend_config EXIT

write_and_verify_backend_configuration() {
  local plist="$1"
  if [[ ! -f "$plist" ]]; then
    echo "ERROR: App Info.plist not found: $plist" >&2
    return 1
  fi

  # The project uses a checked-in Info.plist with GENERATE_INFOPLIST_FILE=NO.
  # Xcode does not reliably expand xcconfig settings in this file, so write
  # the runtime values into each built product explicitly.
  /usr/libexec/PlistBuddy -c "Set :SUPABASE_URL $SUPABASE_URL" "$plist"
  /usr/libexec/PlistBuddy -c "Set :SUPABASE_PUBLISHABLE_KEY $SUPABASE_PUBLISHABLE_KEY" "$plist"

  local built_url built_key
  built_url="$(/usr/libexec/PlistBuddy -c 'Print :SUPABASE_URL' "$plist")"
  built_key="$(/usr/libexec/PlistBuddy -c 'Print :SUPABASE_PUBLISHABLE_KEY' "$plist")"
  if [[ "$built_url" != "$SUPABASE_URL" || "$built_key" != "$SUPABASE_PUBLISHABLE_KEY" ]]; then
    echo "ERROR: Built app is missing the expected Supabase runtime configuration." >&2
    return 1
  fi
  echo "Supabase runtime configuration verified."
}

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

echo "== Create a clean, temporary iPad Simulator for XCTest =="
command -v xcrun >/dev/null || { echo "ERROR: xcrun is required for simulator tests." >&2; exit 1; }
DEVICE_JSON="$(xcrun simctl list devices available --json)"
SIMULATOR_SPEC="$(python3 -c 'import json,sys; data=json.load(sys.stdin); choices=[(runtime,d) for runtime,group in data.get("devices",{}).items() for d in group if d.get("isAvailable") and d.get("name","").lower().startswith("ipad") and d.get("deviceTypeIdentifier")]; choices.sort(key=lambda x: (("ipad pro" not in x[1]["name"].lower()), ("m4" not in x[1]["name"].lower()), x[1]["name"])); print(choices[0][0]+"|"+choices[0][1]["deviceTypeIdentifier"] if choices else "")' <<< "$DEVICE_JSON")"
if [[ -z "$SIMULATOR_SPEC" ]]; then
  echo "ERROR: No available iPad Simulator device type/runtime was found."
  xcrun simctl list devices available
  exit 1
fi
SIMULATOR_RUNTIME="${SIMULATOR_SPEC%%|*}"
SIMULATOR_DEVICE_TYPE="${SIMULATOR_SPEC#*|}"
SIMULATOR_NAME="MyLifeOS-CI-iPad-$GITHUB_RUN_ID"
DEVICE_UDID="$(xcrun simctl create "$SIMULATOR_NAME" "$SIMULATOR_DEVICE_TYPE" "$SIMULATOR_RUNTIME")"
if [[ -z "$DEVICE_UDID" ]]; then
  echo "ERROR: Could not create a clean iPad Simulator."
  exit 1
fi
cleanup_simulator() {
  xcrun simctl shutdown "$DEVICE_UDID" >/dev/null 2>&1 || true
  xcrun simctl delete "$DEVICE_UDID" >/dev/null 2>&1 || true
  cleanup_backend_config
}
trap cleanup_simulator EXIT
echo "Created clean simulator: $SIMULATOR_NAME ($DEVICE_UDID)"
TEST_DESTINATION="platform=iOS Simulator,id=$DEVICE_UDID"
echo "XCTest destination: $TEST_DESTINATION"

echo "== Run native iPad Simulator XCTest suite =="
mkdir -p "$ROOT/artifacts"
RESULT_BUNDLE="$ROOT/artifacts/MyLifeOSNativeAppTests-${GITHUB_RUN_ID:-local}-${GITHUB_RUN_ATTEMPT:-1}.xcresult"
rm -rf "$RESULT_BUNDLE"
# Boot the clean iPad simulator explicitly before XCTest asks CoreSimulator to install
# and launch the hosted test runner. Keep the result bundle for failure diagnosis.
xcrun simctl boot "$DEVICE_UDID"
xcrun simctl bootstatus "$DEVICE_UDID" -b
xcodebuild -project "$PROJECT" -scheme "$SCHEME" -destination "$TEST_DESTINATION" -configuration Debug -xcconfig "$BACKEND_XCCONFIG" -derivedDataPath "$DERIVED_DATA" -resultBundlePath "$RESULT_BUNDLE" -parallel-testing-enabled NO CODE_SIGNING_ALLOWED=NO test

echo "== Build native SwiftUI app for iPad Simulator =="
xcodebuild -project "$PROJECT" -scheme "$SCHEME" -destination "$DESTINATION" -configuration Debug -xcconfig "$BACKEND_XCCONFIG" -derivedDataPath "$DERIVED_DATA" CODE_SIGNING_ALLOWED=NO build


APP="$DERIVED_DATA/Build/Products/Debug-iphonesimulator/MyLifeOSNativeApp.app"
if [[ ! -d "$APP" ]]; then
  echo "ERROR: Expected native app bundle not found: $APP" >&2
  find "$DERIVED_DATA/Build/Products" -maxdepth 4 -name '*.app' -print || true
  exit 1
fi
write_and_verify_backend_configuration "$APP/Info.plist"

echo "== iPad Simulator launch smoke test =="
echo "Simulator UDID: $DEVICE_UDID"
xcrun simctl boot "$DEVICE_UDID" 2>/dev/null || true
xcrun simctl bootstatus "$DEVICE_UDID" -b
BUNDLE_ID="$(/usr/libexec/PlistBuddy -c 'Print :CFBundleIdentifier' "$APP/Info.plist")"
if [[ -z "$BUNDLE_ID" ]]; then
  echo "ERROR: App bundle identifier is missing." >&2
  exit 1
fi
xcrun simctl install "$DEVICE_UDID" "$APP"
LAUNCH_OUTPUT="$(xcrun simctl launch "$DEVICE_UDID" "$BUNDLE_ID")"
echo "$LAUNCH_OUTPUT"
if [[ -z "$LAUNCH_OUTPUT" ]]; then
  echo "ERROR: Simulator did not report a launched app process." >&2
  exit 1
fi
mkdir -p "$ROOT/artifacts"
xcrun simctl io "$DEVICE_UDID" screenshot "$ROOT/artifacts/My-Life-OS-iPad-Smoke-Test.png"
echo "SIMULATOR LAUNCH SUCCESS: $BUNDLE_ID on $DEVICE_UDID"

mkdir -p "$ROOT/artifacts"
ARCHIVE="$ROOT/artifacts/My-Life-OS-Native-iPad-Simulator.zip"
ditto -c -k --sequesterRsrc --keepParent "$APP" "$ARCHIVE"

echo "== Build unsigned native iPad device app for Sideloadly =="
DEVICE_DESTINATION="${IOS_DEVICE_DESTINATION:-generic/platform=iOS}"
xcodebuild -project "$PROJECT" -scheme "$SCHEME" -destination "$DEVICE_DESTINATION" -configuration Release -xcconfig "$BACKEND_XCCONFIG" -derivedDataPath "$DERIVED_DATA" CODE_SIGNING_ALLOWED=NO build

DEVICE_APP="$DERIVED_DATA/Build/Products/Release-iphoneos/MyLifeOSNativeApp.app"
if [[ ! -d "$DEVICE_APP" ]]; then
  echo "ERROR: Expected iOS device app bundle not found: $DEVICE_APP" >&2
  find "$DERIVED_DATA/Build/Products" -maxdepth 4 -name '*.app' -print || true
  exit 1
fi
DEVICE_BUNDLE_ID="$(/usr/libexec/PlistBuddy -c 'Print :CFBundleIdentifier' "$DEVICE_APP/Info.plist")"
DEVICE_EXECUTABLE="$(/usr/libexec/PlistBuddy -c 'Print :CFBundleExecutable' "$DEVICE_APP/Info.plist")"
if [[ -z "$DEVICE_BUNDLE_ID" || ! -x "$DEVICE_APP/$DEVICE_EXECUTABLE" ]]; then
  echo "ERROR: Device app bundle failed Info.plist or executable validation." >&2
  exit 1
fi
write_and_verify_backend_configuration "$DEVICE_APP/Info.plist"
IPA_STAGE="$ROOT/build/NativeIPAPayload"
IPA="$ROOT/artifacts/My-Life-OS-Native-iPad.ipa"
rm -rf "$IPA_STAGE" "$IPA"
mkdir -p "$IPA_STAGE/Payload"
ditto "$DEVICE_APP" "$IPA_STAGE/Payload/$(basename "$DEVICE_APP")"
ditto -c -k --sequesterRsrc "$IPA_STAGE" "$IPA"
unzip -tq "$IPA"
(cd "$ROOT/artifacts" && shasum -a 256 "My-Life-OS-Native-iPad.ipa" > "My-Life-OS-Native-iPad.ipa.sha256")
echo "DEVICE IPA SUCCESS: $IPA"
shasum -a 256 "$IPA"
echo "Bundle ID: $DEVICE_BUNDLE_ID"

echo "BUILD SUCCESS"
echo "App: $APP"
echo "Archive: $ARCHIVE"
