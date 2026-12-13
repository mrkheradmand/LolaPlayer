#!/bin/zsh
set -euo pipefail
cd "${0:A:h:h}"
export CLANG_MODULE_CACHE_PATH="$PWD/.build/module-cache"
export SWIFTPM_MODULECACHE_OVERRIDE="$PWD/.build/module-cache"
python3 scripts/version.py check
python3 scripts/sync-formats.py --check
swift -module-cache-path "$PWD/.build/module-cache" scripts/generate-icon.swift Resources/LolaPlayerIcon.png Resources/AppIcon.icns

SPARKLE_DIR="$PWD/.build/sparkle"
SWIFT_BUILD_ARGS=(--disable-sandbox --cache-path "$PWD/.build/cache" -c release -debug-info-format none)
USE_SPARKLE=0
if [[ "${LOLA_DISABLE_SPARKLE:-0}" != "1" && -d "$SPARKLE_DIR/Sparkle.framework" ]]; then
    USE_SPARKLE=1
    SWIFT_BUILD_ARGS+=(
        -Xswiftc -DLOLA_SPARKLE
        -Xswiftc -F -Xswiftc "$SPARKLE_DIR"
        -Xlinker -F -Xlinker "$SPARKLE_DIR"
        -Xlinker -framework -Xlinker Sparkle
    )
fi

swift build "${SWIFT_BUILD_ARGS[@]}"

# Resolve code signing identity: explicit env -> local cert (including self-signed) -> ad-hoc (-)
SIGN_IDENTITY="${CODESIGN_IDENTITY:-}"
if [[ -z "$SIGN_IDENTITY" ]]; then
    # Omit -v so valid self-signed Code Signing certificates are discovered.
    IDENTITIES="$(security find-identity -p codesigning 2>/dev/null || true)"
    SIGN_IDENTITY="$(printf '%s\n' "$IDENTITIES" | sed -n 's/.*"\(Developer ID Application:[^"]*\)".*/\1/p' | head -n 1)"
    if [[ -z "$SIGN_IDENTITY" ]]; then
        SIGN_IDENTITY="$(printf '%s\n' "$IDENTITIES" | sed -n 's/.*"\([^"]*Lola[^"]*\)".*/\1/p' | head -n 1)"
    fi
    if [[ -z "$SIGN_IDENTITY" ]]; then
        SIGN_IDENTITY="-"
    fi
fi
echo "Code signing identity: $SIGN_IDENTITY"

sign_binary() {
    local target="$1"
    if [[ "$SIGN_IDENTITY" == "Developer ID Application:"* ]]; then
        codesign --force --options runtime --timestamp --sign "$SIGN_IDENTITY" "$target"
    else
        codesign --force --sign "$SIGN_IDENTITY" "$target"
    fi
}

STAGE="$(mktemp -d "$PWD/.build/app-stage.XXXXXX")"
trap 'rm -rf "$STAGE"' EXIT
APP="$STAGE/Lola Player.app"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Frameworks" "$APP/Contents/Resources"
cp .build/release/LolaPlayer "$APP/Contents/MacOS/LolaPlayer"
python3 scripts/bundle-runtime.py "$APP"
cp Resources/Info.plist "$APP/Contents/Info.plist"
cp Resources/WelcomeNature.png "$APP/Contents/Resources/WelcomeNature.png"
cp Resources/AppIcon.icns "$APP/Contents/Resources/LolaPlayerIcon.icns"
cp versions.md "$APP/Contents/Resources/versions.md"
cp LICENSE "$APP/Contents/Resources/LICENSE"

# Re-sign bundled dylibs with the chosen signing identity.
for dylib in "$APP/Contents/Frameworks"/*.dylib(N); do
    sign_binary "$dylib"
done

# Bundle and sign Sparkle.framework strictly inside-out before signing the app bundle.
if (( USE_SPARKLE )); then
    SPARKLE_DST="$APP/Contents/Frameworks/Sparkle.framework"
    ditto "$SPARKLE_DIR/Sparkle.framework" "$SPARKLE_DST"
    sign_binary "$SPARKLE_DST/Versions/B/XPCServices/Installer.xpc"
    sign_binary "$SPARKLE_DST/Versions/B/XPCServices/Downloader.xpc"
    sign_binary "$SPARKLE_DST/Versions/B/Autoupdate"
    sign_binary "$SPARKLE_DST/Versions/B/Updater.app"
    sign_binary "$SPARKLE_DST"
fi

sign_binary "$APP"

if [[ "${LOLA_ALLOW_UNTRUSTED_SELF_SIGNED:-0}" == "1" && "$SIGN_IDENTITY" != "-" ]]; then
    CODESIGN_INFO="$(codesign -dvv "$APP" 2>&1)"
    printf '%s\n' "$CODESIGN_INFO" | grep -Fq "Authority=$SIGN_IDENTITY" || {
        echo "Signature authority mismatch on $APP" >&2
        exit 1
    }
else
    codesign --verify --deep --strict "$APP"
fi

FINAL="$PWD/dist/Lola Player.app"
mkdir -p "$PWD/dist"
PREVIOUS=""
if [[ -d "$FINAL" ]]; then
    PREVIOUS="$(mktemp -d "$PWD/.build/app-previous.XXXXXX")"
    mv "$FINAL" "$PREVIOUS/Lola Player.app"
fi
mv "$APP" "$FINAL"
if [[ -n "$PREVIOUS" ]]; then
    rm -rf "$PREVIOUS"
fi
echo "Built: $FINAL"
