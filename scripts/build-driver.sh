#!/usr/bin/env bash
#
# build-driver.sh — Build & sign the "SmoothAI Microphone" virtual audio driver.
#
# This is a rebranded build of BlackHole (https://github.com/ExistentialAudio/BlackHole),
# licensed under GNU GPL-3.0. ALL branding is applied at BUILD TIME via the preprocessor
# overrides below — the upstream source under BlackHole/ is byte-for-byte unmodified.
# This keeps our diff against upstream minimal and easy to audit. See README.md / CHANGELOG.md.
#
# Brand constants applied (vs. upstream BlackHole 2ch):
#   kDriver_Name        "BlackHole"                        -> "SmoothAI Microphone"
#   kDevice_Name        "BlackHole %ich" (-> "BlackHole 2ch") -> "SmoothAI Microphone"
#   kPlugIn_BundleID    "audio.existential.BlackHole2ch"   -> "com.smoothai.driver.mic"
#   kManufacturer_Name  "Existential Audio Inc."           -> "Smooth AI"
#   kPlugIn_Icon        "BlackHole.icns"                   -> "BlackHole.icns"  (TODO: SmoothAI.icns)
#   Product / bundle    BlackHole.driver / audio.existential.BlackHole
#                       -> SmoothAIMicrophone.driver / com.smoothai.driver.mic
#   Channels (2ch) and sample rates are kept at upstream defaults.
#
# Requirements: Xcode, a "Developer ID Application" signing identity.
#
# Usage:
#   ./scripts/build-driver.sh
#   SIGN_IDENTITY="Developer ID Application: Your Name (TEAMID)" ./scripts/build-driver.sh
#   SKIP_SIGN=1 ./scripts/build-driver.sh        # build unsigned only
#
set -euo pipefail

# ---- Configuration --------------------------------------------------------
PRODUCT_NAME="SmoothAIMicrophone"   # -> SmoothAIMicrophone.driver (also the Mach-O / CFBundleName)
BUNDLE_ID="com.smoothai.driver.mic" # must match kPlugIn_BundleID in the overrides below
SIGN_IDENTITY="${SIGN_IDENTITY:-Developer ID Application: Heeyun Hwang (PRB98NNA95)}"

# ---- Paths ----------------------------------------------------------------
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
BUILD_DIR="$REPO_ROOT/build"
RELEASE_DIR="$BUILD_DIR/Release"
OUT_DRIVER="$RELEASE_DIR/${PRODUCT_NAME}.driver"

cd "$REPO_ROOT"

echo "==> Cleaning previous build ($BUILD_DIR)"
rm -rf "$BUILD_DIR"

# ---- Build (unsigned) -----------------------------------------------------
# The upstream project signs with Existential Audio's team via automatic signing,
# which we cannot use. Build unsigned, then sign explicitly below with our Developer ID.
#
# NOTE on quoting: GCC_PREPROCESSOR_DEFINITIONS is a whitespace-separated list, so a macro
# whose *value* contains a space (e.g. "SmoothAI Microphone") needs an outer grouping quote
# AND escaped inner quotes:  kDriver_Name="\"SmoothAI Microphone\""  ->  clang sees
# -DkDriver_Name="SmoothAI Microphone". The whole setting is single-quoted for the shell so
# it is passed to xcodebuild verbatim. Keep the literals here in sync with the comment header.
echo "==> Building ${PRODUCT_NAME}.driver (unsigned) with branding overrides"
xcodebuild \
  -project BlackHole.xcodeproj \
  -target BlackHole \
  -configuration Release \
  SYMROOT="$BUILD_DIR/sym" \
  OBJROOT="$BUILD_DIR/obj" \
  CONFIGURATION_BUILD_DIR="$RELEASE_DIR" \
  PRODUCT_NAME="$PRODUCT_NAME" \
  PRODUCT_BUNDLE_IDENTIFIER="$BUNDLE_ID" \
  GCC_PREPROCESSOR_DEFINITIONS='$(inherited) kDriver_Name="\"SmoothAI Microphone\"" kDevice_Name="\"SmoothAI Microphone\"" kPlugIn_BundleID="\"com.smoothai.driver.mic\"" kPlugIn_Icon="\"BlackHole.icns\"" kManufacturer_Name="\"Smooth AI\""' \
  ENABLE_HARDENED_RUNTIME=YES \
  CODE_SIGNING_ALLOWED=NO \
  build

if [[ ! -d "$OUT_DRIVER" ]]; then
  echo "ERROR: expected product not found at $OUT_DRIVER" >&2
  exit 1
fi

# ---- Sign -----------------------------------------------------------------
if [[ "${SKIP_SIGN:-0}" == "1" ]]; then
  echo "==> SKIP_SIGN=1 set; leaving driver unsigned"
else
  echo "==> Signing with: $SIGN_IDENTITY"
  codesign --force --options runtime --timestamp \
    --sign "$SIGN_IDENTITY" \
    "$OUT_DRIVER"

  echo "==> Verifying signature"
  codesign --verify --strict --verbose=2 "$OUT_DRIVER"
  codesign -dvvv "$OUT_DRIVER" 2>&1 | grep -E 'Identifier=|Authority=|TeamIdentifier=|Timestamp=|Runtime|flags=' || true
fi

# ---- Summary --------------------------------------------------------------
echo ""
echo "==> Done."
echo "    Product:   $OUT_DRIVER"
echo "    BundleID:  $(/usr/libexec/PlistBuddy -c 'Print :CFBundleIdentifier' "$OUT_DRIVER/Contents/Info.plist" 2>/dev/null || echo '?')"
echo "    BundleName:$(/usr/libexec/PlistBuddy -c 'Print :CFBundleName' "$OUT_DRIVER/Contents/Info.plist" 2>/dev/null || echo '?')"
echo "    Next step: notarize (see README), then bundle into smooth-ai-electron via extraResources."
