#!/usr/bin/env bash
# Builds the Flutter catalog for the iOS simulator and saves README screenshots to docs/images/.
# Usage: scripts/screenshots-flutter.sh [simulator-udid]
set -euo pipefail
cd "$(dirname "$0")/.."

UDID="${1:-$(xcrun simctl list devices available -j | python3 -c "import json,sys; d=json.load(sys.stdin)['devices']; print(next(x['udid'] for k,v in d.items() if 'iOS' in k for x in v if x['name'].startswith('iPhone') and 'Pro' in x['name']))")}"
BUNDLE=com.example.designsystem.designSystemExample
OUT=docs/images

(cd packages/flutter/example && flutter build ios --simulator --debug --no-codesign >/dev/null)
xcrun simctl boot "$UDID" 2>/dev/null || true
xcrun simctl bootstatus "$UDID" -b >/dev/null
xcrun simctl status_bar "$UDID" override --time 9:41 --batteryState charged --batteryLevel 100 --cellularBars 4 --wifiBars 3
xcrun simctl install "$UDID" packages/flutter/example/build/ios/iphonesimulator/Runner.app

shot() { # tab scheme file
  xcrun simctl terminate "$UDID" "$BUNDLE" 2>/dev/null || true
  SIMCTL_CHILD_DS_TAB="$1" SIMCTL_CHILD_DS_SCHEME="$2" xcrun simctl launch "$UDID" "$BUNDLE" >/dev/null
  sleep 6
  xcrun simctl io "$UDID" screenshot --type=png "$OUT/$3" >/dev/null 2>&1
  sips -Z 900 "$OUT/$3" >/dev/null
  echo "saved $OUT/$3"
}

shot sample light flutter-sample-light.png
