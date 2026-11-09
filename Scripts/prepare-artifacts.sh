#!/usr/bin/env bash
# Regenerate Artifacts/*.xcframework.zip from GOAT_LIB (SPM binaryTarget inputs).
#
# GOAT_SPM_PREPARE_SCOPE:
#   all (default) — refresh every module (requires all GOAT_LIB dirs)
#   GoatSDKCore | GoatPluginAppsflyer | … — only refresh that module (for release-module.sh)
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
SPM="$(cd "$(dirname "$0")/.." && pwd)"
LIB="$ROOT"
IOS_GB="${IOS_GB:-$HOME/Desktop/Project/ios_gb}"
ART="$SPM/Artifacts"
SCOPE="${GOAT_SPM_PREPARE_SCOPE:-all}"

# shellcheck source=xcframework-pack.sh
source "$(dirname "$0")/xcframework-pack.sh"

require_dir() {
  if [[ ! -d "$1" ]]; then
    echo "error: missing $1 (expected expanded GoatSDK.zip / plugin zip beside this repo)" >&2
    exit 1
  fi
}

pack_optional() {
  local art_dir="$1" module="$2" source_root="$3"
  if pack_xcframework_zip "$art_dir" "$module" "$source_root"; then
    return 0
  fi
  echo "warning: skipped $module (no xcframework under $source_root)" >&2
  return 0
}

zip_optional_xcfw() {
  local xcfw="$1" out="$2"
  if [[ -d "$xcfw" ]]; then
    zip_xcfw "$xcfw" "$out"
  else
    echo "warning: skipped $(basename "$out") (missing $xcfw)" >&2
  fi
}

GOAT_SPM_ASSETS="$IOS_GB/example-ios-objc/GOAT_LIB/Goat"

sync_core_sources() {
  local CORE_SRC="$SPM/GoatSDKCore/Sources/GoatSDKCore"
  local BUNDLE_SRC="$GOAT_SPM_ASSETS/GoatSource.bundle"
  local EMPTY_SRC="$GOAT_SPM_ASSETS/SDKEmpty.swift"
  mkdir -p "$CORE_SRC"

  [[ -d "$BUNDLE_SRC" ]] || {
    echo "error: missing $BUNDLE_SRC" >&2
    exit 1
  }
  [[ -f "$EMPTY_SRC" ]] || {
    echo "error: missing $EMPTY_SRC" >&2
    exit 1
  }

  rm -rf "$CORE_SRC/GoatSource.bundle"
  ditto "$BUNDLE_SRC" "$CORE_SRC/GoatSource.bundle"
  cp "$EMPTY_SRC" "$CORE_SRC/SDKEmpty.swift"

  if [[ -f "$LIB/GoatSDK/PrivacyInfo.xcprivacy" ]]; then
    cp "$LIB/GoatSDK/PrivacyInfo.xcprivacy" "$CORE_SRC/"
  elif [[ -f "$CORE_SRC/PrivacyInfo.xcprivacy" ]]; then
    :
  else
  echo "warning: PrivacyInfo.xcprivacy missing; add to GoatSDK zip for App Store privacy manifest" >&2
  fi

  # 清理历史误放在 GoatSDKCore/Sources/ 根目录的重复资源
  rm -f "$SPM/GoatSDKCore/Sources/SDKEmpty.swift" 2>/dev/null || true
  rm -rf "$SPM/GoatSDKCore/Sources/GoatSource.bundle" 2>/dev/null || true
  rm -f "$SPM/GoatSDKCore/Sources/PrivacyInfo.xcprivacy" 2>/dev/null || true
}

sync_vk_bundles() {
  [[ -d "$LIB/vk/VKID" ]] || return 0
  local VK_SRC="$SPM/GoatSDKPlugins/Sources/GoatPluginVK"
  mkdir -p "$VK_SRC"
  rm -rf "$VK_SRC/VKID-Resources.bundle" "$VK_SRC/VKID-Core-Resources.bundle" "$VK_SRC/VKCaptchaSDKResources.bundle"
  ditto "$LIB/vk/VKID/VKID-Resources.bundle" "$VK_SRC/VKID-Resources.bundle"
  ditto "$LIB/vk/VKIDCore/VKID-Core-Resources.bundle" "$VK_SRC/VKID-Core-Resources.bundle"
  ditto "$LIB/vk/VKCaptchaSDK/VKCaptchaSDKResources.bundle" "$VK_SRC/VKCaptchaSDKResources.bundle"
}

prepare_goatsdkcore() {
  mkdir -p "$ART/GoatSDKCore"
  require_dir "$LIB/GoatSDK"
  pack_xcframework_zip "$ART/GoatSDKCore" "GoatSDK" "$LIB/GoatSDK"
  pack_xcframework_zip "$ART/GoatSDKCore" "GoatBasic" "$LIB/GoatSDK"
  sync_core_sources
}

prepare_appsflyer() {
  mkdir -p "$ART/GoatPluginAppsflyer"
  require_dir "$LIB/appsflyer"
  pack_xcframework_zip "$ART/GoatPluginAppsflyer" "AppsFlyerSdkManager" "$LIB/appsflyer"
}

prepare_facebook() {
  mkdir -p "$ART/GoatPluginFacebook"
  require_dir "$LIB/facebook"
  pack_xcframework_zip "$ART/GoatPluginFacebook" "FacebookSdkManager" "$LIB/facebook"
}

prepare_firebase() {
  mkdir -p "$ART/GoatPluginFirebase"
  require_dir "$LIB/firebase"
  pack_xcframework_zip "$ART/GoatPluginFirebase" "FirebaseSdkManager" "$LIB/firebase"
}

prepare_tiktok() {
  mkdir -p "$ART/GoatPluginTiktok"
  require_dir "$LIB/tiktok"
  pack_xcframework_zip "$ART/GoatPluginTiktok" "TiktokSdkManager" "$LIB/tiktok"
  pack_optional "$ART/GoatPluginTiktok" "TikTokBusinessSDK" "$LIB/tiktok"
}

prepare_applovin() {
  mkdir -p "$ART/GoatPluginApplovin"
  require_dir "$LIB/max-only-manager"
  pack_xcframework_zip "$ART/GoatPluginApplovin" "MaxSdkManager" "$LIB/max-only-manager"
}

prepare_vk() {
  mkdir -p "$ART/GoatPluginVK"
  require_dir "$LIB/vk"
  pack_xcframework_zip "$ART/GoatPluginVK" "VKSdkManager" "$LIB/vk"
  pack_optional "$ART/GoatPluginVK" "VKID" "$LIB/vk/VKID"
  pack_optional "$ART/GoatPluginVK" "VKIDCore" "$LIB/vk/VKIDCore"
  zip_optional_xcfw "$LIB/vk/VKCaptchaSDK/VKCaptchaSDK.xcframework" "$ART/GoatPluginVK/VKCaptchaSDK.xcframework.zip"
  sync_vk_bundles
}

prepare_naver() {
  mkdir -p "$ART/GoatPluginNaver"
  require_dir "$LIB/naver"
  pack_xcframework_zip "$ART/GoatPluginNaver" "NaverSdkManager" "$LIB/naver"
  zip_optional_xcfw "$LIB/naver/NidThirdPartyLogin.xcframework" "$ART/GoatPluginNaver/NidThirdPartyLogin.xcframework.zip"
  zip_optional_xcfw "$LIB/naver/NidCore.xcframework" "$ART/GoatPluginNaver/NidCore.xcframework.zip"
}

prepare_all() {
  require_dir "$LIB/GoatSDK"
  require_dir "$LIB/appsflyer"
  require_dir "$LIB/facebook"
  require_dir "$LIB/firebase"
  require_dir "$LIB/tiktok"
  require_dir "$LIB/vk"
  require_dir "$LIB/naver"
  require_dir "$LIB/max-only-manager"

  mkdir -p "$ART/GoatSDKCore" "$ART/GoatPluginAppsflyer" "$ART/GoatPluginFacebook" \
    "$ART/GoatPluginFirebase" "$ART/GoatPluginTiktok" "$ART/GoatPluginVK" \
    "$ART/GoatPluginNaver" "$ART/GoatPluginApplovin"

  rm -f "$ART"/GoatSDKCore/*.framework.zip "$ART"/GoatPlugin*/*.framework.zip 2>/dev/null || true

  prepare_goatsdkcore
  prepare_appsflyer
  prepare_facebook
  prepare_firebase
  prepare_tiktok
  prepare_applovin
  prepare_vk
  prepare_naver
}

run_scope() {
  case "$1" in
    all) prepare_all ;;
    GoatSDKCore) prepare_goatsdkcore ;;
    GoatPluginAppsflyer) prepare_appsflyer ;;
    GoatPluginFacebook) prepare_facebook ;;
    GoatPluginFirebase) prepare_firebase ;;
    GoatPluginTiktok) prepare_tiktok ;;
    GoatPluginApplovin) prepare_applovin ;;
    GoatPluginVK) prepare_vk ;;
    GoatPluginNaver) prepare_naver ;;
    *)
      echo "error: unknown GOAT_SPM_PREPARE_SCOPE: $1" >&2
      exit 1
      ;;
  esac
}

run_scope "$SCOPE"

echo "Artifacts updated (scope=$SCOPE) under $ART"
"$SPM/Scripts/compute-checksums.sh"
