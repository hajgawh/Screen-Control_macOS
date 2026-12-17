#!/bin/bash
set -euo pipefail
codesign --verify --strict build/ScreenControl.app
plutil -lint build/ScreenControl.app/Contents/Info.plist
build/screen self-check
build/screen list
for input in 0 -1 x 4294967296; do
    if build/screen on "$input" 2>/dev/null; then exit 1; fi
done
if ./usb-check.sh 301; then exit 1; fi 2>/dev/null
