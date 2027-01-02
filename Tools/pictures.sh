#!/bin/bash
# Takes a picture of every screen in a simulator, and a film of a part snapping on. Run: bash Tools/pictures.sh <Kit.app> <folder> <normal or large text>
set -euo pipefail
app=$1 folder=$2 text=$3
mkdir -p "$folder"
phone=$(bash "$(dirname "$0")/phone.sh")
xcrun simctl install "$phone" "$app"

open() {
  xcrun simctl launch --terminate-running-process "$phone" app.kit.saver -AppleLocale en_IN -open "$1" -demo > /dev/null
}

picture() {
  open "$1"
  # A slow Mac can still show the empty launch screen after a few seconds. That makes a small file.
  for _ in 1 2 3 4 5 6; do
    sleep 4
    xcrun simctl io "$phone" screenshot "$folder/${2:-$1}.png" 2> /dev/null
    [ "$(stat -f %z "$folder/${2:-$1}.png")" -lt 100000 ] || break
  done
  # Once more, when what was moving has come to rest.
  sleep 3
  xcrun simctl io "$phone" screenshot "$folder/${2:-$1}.png" 2> /dev/null
}

# The large text some people use.
[ "$text" = normal ] || xcrun simctl ui "$phone" content_size accessibility-large

# The first start is slow.
open home
sleep 8

if [ "$text" = large ]; then
  for screen in home question spending kits pay received setup reminders; do picture "$screen" "$screen-large"; done
  exit
fi

# Reminders last: iOS asks for permission there, and that question stays on top.
for screen in home question spending kits pay add goal balance history guide received forgot failed tempted settings setup reminders; do picture "$screen"; done

xcrun simctl io "$phone" recordVideo --codec=h264 --force "$folder/snap.mp4" 2> /dev/null &
film=$!
open snap
sleep 7
kill -INT "$film" || true
wait "$film" || true
