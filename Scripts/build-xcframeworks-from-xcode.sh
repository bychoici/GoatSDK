#!/usr/bin/env bash
# Build one module as .xcframework into GOAT_LIB (replaces old device+simulator .framework layout).
#
# Usage:
#   ./build-xcframeworks-from-xcode.sh <Scheme> [ProductName] [libSubdir]
# Example:
#   ./build-xcframeworks-from-xcode.sh GoatSDK GoatSDK GoatSDK
#   ./build-xcframeworks-from-xcode.sh MaxSdkManager MaxSdkManager max-only-manager
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
IOS_GB="${IOS_GB:-$HOME/Desktop/Project/ios_gb}"
LIB="${GOAT_LIB:-$HOME/Desktop/GOAT_LIB}"
SCHEME="${1:?scheme}"
PRODUCT="${2:-$SCHEME}"
LIB_SUBDIR="${3:-GoatSDK}"
DEST="$LIB/$LIB_SUBDIR"
MANIFEST="$SCRIPT_DIR/release-manifest.json"

PROJECT=""
if [[ -f "$MANIFEST" ]]; then
  PROJECT="$(python3 - "$MANIFEST" "$SCHEME" <<'PY' || true
import json, sys
m = json.load(open(sys.argv[1]))
scheme = sys.argv[2]
for cfg in m.values():
    for b in cfg.get("builds", []):
        if b.get("scheme") == scheme:
            print(b["project"])
            raise SystemExit
PY
)"
fi

args=(--workspace "$IOS_GB/GoatSpace.xcworkspace" --scheme "$SCHEME" --product "$PRODUCT" --dest "$DEST")
[[ -n "$PROJECT" ]] && args+=(--project "$PROJECT")

"$SCRIPT_DIR/export-xcframework.sh" "${args[@]}"
echo "Run: $SCRIPT_DIR/prepare-artifacts.sh"
