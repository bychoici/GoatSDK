#!/usr/bin/env bash
# Shared helpers: .framework / .xcframework -> SPM-ready .xcframework.zip
set -euo pipefail

# Usage: pack_xcframework_zip <artifactBaseDir> <ModuleName> <sourceRoot>
# <sourceRoot> must contain Product.xcframework (release-module / export-xcframework.sh),
# or device/ + simulator/ .framework pairs to merge (legacy staging only).
pack_xcframework_zip() {
  local art_dir="$1"
  local module_name="$2"
  local source_root="$3"
  local out="$art_dir/${module_name}.xcframework.zip"
  local tmp
  tmp="$(mktemp -d)"

  if [[ -d "$source_root/${module_name}.xcframework" ]]; then
    zip_xcfw "$source_root/${module_name}.xcframework" "$out"
    rm -rf "$tmp"
    return 0
  fi

  local device_fw="$source_root/device/${module_name}.framework"
  local sim_fw="$source_root/simulator/${module_name}.framework"
  if [[ -d "$device_fw" && -d "$sim_fw" ]]; then
    xcodebuild -create-xcframework \
      -framework "$device_fw" \
      -framework "$sim_fw" \
      -output "$tmp/${module_name}.xcframework" >/dev/null
    rm -f "$out"
    (cd "$tmp" && zip -r -q "$out" "${module_name}.xcframework" -x "*.DS_Store")
    rm -rf "$tmp"
    return 0
  fi

  echo "error: expected ${module_name}.xcframework under $source_root (run export-xcframework.sh / release-module.sh)" >&2
  rm -rf "$tmp"
  return 1
}

zip_xcfw() {
  local src="$1" out="$2"
  rm -f "$out"
  (cd "$(dirname "$src")" && zip -r -q "$out" "$(basename "$src")" -x "*.DS_Store" -x "__MACOSX/*")
}
