# Goat Games iOS SDK (Swift Package Manager)

与 [`../cocoapods`](../cocoapods) 中维护的 CocoaPods 规格一一对应的 SPM 分发仓库。

## Products

| Product | 原 CocoaPods | 当前版本 |
|---------|--------------|----------|
| `GoatSDKCore` | `GoatSDKCore` | 5.10.0 |
| `GoatPluginApplovin` | `GoatPluginApplovin` | 2.8 |
| `GoatPluginAppsflyer` | `GoatPluginAppsflyer` | 1.10 |
| `GoatPluginFacebook` | `GoatPluginFacebook` | 1.9 |
| `GoatPluginFirebase` | `GoatPluginFirebase` | 1.19 |
| `GoatPluginNaver` | `GoatPluginNaver` | 1.0.2 |
| `GoatPluginTiktok` | `GoatPluginTiktok` | 1.2 |
| `GoatPluginVK` | `GoatPluginVK` | 1.4 |

版本明细见 [`Versions.json`](Versions.json)。

## 要求

- iOS 15.0+
- Xcode 16+（Firebase iOS SDK 12.x 的 SPM 需要 Swift tools 6.0）

## 仓库结构

| 路径 | 用途 |
|------|------|
| [`GoatSDKCore/`](GoatSDKCore/) | **仅 Core**，无第三方 SPM 依赖（推荐先集成验证） |
| [`GoatSDKPlugins/`](GoatSDKPlugins/) | 全部插件 + Firebase / AppLovin 等依赖 |
| 根目录 `Package.swift` | 聚合上述两者，Product 名称与 CocoaPods 一致 |

**仅要 Core 时**：Xcode 添加 Package 时在 **Package Directory** 填 `GoatSDKCore`（仓库 URL 不变）。

## 集成（合作伙伴）

1. Xcode → **File → Add Package Dependencies…**
2. 填写本 Git 仓库 URL（由 Goat Games 提供）
3. 仅 Core：Package Directory = **`GoatSDKCore`**；要插件：用仓库根目录默认 `Package.swift`
4. 版本选择 **Exact** `5.10.0`（或最新 tag）
5. 为 App Target 勾选需要的 **Product**（至少包含 `GoatSDKCore`）
6. 在 Target → **Build Settings → Other Linker Flags** 添加 `-ObjC`

按需插件示例（对应原 Podfile）：

- `GoatSDKCore` — 必选  
- `GoatPluginFirebase` — Firebase  
- `GoatPluginFacebook` — Facebook  
- `GoatPluginAppsflyer` — AppsFlyer  
- `GoatPluginApplovin` — AppLovin MAX  
- `GoatPluginTiktok` — TikTok  

## 发版（内部）

### 流水线：Xcode 导出 → 上传 Artifactory → 更新 SPM

```bash
cd spm/Scripts
cp sdk-upload.env.example sdk-upload.env   # 填写 GOAT_UPLOAD_*，勿提交 git
source sdk-upload.env

# 核心 SDK（GoatSDK + GoatBasic + 资源 → GoatSDK.zip / sdk-ios）
./release-module.sh sdk-ios 5.10.1 --upload

# 一条命令：构建 + 上传 + 更新 SPM + validate + git commit/tag/push（对外发版）
./release-module.sh sdk-ios 5.10.1 --upload --publish-git

# 单个 SdkManager（见 release-manifest.json）
./release-module.sh MaxSdkManager 2.8 --upload
./release-module.sh AppsFlyerSdkManager 1.10 --upload

# 只构建+打 zip，不上传
./release-module.sh GoatSDK 5.10.1

# 只构建，不跑 prepare-artifacts
./release-module.sh FirebaseSdkManager 1.19 --skip-spm
```

环境变量：`IOS_GB`（默认 `~/Desktop/Project/ios_gb`）、`GOAT_LIB`（默认 `~/Desktop/GOAT_LIB`）、**`GOAT_SPM_ROOT`**（可选，指向 **已 clone 的 spm Git 仓库根目录**；仅当当前 `GOAT_LIB/spm` 不是 git 仓库且要用 **`--publish-git`** 时设置）。

上传工具与参数说明见 [`../sdk_uploader/README.md`](../sdk_uploader/README.md)。

带 **`--upload`** 时会在 **构建前** 用 HTTP HEAD 检查 Artifactory 是否已有  
`…/sdk/<artifactId>/<version>/<artifactId>-<version>.zip`（**200 则报错退出**）。  
**`--publish-git`** 会同样提前检查本地/远程 **git tag**。紧急覆盖上传用 **`--force-upload`**（慎用）。

### Git tag（对外 SPM 才需要；本地调试可省略）

手动收尾，或使用 **`--publish-git`**（见上）。不可覆盖已存在的 tag。

可选环境变量：`GOAT_SPM_GIT_TAG`、`GOAT_SPM_GIT_BRANCH`（默认当前分支）、`GOAT_SPM_GIT_REMOTE`（默认 `origin`）、`GOAT_SPM_GIT_MESSAGE`。

详细步骤见 [`spm.txt`](spm.txt)。

## 设计说明

- **Goat 自有二进制**（`*SdkManager.framework`、`GoatSDK` / `GoatBasic`）位于 [`Artifacts/`](Artifacts/)，由脚本从 `GOAT_LIB` 解压目录生成，布局与 Artifactory 的 `sdk-ios-*.zip` / `plugin-ios-*.zip` 一致。
- **统一 XCFramework**：SPM 只认 zip 根目录下的 **一个 `.xcframework`**（见各 `Package.swift` 的 `binaryTarget`）。`prepare-artifacts.sh` 会把你放在 `GOAT_LIB` 里的产物统一打成 `Artifacts/**/*.xcframework.zip`，**与 SPM 一步对齐**，无需再维护 `.framework.zip`。
  - 已是 **`.xcframework`**（如 TikTok / Naver / VKCaptcha）：直接 zip。
  - **真机 + 模拟器** 两个 `.framework`：放到同一目录下的 `device/`、`simulator/`，脚本用 `xcodebuild -create-xcframework` 合并（见 `Scripts/build-xcframeworks-from-xcode.sh`）。
  - 仅 **真机单 slice** `.framework`（当前 `GoatSDK.zip`）：脚本会包一层最小 xcframework（与原先 CocoaPods 一致；模拟器需按上一步补 slice）。
- **第三方 SDK**：Firebase、Facebook、AppsFlyer、AppLovin MAX（及 mediation）走官方 SPM；**TikTok** 与 **Naver / VK** 随插件 zip **binaryTarget** vendoring（避免与 AppLovin Pangle 的 `TikTokBusinessSDK` SPM 模块重名冲突）。
- **Yandex mediation**：CocoaPods 使用 adapter `8.6.0.0`，AppLovin SPM 若尚未发布对应 tag，当前 pin 为 `8.5.0.1`（见 `Versions.json` notes）。

## 与 CocoaPods 并行

旧项目可继续使用 `:podspec` 或私有 Specs；新项目推荐 SPM + 本仓库 tag。
