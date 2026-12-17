#!/bin/bash
# Build in isolation so an existing development bundle cannot leak into the archive.
set -euo pipefail
cd "$(dirname "$0")/.."
version=$(cat VERSION)
[[ $version =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] || exit 1
zip="ScreenControl-$version-arm64.zip"
mkdir -p build
stage=$(mktemp -d "$PWD/build/release.XXXXXXXX")
trap 'rm -rf "$stage"' EXIT
mkdir "$stage"/{Sources,Support,Tests}
cp VERSION LICENSE NOTICE.md PRIVACY.md SECURITY.md build.sh usb-check.sh Makefile "$stage/"
cp Sources/*.swift "$stage/Sources/"
cp Support/AppIcon.png "$stage/Support/"
cp Tests/check.sh "$stage/Tests/"
(
    cd "$stage"
    make test
    cd build
    ditto -c -k --keepParent --norsrc ScreenControl.app "$zip"
    unzip -tq "$zip"
    ditto -x -k "$zip" unpacked
    app=unpacked/ScreenControl.app
    codesign --verify --strict "$app"
    for file in LICENSE NOTICE.md PRIVACY.md SECURITY.md; do
        cmp "../$file" "$app/Contents/Resources/$file"
    done
    "$app/Contents/MacOS/screen" list
    shasum -a 256 "$zip" > "$zip.sha256"
)
mv "$stage/build/$zip" "$stage/build/$zip.sha256" build/
(cd build && shasum -a 256 -c "$zip.sha256")
