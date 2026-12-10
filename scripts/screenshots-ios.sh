#!/usr/bin/env bash
# Builds the iOS catalog, runs it in a simulator and saves README screenshots to docs/images/.
# Usage: scripts/screenshots-ios.sh [simulator-udid]
set -euo pipefail
cd "$(dirname "$0")/.."

UDID="${1:-$(xcrun simctl list devices available -j | python3 -c "import json,sys; d=json.load(sys.stdin)['devices']; print(next(x['udid'] for k,v in d.items() if 'iOS' in k for x in v if x['name'].startswith('iPhone') and 'Pro' in x['name']))")}"
DD="${TMPDIR:-/tmp}/ds-catalog-dd"
BUNDLE=com.example.designsystem.catalog
OUT=docs/images

xcodebuild build -project examples/ios/DesignSystemCatalog.xcodeproj -scheme DesignSystemCatalog \
  -destination "platform=iOS Simulator,id=$UDID" -derivedDataPath "$DD" CODE_SIGNING_ALLOWED=NO -quiet

xcrun simctl boot "$UDID" 2>/dev/null || true
xcrun simctl bootstatus "$UDID" -b >/dev/null
xcrun simctl status_bar "$UDID" override --time 9:41 --batteryState charged --batteryLevel 100 --cellularBars 4 --wifiBars 3
xcrun simctl install "$UDID" "$DD/Build/Products/Debug-iphonesimulator/DesignSystemCatalog.app"

shot() { # tab scheme file
  xcrun simctl terminate "$UDID" "$BUNDLE" 2>/dev/null || true
  SIMCTL_CHILD_DS_TAB="$1" SIMCTL_CHILD_DS_SCHEME="$2" xcrun simctl launch "$UDID" "$BUNDLE" >/dev/null
  sleep 3
  xcrun simctl io "$UDID" screenshot --type=png "$OUT/$3" >/dev/null 2>&1
  sips -Z 900 "$OUT/$3" >/dev/null   # keep the repo light
  echo "saved $OUT/$3"
}

shot sample light ios-sample-light.png
shot sample dark  ios-sample-dark.png
shot colors light ios-colors.png
shot typography light ios-typography.png
shot uikit dark ios-uikit-dark.png
