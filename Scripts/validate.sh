#!/usr/bin/env bash
# Validate SPM manifests (resolve only). iOS device-only xcframeworks cannot `swift build` on macOS host.
set -euo pipefail
SPM="$(cd "$(dirname "$0")/.." && pwd)"

echo "==> GoatSDKCore (no third-party downloads)"
(cd "$SPM/GoatSDKCore" && swift package resolve)

echo "==> Full GoatSDK umbrella (all plugins + third-party SDKs)"
(cd "$SPM" && swift package resolve)

echo "OK: resolve completed. Integrate via Xcode iOS App target (device or add simulator slices to binaries)."
