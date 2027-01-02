#!/bin/bash
# Takes a picture of every screen in a simulator, and a film of a part snapping on. Run: bash Tools/pictures.sh <Kit.app> <folder>
set -euo pipefail
app=$1 folder=$2
mkdir -p "$folder"
phone=$(bash "$(dirname "$0")/phone.sh")
xcrun simctl install "$phone" "$app"

open() {
  xcrun simctl launch --terminate-running-process "$phone" app.kit.saver -AppleLocale en_IN -open "$1" -demo > /dev/null
}

picture() {
  open "$1"
  sleep 4
  xcrun simctl io "$phone" screenshot "$folder/${2:-$1}.png" 2> /dev/null
}

# The first start is slow.
open home
sleep 8
for screen in home question spending kits pay add goal balance history guide received forgot reminders tempted settings setup; do picture "$screen"; done

xcrun simctl io "$phone" recordVideo --codec=h264 --force "$folder/snap.mp4" 2> /dev/null &
film=$!
open snap
sleep 7
kill -INT "$film" || true
wait "$film" || true

# The same with the large text some people use.
xcrun simctl ui "$phone" content_size accessibility-large
for screen in home question spending kits pay received reminders setup; do picture "$screen" "$screen-large"; done
