#!/usr/bin/env bash
# Regenerate Artifacts/*.xcframework.zip from GOAT_LIB (SPM binaryTarget inputs).
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
SPM="$(cd "$(dirname "$0")/.." && pwd)"
LIB="$ROOT"
ART="$SPM/Artifacts"

# shellcheck source=xcframework-pack.sh
source "$(dirname "$0")/xcframework-pack.sh"

require_dir() {
  if [[ ! -d "$1" ]]; then
    echo "error: missing $1 (expected expanded GoatSDK.zip / plugin zip beside this repo)" >&2
    exit 1
  fi
}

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

# GoatSDKCore — prefer GoatSDK/GoatSDK.xcframework or device+simulator/ layout
pack_xcframework_zip "$ART/GoatSDKCore" "GoatSDK" "$LIB/GoatSDK"
pack_xcframework_zip "$ART/GoatSDKCore" "GoatBasic" "$LIB/GoatSDK"

pack_xcframework_zip "$ART/GoatPluginAppsflyer" "AppsFlyerSdkManager" "$LIB/appsflyer"
pack_xcframework_zip "$ART/GoatPluginFacebook" "FacebookSdkManager" "$LIB/facebook"
pack_xcframework_zip "$ART/GoatPluginFirebase" "FirebaseSdkManager" "$LIB/firebase"
pack_xcframework_zip "$ART/GoatPluginTiktok" "TiktokSdkManager" "$LIB/tiktok"
pack_xcframework_zip "$ART/GoatPluginApplovin" "MaxSdkManager" "$LIB/max-only-manager"
pack_xcframework_zip "$ART/GoatPluginVK" "VKSdkManager" "$LIB/vk"
pack_xcframework_zip "$ART/GoatPluginNaver" "NaverSdkManager" "$LIB/naver"

pack_xcframework_zip "$ART/GoatPluginTiktok" "TikTokBusinessSDK" "$LIB/tiktok"
pack_xcframework_zip "$ART/GoatPluginVK" "VKID" "$LIB/vk/VKID"
pack_xcframework_zip "$ART/GoatPluginVK" "VKIDCore" "$LIB/vk/VKIDCore"
zip_xcfw "$LIB/vk/VKCaptchaSDK/VKCaptchaSDK.xcframework" "$ART/GoatPluginVK/VKCaptchaSDK.xcframework.zip"
zip_xcfw "$LIB/naver/NidThirdPartyLogin.xcframework" "$ART/GoatPluginNaver/NidThirdPartyLogin.xcframework.zip"
zip_xcfw "$LIB/naver/NidCore.xcframework" "$ART/GoatPluginNaver/NidCore.xcframework.zip"

CORE_SRC="$SPM/GoatSDKCore/Sources/GoatSDKCore"
mkdir -p "$CORE_SRC"
rm -rf "$CORE_SRC/GoatSource.bundle"
ditto "$LIB/GoatSDK/GoatSource.bundle" "$CORE_SRC/GoatSource.bundle"
cp "$LIB/GoatSDK/SDKEmpty.swift" "$CORE_SRC/"
[[ -f "$LIB/GoatSDK/PrivacyInfo.xcprivacy" ]] && cp "$LIB/GoatSDK/PrivacyInfo.xcprivacy" "$CORE_SRC/"

VK_SRC="$SPM/GoatSDKPlugins/Sources/GoatPluginVK"
mkdir -p "$VK_SRC"
rm -rf "$VK_SRC/VKID-Resources.bundle" "$VK_SRC/VKID-Core-Resources.bundle" "$VK_SRC/VKCaptchaSDKResources.bundle"
ditto "$LIB/vk/VKID/VKID-Resources.bundle" "$VK_SRC/VKID-Resources.bundle"
ditto "$LIB/vk/VKIDCore/VKID-Core-Resources.bundle" "$VK_SRC/VKID-Core-Resources.bundle"
ditto "$LIB/vk/VKCaptchaSDK/VKCaptchaSDKResources.bundle" "$VK_SRC/VKCaptchaSDKResources.bundle"

echo "Artifacts updated (all *.xcframework.zip) under $ART"
"$SPM/Scripts/compute-checksums.sh"
