#!/usr/bin/env bash
# Shared helpers: .framework / .xcframework -> SPM-ready .xcframework.zip
set -euo pipefail

# Usage: pack_xcframework_zip <artifactBaseDir> <ModuleName> <sourceRoot>
# <sourceRoot> examples:
#   .../GoatSDK/GoatSDK.xcframework          (already unified)
#   .../GoatSDK/GoatSDK.framework            (single slice, wrapped)
#   .../GoatSDK/device/GoatSDK.framework + .../simulator/GoatSDK.framework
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

  local single_fw="$source_root/${module_name}.framework"
  if [[ -d "$single_fw" ]]; then
    wrap_single_framework_as_xcframework "$single_fw" "$out"
    rm -rf "$tmp"
    return 0
  fi

  echo "error: no ${module_name}.xcframework, device+simulator frameworks, or ${module_name}.framework under $source_root" >&2
  rm -rf "$tmp"
  return 1
}

zip_xcfw() {
  local src="$1" out="$2"
  rm -f "$out"
  (cd "$(dirname "$src")" && zip -r -q "$out" "$(basename "$src")" -x "*.DS_Store" -x "__MACOSX/*")
}

wrap_single_framework_as_xcframework() {
  local src="$1" out="$2"
  local fw_name bin_name tmp xcfw_root slice archs plist_archs
  fw_name="$(basename "$src")"
  bin_name="${fw_name%.framework}"
  tmp="$(mktemp -d)"
  xcfw_root="$tmp/${bin_name}.xcframework"

  if ! lipo -info "$src/$bin_name" 2>/dev/null | grep -q "Non-fat"; then
    echo "error: fat ${src} — use device/ + simulator/ dirs and xcodebuild -create-xcframework" >&2
    exit 1
  fi

  archs="$(lipo -info "$src/$bin_name" | awk '{print $NF}')"
  case "$archs" in
    arm64)
      if [[ "$src" == *"simulator"* || "$src" == *"Simulator"* ]]; then
        slice="ios-arm64_x86_64-simulator"
      else
        slice="ios-arm64"
      fi
      ;;
    x86_64) slice="ios-x86_64-simulator" ;;
    *) echo "error: unsupported architecture $archs in $src" >&2; exit 1 ;;
  esac
  plist_archs="$archs"

  mkdir -p "$xcfw_root/$slice"
  ditto "$src" "$xcfw_root/$slice/$fw_name"

  cat > "$xcfw_root/Info.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>AvailableLibraries</key>
  <array>
    <dict>
      <key>BinaryPath</key>
      <string>${fw_name}/${bin_name}</string>
      <key>LibraryIdentifier</key>
      <string>${slice}</string>
      <key>LibraryPath</key>
      <string>${fw_name}</string>
      <key>SupportedArchitectures</key>
      <array>
        <string>${plist_archs}</string>
      </array>
      <key>SupportedPlatform</key>
      <string>ios</string>
    </dict>
  </array>
  <key>CFBundlePackageType</key>
  <string>XFWK</string>
  <key>XCFrameworkFormatVersion</key>
  <string>1.0</string>
</dict>
</plist>
PLIST

  rm -f "$out"
  (cd "$tmp" && zip -r -q "$out" "${bin_name}.xcframework" -x "*.DS_Store")
  rm -rf "$tmp"
}
