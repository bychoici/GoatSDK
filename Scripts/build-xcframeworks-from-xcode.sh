#!/usr/bin/env bash
# Example: build device + simulator .framework, then merge to .xcframework under GOAT_LIB.
# Adjust SCHEME / PROJECT for each module (GoatSDK, GoatBasic, *SdkManager, …).
#
# After running, layout for SPM prepare-artifacts.sh:
#   GOAT_LIB/GoatSDK/device/GoatSDK.framework
#   GOAT_LIB/GoatSDK/simulator/GoatSDK.framework
#   (or copy merged GoatSDK.xcframework directly into GOAT_LIB/GoatSDK/)
set -euo pipefail

IOS_GB="${IOS_GB:-$HOME/Desktop/Project/ios_gb}"
LIB="${GOAT_LIB:-$HOME/Desktop/GOAT_LIB}"
SCHEME="${1:-GoatSDK}"
OUT_NAME="${2:-$SCHEME}"
DEST_ROOT="$LIB/GoatSDK"

BUILD_DIR="$(mktemp -d)"
trap 'rm -rf "$BUILD_DIR"' EXIT

xcodebuild archive \
  -workspace "$IOS_GB/GoatSpace.xcworkspace" \
  -scheme "$SCHEME" \
  -destination "generic/platform=iOS" \
  -archivePath "$BUILD_DIR/${OUT_NAME}-iOS" \
  SKIP_INSTALL=NO \
  BUILD_LIBRARY_FOR_DISTRIBUTION=YES \
  | xcbeautify 2>/dev/null || cat

xcodebuild archive \
  -workspace "$IOS_GB/GoatSpace.xcworkspace" \
  -scheme "$SCHEME" \
  -destination "generic/platform=iOS Simulator" \
  -archivePath "$BUILD_DIR/${OUT_NAME}-Sim" \
  SKIP_INSTALL=NO \
  BUILD_LIBRARY_FOR_DISTRIBUTION=YES \
  | xcbeautify 2>/dev/null || cat

DEVICE_FW="$BUILD_DIR/${OUT_NAME}-iOS.xcarchive/Products/Library/Frameworks/${OUT_NAME}.framework"
SIM_FW="$BUILD_DIR/${OUT_NAME}-Sim.xcarchive/Products/Library/Frameworks/${OUT_NAME}.framework"

mkdir -p "$DEST_ROOT/device" "$DEST_ROOT/simulator"
rm -rf "$DEST_ROOT/device/${OUT_NAME}.framework" "$DEST_ROOT/simulator/${OUT_NAME}.framework"
ditto "$DEVICE_FW" "$DEST_ROOT/device/${OUT_NAME}.framework"
ditto "$SIM_FW" "$DEST_ROOT/simulator/${OUT_NAME}.framework"

echo "Wrote $DEST_ROOT/device/${OUT_NAME}.framework and simulator slice."
echo "Run: $LIB/spm/Scripts/prepare-artifacts.sh"
