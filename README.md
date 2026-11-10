# Goat Games iOS SDK (Swift Package Manager)

单 Git 仓库 + **Exact tag** 分发（SPM）。对外版本号 = [`Versions.json`](Versions.json) 中的 **`packageReleaseTag`**（与 Core 发版号一致）。

## 要求

- iOS 15.0+
- Xcode 16+（推荐与发版方一致的最新稳定版）

## Products

按需勾选：`GoatSDKCore`、`GoatPluginAppsflyer`、`GoatPluginFacebook`、`GoatPluginFirebase`、`GoatPluginTiktok`、`GoatPluginVK`、`GoatPluginNaver`、`GoatPluginApplovin`。

各模块构建版本与第三方 SPM 依赖说明见 [`Versions.json`](Versions.json)（`modules` 与 `notes`）。

## 集成步骤

1. Xcode → **File → Add Package Dependencies…** → 本仓库 URL  
2. **Dependency Rule**：**Exact Version** = `packageReleaseTag`（例如 `5.10.6`）  
3. App Target → Frameworks → 勾选 `GoatSDKCore` 及需要的 `GoatPlugin*`  
4. **Build Settings → Other Linker Flags**：`-ObjC`  
5. 可选 weak link（General → Frameworks）：AdSupport、AdServices、CoreTelephony、StoreKit、AppTrackingTransparency、SwiftUI、WebKit  

仅链 `GoatSDKCore` 即可开发；接入某渠道时再添加对应 `GoatPlugin*`。

## 资源

`GoatSource.bundle` 由 `GoatSDKCore` target 打入 App，无需在宿主工程手工拷贝 bundle。

## 仍使用 Framework / 内网 zip 的客户

通过 Artifactory 获取 `sdk-ios` 与各 `plugin-ios-*` 包，解压后按包内目录链接 `*SdkManager.xcframework` 与附带的第三方目录。布局与 Goat 官方 demo 中 `GOAT_LIB` 一致。

---

**内部发版与日常维护**：[`Scripts/MAINTENANCE.md`](Scripts/MAINTENANCE.md)
