#!/bin/zsh
set -euo pipefail
cd "${0:A:h:h}"
APP="$PWD/dist/Lola Player.app"
python3 scripts/version.py check
if [[ "${LOLA_ALLOW_UNTRUSTED_SELF_SIGNED:-0}" == "1" ]]; then
    codesign -dvv "$APP" 2>&1 | grep -q "Authority=" || { echo "Expected non-ad-hoc Authority on $APP" >&2; exit 1; }
else
    codesign --verify --deep --strict "$APP"
fi
VERSION=$(/usr/libexec/PlistBuddy -c 'Print :CFBundleShortVersionString' "$APP/Contents/Info.plist")
FILENAME="LolaPlayer-$VERSION-macOS-arm64.zip"
RELEASES="$PWD/dist/releases"
mkdir -p "$RELEASES"
STAGE="$(mktemp -d "$PWD/.build/zip-stage.XXXXXX")"
trap 'rm -rf "$STAGE"' EXIT
ditto -c -k --sequesterRsrc --keepParent "$APP" "$STAGE/$FILENAME"
(
    cd "$STAGE"
    shasum -a 256 "$FILENAME" > "$FILENAME.sha256"
)
mv "$STAGE/$FILENAME" "$RELEASES/$FILENAME"
mv "$STAGE/$FILENAME.sha256" "$RELEASES/$FILENAME.sha256"
echo "Created dist/releases/$FILENAME"
