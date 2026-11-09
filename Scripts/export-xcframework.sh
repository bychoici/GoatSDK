#!/usr/bin/env bash
# Archive device + simulator slices and emit Product.xcframework (no standalone .framework in output dir).
set -euo pipefail

usage() {
  echo "Usage: export-xcframework.sh --scheme NAME --project PATH --product NAME --dest DIR [--workspace PATH]" >&2
  exit 1
}

IOS_GB="${IOS_GB:-$HOME/Desktop/Project/ios_gb}"
WORKSPACE=""
SCHEME=""
PROJECT=""
PRODUCT=""
DEST=""

while [[ $# -gt 0 ]]; do
  case "$1" in
    --workspace) WORKSPACE="$2"; shift 2 ;;
    --scheme) SCHEME="$2"; shift 2 ;;
    --project) PROJECT="$2"; shift 2 ;;
    --product) PRODUCT="$2"; shift 2 ;;
    --dest) DEST="$2"; shift 2 ;;
    *) usage ;;
  esac
done

[[ -n "$SCHEME" && -n "$PRODUCT" && -n "$DEST" ]] || usage
[[ -n "$WORKSPACE" || -n "$PROJECT" ]] || usage

BUILD_DIR="$(mktemp -d)"
trap 'rm -rf "$BUILD_DIR"' EXIT

# Do not pass BUILD_LIBRARY_FOR_DISTRIBUTION=YES globally: Xcode applies it to all dependencies
# (Pods), which re-enables Swift interface verification. Set it on GoatSDK / GoatBasic targets only.
common_flags=(
  -scheme "$SCHEME"
  SKIP_INSTALL=NO
  SWIFT_VERIFY_EMITTED_MODULE_INTERFACE=NO
  CODE_SIGNING_ALLOWED=NO
  CODE_SIGN_IDENTITY=
)

if [[ -n "$WORKSPACE" ]]; then
  ws=(-workspace "$WORKSPACE")
else
  ws=(-project "$IOS_GB/$PROJECT")
fi

LOG_IOS="$BUILD_DIR/archive-ios.log"
LOG_SIM="$BUILD_DIR/archive-sim.log"

if xcodebuild archive "${ws[@]}" "${common_flags[@]}" \
  -destination "generic/platform=iOS" \
  -archivePath "$BUILD_DIR/ios" \
  2>&1 | tee "$LOG_IOS"; then
  :
else
  echo "error: device archive failed (full log: $LOG_IOS)" >&2
  exit 1
fi

if xcodebuild archive "${ws[@]}" "${common_flags[@]}" \
  -destination "generic/platform=iOS Simulator" \
  -archivePath "$BUILD_DIR/sim" \
  2>&1 | tee "$LOG_SIM"; then
  :
else
  echo "error: simulator archive failed (full log: $LOG_SIM)" >&2
  exit 1
fi

DEVICE_FW="$BUILD_DIR/ios.xcarchive/Products/Library/Frameworks/${PRODUCT}.framework"
SIM_FW="$BUILD_DIR/sim.xcarchive/Products/Library/Frameworks/${PRODUCT}.framework"

if [[ ! -d "$DEVICE_FW" ]]; then
  DEVICE_FW="$BUILD_DIR/ios.xcarchive/Products/usr/local/lib/${PRODUCT}.framework"
fi
if [[ ! -d "$SIM_FW" ]]; then
  SIM_FW="$BUILD_DIR/sim.xcarchive/Products/usr/local/lib/${PRODUCT}.framework"
fi

[[ -d "$DEVICE_FW" && -d "$SIM_FW" ]] || {
  echo "error: framework not found in archive for $PRODUCT" >&2
  find "$BUILD_DIR" -name "${PRODUCT}.framework" 2>/dev/null | head -5
  exit 1
}

mkdir -p "$DEST"
rm -rf "$DEST/${PRODUCT}.xcframework"
xcodebuild -create-xcframework \
  -framework "$DEVICE_FW" \
  -framework "$SIM_FW" \
  -output "$DEST/${PRODUCT}.xcframework"

echo "Created $DEST/${PRODUCT}.xcframework"
