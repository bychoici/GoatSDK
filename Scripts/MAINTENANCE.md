# Goat iOS SPM — 日常发版与维护

本文面向 **内部** 维护：Core 与各 Plugin 的编译、Artifactory、SPM 仓更新。合作方集成说明见仓库根目录 [`README.md`](../README.md)。

---

## 1. 目录与环境

| 路径 | 作用 |
|------|------|
| `~/Desktop/Project/ios_gb` | 源码、`GoatSpace.xcworkspace`、编译入口 |
| `~/Desktop/GOAT_LIB/spm` | 合作方 **SPM Git 仓**（本仓库） |
| `~/Desktop/GOAT_LIB` | Artifactory zip 落盘（`vk.zip` 等）；**勿**放入 ios_gb 整仓副本 |

```bash
export IOS_GB="${IOS_GB:-$HOME/Desktop/Project/ios_gb}"
export GOAT_LIB="${GOAT_LIB:-$HOME/Desktop/GOAT_LIB}"
export GOAT_SPM_ROOT="${GOAT_SPM_ROOT:-$HOME/Desktop/GOAT_LIB/spm}"   # --publish-git 时
```

上传凭证（仅 `--upload`）：

```bash
cd "$GOAT_SPM_ROOT/Scripts"
source sdk-upload.env    # 见 sdk-upload.env.example，勿提交密码
```

配置清单：`Scripts/release-manifest.json`（ModuleKey、Artifactory id、upload 目录映射）。

---

## 2. `release-module.sh` 做什么

```bash
./release-module.sh <ModuleKey> <版本> [--upload] [--publish-git]
```

| 阶段 | 默认 | `--upload` | `--publish-git` |
|------|------|------------|-----------------|
| xcframework 编译 | ✅ → `spm/.release-staging/<libDir>/` | 同左 | 同左 |
| 更新 SPM | ✅ `Versions.json` + `prepare-artifacts.sh` | 同左 | + `validate` + git push |
| Artifactory | ❌ | ✅ 打 zip 并上传 | 可选 |
| Git 对外 tag | ❌ | ❌ | **仅 `sdk-ios`** → `packageReleaseTag` |

- **插件** `--publish-git`：仅提交 `Versions.json`、`Artifacts/checksums.txt`、`Artifacts/<GoatPlugin*>/`（**不打**插件版本 tag）。
- **Core** `--publish-git`：另含 `GoatSDKCore/Sources/GoatSDKCore/`，并打 **Git tag = Core 版本号**。
- 不带 `--upload` 时不生成 Artifactory zip（避免误打包脏目录）。

---

## 3. Core（`sdk-ios`）

**何时发**：`GoatSDK` / `GoatBasic` / `GoatSource.bundle` 变更，或对外统一升版本。

合作方 Xcode **Exact Version** = `Versions.json` → **`packageReleaseTag`**（与各插件 `podspecVersion` 无关）。

```bash
cd "$GOAT_SPM_ROOT/Scripts"
./release-module.sh sdk-ios 5.10.7 --upload --publish-git   # Artifactory + SPM + tag
./release-module.sh sdk-ios 5.10.7 --publish-git           # 仅 SPM + tag
./release-module.sh sdk-ios 5.10.7 --upload                  # 仅本地 + Artifactory
```

Core 会从 `ios_gb/example-ios-objc/GOAT_LIB/Goat/` 同步 `GoatSource.bundle`、`SDKEmpty.swift` 到 `GoatSDKCore/Sources/GoatSDKCore/`。

---

## 4. 各 Plugin 对照

版本号写入命令第二个参数，并落到 `Versions.json` 对应 `GoatPlugin*` 的 `podspecVersion`。

| ModuleKey | SPM Product | Artifactory id | zip 文件 | staging `libDir` | `--upload` 第三方目录（相对 ios_gb） |
|-----------|-------------|----------------|----------|------------------|--------------------------------------|
| `AppsFlyerSdkManager` | GoatPluginAppsflyer | plugin-ios-appsflyer | appsflyer.zip | appsflyer | `GOAT_LIB/AppsFlyer` |
| `FacebookSdkManager` | GoatPluginFacebook | plugin-ios-facebook | facebook.zip | facebook | `GOAT_LIB/Facebook` |
| `FirebaseSdkManager` | GoatPluginFirebase | plugin-ios-firebase | firebase.zip | firebase | `GOAT_LIB/Firebase` |
| `TiktokSdkManager` | GoatPluginTiktok | plugin-ios-tiktok | tiktok.zip | tiktok | `GOAT_LIB/Tiktok` |
| `VKSdkManager` | GoatPluginVK | plugin-ios-vk | vk.zip | vk | `GOAT_LIB/VK` |
| `NaverSdkManager` | GoatPluginNaver | plugin-ios-naver | naver.zip | naver | `GOAT_LIB/Naver` |
| `MaxSdkManager` | GoatPluginApplovin | plugin-ios-max | max.zip | max | `GOAT_LIB/Max` |

**常用命令**（以 VK 为例）：

```bash
./release-module.sh VKSdkManager 1.6.0 --upload --publish-git   # SPM + framework 客户 zip
./release-module.sh VKSdkManager 1.6.0 --publish-git          # 仅更新 SPM Artifact
./release-module.sh VKSdkManager 1.6.0 --upload               # 仅 Artifactory
```

zip 内仅含 `*SdkManager.xcframework` + 上表目录（`release-manifest.json` 的 `zipIncludes`）。

---

## 5. 第三方 SDK：编译 vs 上传

### 5.1 编 `*SdkManager`（ios_gb 工程）

| 插件 | 编译期依赖 | 发版前注意 |
|------|------------|------------|
| AppsFlyer / Facebook / Firebase / TikTok | `GOAT_LIB` 下预置 xcframework + 工程配置 | 升级官方 SDK 先更新 `example-ios-objc/GOAT_LIB/...` |
| **VK** | SPM `vkid-ios-sdk` **2.9.5**（`VKSdkManager.xcodeproj`） | `xcodebuild -resolvePackageDependencies -workspace GoatSpace.xcworkspace -scheme VKSdkManager` |
| **Naver** | SPM `naveridlogin-sdk-ios-swift` **5.1.0** | 同上，scheme `NaverSdkManager` |
| **Max** | 主要为 Goat Manager；适配器在合作方 `Package.swift` / zip 内 `Max/` | 升 MAX 时改 `Package.swift` pin，见 `Versions.json` → `notes` |

含 **Swift** 的插件（VK、Naver）：Target 须为 **动态 Framework**，且 **`BUILD_LIBRARY_FOR_DISTRIBUTION = YES`**，否则 archive 无 `.swiftinterface`，`create-xcframework` 会失败。

### 5.2 `--upload` zip（仍用手动 framework 的合作方）

从 `uploadExtras` 拷贝整目录进 zip。其中 **VK / Naver** 目录需自行用**当前 Xcode** 维护为与 `Versions.json` notes 一致的 xcframework（编插件走 SPM，不等同于 zip 内文件自动更新）。

### 5.3 SPM 合作方 — 官方 Git 版本

以 `Versions.json` → **`notes`** 为准；升级时同步改根目录 **`Package.swift`**（及 `GoatSDKPlugins/Package.swift` 若需要）：

| 模块 | 说明 |
|------|------|
| GoatPluginAppsflyerSPM | AppsFlyerFramework 7.0.4 |
| GoatPluginFirebaseSPM | firebase-ios-sdk 13.1.0 + GoogleSignIn-iOS 10.1.0 |
| GoatPluginTiktokSPM | TikTokBusinessSDK 1.6.1，vendored 于 `Artifacts/GoatPluginTiktok` |
| GoatPluginVKSPM | VKID 2.9.5（vkid-ios-sdk） |
| GoatPluginNaverSPM | NidThirdPartyLogin 5.1.0 |
| GoatPluginApplovin* | 各 MAX adapter 见 notes / `Package.swift` |

**TikTok**：勿改回官方 `tiktok-business-ios-sdk` Git 依赖（与 Pangle `AdsGlobalPackage` 重名会导致 SPM 解析失败）。

---

## 6. 推荐发版节奏

```
ios_gb 改代码
  →（可选）更新 example-ios-objc/GOAT_LIB/<第三方>  （framework / upload 客户）
  →（VK/Naver）resolvePackageDependencies
  → 单插件 release-module.sh <Plugin> <ver> [--upload] [--publish-git]
  → Core 定稿：release-module.sh sdk-ios <X.Y.Z> --upload --publish-git
```

- 只改单插件：可只 push **spm main**（无新 package tag）；合作方若钉死旧 Core tag，需等下一次 **sdk-ios** 发版或换本地 spm 调试。
- 对外统一版本：**必须**执行 `sdk-ios --publish-git`；通知合作方 **Reset Package Caches** 后 Exact 指向新 tag。

---

## 7. 发版前检查

1. `GOAT_LIB` 未指向 ios_gb 目录  
2. `ios_gb`：CocoaPods 变更后 `pod install`  
3. VK / Naver：Package resolve 成功  
4. `--upload`：对应 `GOAT_LIB` 子目录存在且版本正确  
5. `./Scripts/validate.sh`（`--publish-git` 会自动执行）  
6. Demo：冷启动在 `didFinishLaunching` 调用 `initSDK`（避免 AF 等未 init 即 `DidBecomeActive`）

---

## 8. 其它命令

| 场景 | 命令 |
|------|------|
| 仅刷新某一模块 Artifact（staging 已有 xcframework） | `GOAT_SPM_PREPARE_SCOPE=GoatPluginVK ./prepare-artifacts.sh` |
| 刷新全部（需各 staging 或 GOAT_LIB 目录齐全） | `./prepare-artifacts.sh` |
| 校验 Package | `./validate.sh` |
| 单模块本地编 xcframework | `./export-xcframework.sh --workspace ...`（一般由 release-module 调用） |

---

## 9. 合作方两种接入（简述）

| 方式 | 做法 |
|------|------|
| **SPM** | 添加本 Git 仓 → Exact **`packageReleaseTag`** → 勾选 `GoatSDKCore` + 所需 `GoatPlugin*` → **Other Linker Flags: `-ObjC`** |
| **Framework / 内网** | 下载 Artifactory `plugin-ios-*` zip → 链 `*SdkManager.xcframework` + zip 内第三方目录（与 demo `GOAT_LIB` 布局一致） |

当前模块版本与第三方 pin：一律以 **[`Versions.json`](../Versions.json)** 为准。
