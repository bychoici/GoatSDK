# Goat Games iOS SDK (Swift Package Manager)

单 **Git 仓库 + Exact tag** 对外分发（**仅 SPM**，不再维护 CocoaPods trunk）。合作方跟踪 **`packageReleaseTag`**（与 Core 发版号一致）。

## Products

| Product | 模块版本字段（`Versions.json`） | 当前版本 |
|---------|------------------------------|----------|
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
| 根目录 `Package.swift` | **推荐**：一次 Add Package，按需勾选 Product |
| [`GoatSDKCore/`](GoatSDKCore/) | 可选：Package Directory = `GoatSDKCore`，仅解析 Core |
| [`GoatSDKPlugins/`](GoatSDKPlugins/) | 可选：子目录插件清单（同仓，非独立 Git） |
| [`Artifacts/`](Artifacts/) | Goat 二进制 `*.xcframework.zip` |
| [`GoatSDKCore/Sources/GoatSDKCore/`](GoatSDKCore/Sources/GoatSDKCore/) | `GoatSource.bundle`、`SDKEmpty.swift`（SPM 资源） |

## 集成（合作伙伴）

1. Xcode → **File → Add Package Dependencies…**
2. 填写本仓库 **根 URL**（单一 Git 仓库）
3. **Exact Version** = 对外 tag（与 `Versions.json` → `packageReleaseTag` / Core 版本一致）
4. App Target 勾选 **`GoatSDKCore`** + 需要的 **`GoatPlugin*`**
5. **Other Linker Flags** 添加 **`-ObjC`**

只链 Core 即可开发；加插件时再勾选对应 Product，插件 target 会传递依赖 `GoatSDKCore`。

### `GoatSource.bundle` / `SDKEmpty.swift`

源文件固定为 ios_gb 工程内：

- `example-ios-objc/GOAT_LIB/Goat/GoatSource.bundle`
- `example-ios-objc/GOAT_LIB/Goat/SDKEmpty.swift`

`sdk-ios` 发版会复制到 `GOAT_LIB/GoatSDK/`（Artifactory zip）；`prepare-artifacts.sh` 再同步到 `GoatSDKCore/Sources/GoatSDKCore/`，由 SPM `resources` 打入 App。

## 发版（内部）

```bash
cd spm/Scripts
source sdk-upload.env

./release-module.sh sdk-ios 5.10.2 --upload --publish-git   # Core + 资源 + tag
./release-module.sh FirebaseSdkManager 1.19 --upload        # 单插件 Artifacts
```

- `prepare-artifacts.sh` 从上述 `GOAT_LIB/Goat/` 同步资源；`validate.sh` 检查 bundle 目录存在。

环境变量：`IOS_GB`、`GOAT_LIB`、`GOAT_SPM_ROOT`（`--publish-git` 时可选指向 clone 根目录）。

详见 [`spm.txt`](spm.txt)。

## 设计说明

- Goat 二进制经 `export-xcframework.sh` → `GOAT_LIB` → `prepare-artifacts.sh` → `Artifacts/`。
- 第三方：Naver / VK 走官方 Git SPM；**TikTok** 使用 Artifacts 内 `TikTokBusinessSDK.xcframework.zip`（1.6.1），勿使用官方 `tiktok-business-ios-sdk` Git 包（与 AppLovin Pangle 的 `AdsGlobalPackage` SPM target 重名会导致解析失败）。若同时接 Applovin + TikTok，注意 Pangle 可能另带一份 TikTok，需按业务评估是否同时启用两插件。
- 插件模块版本见 `Versions.json` 的 `podspecVersion` 字段（历史字段名，表示 SPM/Artifactory 模块号，与 CocoaPods 无关）。
