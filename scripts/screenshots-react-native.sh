#!/usr/bin/env bash
# Runs the React Native catalog in Expo Go on an iOS simulator and saves README screenshots to docs/images/.
# Usage: scripts/screenshots-react-native.sh [simulator-udid]
# Needs: packages/react-native/example/node_modules (npm ci there) and Expo Go on the simulator
# (installed by running `npm run ios` in the example once).
set -euo pipefail
cd "$(dirname "$0")/.."

UDID="${1:-$(xcrun simctl list devices available -j | python3 -c "import json,sys; d=json.load(sys.stdin)['devices']; print(next(x['udid'] for k,v in d.items() if 'iOS' in k for x in v if x['name'].startswith('iPhone') and 'Pro' in x['name']))")}"
PORT=8099
OUT=docs/images
URL="exp://127.0.0.1:$PORT"

xcrun simctl boot "$UDID" 2>/dev/null || true
xcrun simctl bootstatus "$UDID" -b >/dev/null
xcrun simctl status_bar "$UDID" override --time 9:41 --batteryState charged --batteryLevel 100 --cellularBars 4 --wifiBars 3
xcrun simctl ui "$UDID" appearance light

# --localhost: the simulator reaches Metro on 127.0.0.1 even when the LAN address is blocked.
(cd packages/react-native/example && CI=1 npx expo start --localhost --port "$PORT" >/tmp/ds-rn-metro.log 2>&1) &
# Stop whatever listens on $PORT (the expo process is a grandchild, so killing the subshell is not enough).
trap 'kill $(lsof -nP -tiTCP:"$PORT" -sTCP:LISTEN) 2>/dev/null || true' EXIT
until curl -s "http://localhost:$PORT/status" | grep -q running; do sleep 1; done

if ! xcrun simctl listapps "$UDID" | grep -q host.exp.Exponent; then
  echo "Expo Go is not installed on this simulator. Run 'npm run ios' in packages/react-native/example once." >&2
  exit 1
fi
xcrun simctl openurl "$UDID" "$URL"
until grep -q "Bundled" /tmp/ds-rn-metro.log; do sleep 1; done
sleep 4

shot() { # query file
  xcrun simctl openurl "$UDID" "$URL/--/?$1"
  sleep 3
  xcrun simctl io "$UDID" screenshot --type=png "$OUT/$2" >/dev/null 2>&1
  sips -Z 900 "$OUT/$2" >/dev/null
  echo "saved $OUT/$2"
}

shot "tab=sample&scheme=light&brand=0" rn-sample-light.png
shot "tab=sample&scheme=dark&brand=0" rn-sample-dark.png
shot "tab=sample&scheme=light&brand=1" rn-sample-brand.png
shot "tab=colors&scheme=light&brand=0" rn-colors.png
