#!/bin/sh
set -eu
cd "$(dirname "$0")"
app="../EdgePad.app/Contents"
tmp=$(mktemp -d)
icons="$tmp/EdgePad.iconset"
mkdir -p "$app/MacOS" "$app/Resources" "$icons"
clang -fobjc-arc -framework Cocoa Logo.m -o "$tmp/logo"
for n in 16 32 128 256 512; do
 "$tmp/logo" "$n" "$icons/icon_${n}x${n}.png"
 "$tmp/logo" "$((n*2))" "$icons/icon_${n}x${n}@2x.png"
done
python3 pack.py "$icons" "$app/Resources/EdgePad.icns"
cp "$icons/icon_512x512@2x.png" ../EdgePad.png
"$tmp/logo" 72 "$app/Resources/EdgePadMenu.png" menu
cp Info.plist "$app/"
clang -O2 -fobjc-arc -framework Cocoa -framework QuartzCore main.m -o "$app/MacOS/EdgePad"
codesign --force --sign - "../EdgePad.app"
codesign --verify --strict "../EdgePad.app"
