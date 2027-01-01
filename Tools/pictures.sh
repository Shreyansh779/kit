#!/bin/bash
# Takes a picture of every screen in a simulator, and a film of a part snapping on. Run: bash Tools/pictures.sh <Kit.app> <folder>
set -euo pipefail
app=$1 folder=$2
mkdir -p "$folder"
phone=$(xcrun simctl list devices available --json | python3 -c "
import json, sys
phones = [d['udid'] for system, devices in sorted(json.load(sys.stdin)['devices'].items()) if 'iOS' in system for d in devices if d['name'] == 'iPhone 17']
print(phones[-1])")
xcrun simctl bootstatus "$phone" -b > /dev/null
xcrun simctl status_bar "$phone" override --time 2027-01-14T14:00:00Z --batteryState charged --batteryLevel 100
xcrun simctl install "$phone" "$app"

open() {
  xcrun simctl launch --terminate-running-process "$phone" app.kit.saver -AppleLocale en_IN -open "$1" -demo > /dev/null
}

picture() {
  open "$1"
  sleep "${2:-4}"
  xcrun simctl io "$phone" screenshot "$folder/$1.png" 2> /dev/null
}

picture home 12
for screen in spending kits pay add goal balance history guide settings setup; do picture "$screen"; done

xcrun simctl io "$phone" recordVideo --codec=h264 --force "$folder/snap.mp4" 2> /dev/null &
film=$!
open snap
sleep 7
kill -INT "$film"
wait "$film" || true
