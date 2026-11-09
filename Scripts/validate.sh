#!/usr/bin/env bash
# Validate SPM manifests (resolve only). iOS device-only xcframeworks cannot `swift build` on macOS host.
set -euo pipefail
SPM="$(cd "$(dirname "$0")/.." && pwd)"
CORE_BUNDLE="$SPM/GoatSDKCore/Sources/GoatSDKCore/GoatSource.bundle"

if [[ ! -d "$CORE_BUNDLE" ]]; then
  echo "error: GoatSource.bundle missing under GoatSDKCore/Sources/GoatSDKCore (run prepare-artifacts)" >&2
  exit 1
fi

echo "==> GoatSDKCore (no third-party downloads)"
(cd "$SPM/GoatSDKCore" && swift package resolve)

echo "==> Full GoatSDK umbrella (all plugins + third-party SDKs)"
(cd "$SPM" && swift package resolve)

echo "OK: resolve completed. Integrate via Xcode iOS App target (device or add simulator slices to binaries)."
