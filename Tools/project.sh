#!/bin/bash
# Makes the fonts and Kit.xcodeproj on a Mac. Run: bash Tools/project.sh
set -euo pipefail
python3 -m venv build/venv
build/venv/bin/pip install --quiet fonttools==4.66.1
build/venv/bin/python Tools/fonts.py
brew install --quiet xcodegen
xcodegen generate --quiet
