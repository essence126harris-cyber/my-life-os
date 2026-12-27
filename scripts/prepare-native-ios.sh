#!/bin/bash
set -euo pipefail

REPO_DIR="${HOME}/My-Life-OS-native"
BRANCH="native-ipad-private-build"
REPO_URL="https://github.com/essence126harris-cyber/my-life-os.git"

echo "== My Life OS: private native iPad setup =="

if ! command -v xcodebuild >/dev/null 2>&1; then
  echo "Xcode is not installed or its command-line tools are not selected."
  echo "Install Xcode from the Mac App Store, open it once, accept the license, then run this script again."
  exit 1
fi

if ! command -v node >/dev/null 2>&1 || ! command -v npm >/dev/null 2>&1; then
  echo "Node.js 20+ and npm are required. Install the current Node.js LTS, then run this script again."
  exit 1
fi

echo "Xcode:"
xcodebuild -version
echo "Node:"
node --version

if [ -d "$REPO_DIR/.git" ]; then
  git -C "$REPO_DIR" fetch origin "$BRANCH"
  git -C "$REPO_DIR" checkout "$BRANCH"
  git -C "$REPO_DIR" pull --ff-only origin "$BRANCH"
else
  git clone --branch "$BRANCH" "$REPO_URL" "$REPO_DIR"
fi

cd "$REPO_DIR"
npm install

# The app is served from its existing private AppDeploy URL in the native WKWebView.
# A minimal local web root satisfies Capacitor's sync step; it is not the app UI.
mkdir -p dist
cat > dist/index.html <<'HTML'
<!doctype html><html><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"></head><body></body></html>
HTML

npm install @capacitor/ios@^7.4.3
if [ ! -d ios/App ]; then
  npx cap add ios
fi
npx cap sync ios

echo "Opening the native iOS project in Xcode..."
open ios/App/App.xcodeproj

echo
echo "In Xcode: select the App target > Signing & Capabilities > choose your Personal Team."
echo "Connect the iPad, select it as the run destination, then press Run."
echo "This uses free personal signing; Apple may require periodic re-signing."
