#!/bin/bash
# Starts the newest iPhone 17 simulator and prints its id. Run: bash Tools/phone.sh
set -euo pipefail
phone=$(xcrun simctl list devices available --json | python3 -c "
import json, sys
phones = [d['udid'] for system, devices in sorted(json.load(sys.stdin)['devices'].items()) if 'iOS' in system for d in devices if d['name'] == 'iPhone 17']
print(phones[-1])")
xcrun simctl bootstatus "$phone" -b > /dev/null
echo "$phone"
