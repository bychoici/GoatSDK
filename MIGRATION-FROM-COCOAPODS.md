# CocoaPods → SPM 迁移操作指引（Goat iOS SDK）

面向 **原生 Xcode 工程**（含 Unity 导出 iOS 工程）。版本以本仓 [`Versions.json`](Versions.json) 为准（示例：`packageReleaseTag` **5.12.4**）。

---

## 一、先弄清两条集成路线的区别

| 维度 | CocoaPods（旧） | SPM（新） |
|------|-----------------|-----------|
| 依赖描述 | `Podfile` + `pod install` | Xcode **Add Package Dependencies** 或 `Package.swift` |
| Goat 二进制 | Artifactory zip（podspec `:http`） | 本仓 `Artifacts/*.xcframework.zip` |
| 第三方 SDK | Pod 里 `spec.dependency`（如 AppsFlyer 7.0.4） | 由 Goat **Package.swift 自动 pin** 官方 Git，**勿再单独 pod** |
| 系统库 | Pod 常要求在 Target 手拖一堆 Framework | **由 SPM `linkerSettings` 传递**，Target **不要**再手动加系统库 |
| 工程打开方式 | **`*.xcworkspace`** | **`*.xcodeproj`**（无 Pods） |
| iOS 最低版本 | 15.0 | 15.0（`Package.swift` `platforms`） |

业务 API（`GoatSDK.h`、各 `*SdkManager`、初始化与事件）与 CocoaPods 路径 **一致**；变的是 **依赖管理与链接方式**。

---

## 二、Pod 名称 → SPM Product 对照

| CocoaPods（常见） | SPM Product | 说明 |
|-------------------|-------------|------|
| `GoatSDKCore` / `GoatSDKBasic` | **`GoatSDKCore`** | 内含 GoatSDK + GoatBasic 二进制与 `GoatSource.bundle` |
| `GoatPluginAppsflyer` | **`GoatPluginAppsflyer`** | 第三方：AppsFlyerFramework **7.0.4**（自动） |
| `GoatPluginFacebook` | **`GoatPluginFacebook`** | Facebook iOS SDK **17.0.0**（自动） |
| `GoatPluginFirebase` | **`GoatPluginFirebase`** | Firebase **13.1.0** + GoogleSignIn **10.1.0**（自动） |
| `GoatPluginTiktok` | **`GoatPluginTiktok`** | TikTok **vendored**（Artifacts，勿再加官方 TikTok Git） |
| `GoatPluginVK` | **`GoatPluginVK`** | VKID **3.0.0**（自动） |
| `GoatPluginNaver` | **`GoatPluginNaver`** | Nid **vendored**（勿用官方 Naver SPM） |
| `GoatPluginApplovin`（+ 一堆 mediation pod） | **`GoatPluginApplovin`** + 按需 **`GoatPluginApplovinMediation*`** | Core **必须**含 AppLovinSDK，**不可**只链 Manager 或单独官方 MAX 包顶替 |

**未在 SPM 主线维护的 Pod**（如 TopOn、AdMob、Adjust 等独立 podspec）：迁移前与 SDK 团队确认是否仍走 **Framework/Artifactory** 或其它方案。

---

## 三、迁移前准备

1. 记录当前 `Podfile` 里所有 `Goat*` 与第三方 pod 及版本。
2. 确认 Mac 能访问 **GitLab**（内网/VPN）：

   ```bash
   git ls-remote https://github.com/bychoici/GoatSDK.git
   ```

3. 公网 GitHub 无需 GitLab 账号；若 Xcode 解析慢，可检查网络或代理。
4. 对齐目标版本：SPM 使用 **`Versions.json` → `packageReleaseTag`**（Core），插件能力以同文件 `modules.*.podspecVersion` / `notes` 为准。

---

## 四、步骤 1：移除 CocoaPods

1. 关闭 Xcode。
2. 备份工程。
3. 删除（或移出工程目录）：
   - `Pods/`
   - `Podfile`、`Podfile.lock`
   - `*.xcworkspace`（仅 CocoaPods 生成的那份）
4. 用 **`*.xcodeproj`** 打开工程（不要用旧 workspace）。
5. 在 Target → **Build Phases** 删除：
   - `[CP] Check Pods Manifest.lock`
   - `[CP] Embed Pods Frameworks` / `Copy Pods Resources` 等 **所有 `[CP]`** 脚本。
6. **Build Settings** 清理 Pods 注入项（若仍存在）：
   - `PODS_ROOT`、`PODS_CONFIGURATION_BUILD_DIR` 等引用。
7. **General → Frameworks, Libraries, and Embedded Content**：
   - 删除为适配旧 Pod **手拖的系统库**（UIKit、StoreKit、libc++、WebKit 等）。
   - 保留业务自身需要的非 Goat 库（如 QMUIKit 子工程等）。
   - **Goat 相关也应去掉**，稍后由 SPM 重新添加。

---

## 五、步骤 2：添加 Goat SPM

1. **File → Add Package Dependencies…**（不要选 Package Collection）。
2. URL（以贵司当前发版仓为准）：

   ```text
   https://github.com/bychoici/GoatSDK.git
   ```

3. **Dependency Rule**：**Exact Version** = `Versions.json` 的 **`packageReleaseTag`**（如 `5.12.4`）。
4. 选择 App Target，勾选 Product：
   - 必选：**`GoatSDKCore`**
   - 按需：**`GoatPlugin*`**（与旧 Podfile 中 Goat 插件一一对应）。
5. **MAX**：
   - 必选 **`GoatPluginApplovin`**（Manager + AppLovinSDK 捆绑，不可解耦）。
   - 各广告源加 **`GoatPluginApplovinMediationGoogle`** 等；过渡期可用 **`GoatPluginApplovinMediationAll`**。
   - 详见本仓 [`README.md`](README.md) 与内部 `Max/README-Adapters.md` 思路一致。

添加成功后，Target 的 **Frameworks** 里应主要是 **Goat 的 SPM Product**，**不要**再手动加系统 Framework。

---

## 六、步骤 3：Build Settings（从 podspec 迁到工程）

CocoaPods 曾在 `GoatSDKCore.podspec` 里注入的项，请在 **App Target** 手动保留：

| 设置 | 值 |
|------|-----|
| **Other Linker Flags** | **`-ObjC`**（必须） |
| **ENABLE_BITCODE** | **NO** |
| **Runpath Search Paths** | `$(inherited)`、`@executable_path/Frameworks`、`/usr/lib/swift` |
| **CLANG_ENABLE_MODULES** | **YES** |

Unity / 混合工程：同上，并确保 **Swift 5**、Modules 开启。

**不要**为 Goat 再设一堆 **Linked Frameworks**（Accelerate、AdSupport 等）；`GoatSDKCore` 的 `Package.swift` 已通过 `linkerSettings` 声明。

---

## 七、步骤 4：资源与配置（一般不用改）

| 项目 | CocoaPods | SPM |
|------|-----------|-----|
| `GoatSource.bundle` | pod `resource` | 随 **`GoatSDKCore`** 打入 App |
| `GoogleService-Info.plist` | 仍在 App 工程 | 仍在 App 工程（Firebase 插件时） |
| 业务初始化代码 | 不变 | 不变 |

---

## 八、第三方 SDK：切勿「双轨」

迁移后 **不要再**在 Podfile 或其它 SPM 里单独加与 Goat 重复的第三方，否则会 **重复符号 / 版本冲突**。

| 渠道 | SPM 下正确做法 |
|------|----------------|
| AppsFlyer / Facebook / Firebase / VK | 只链 **`GoatPlugin*`**，版本由 Goat `Package.swift` pin |
| TikTok | 只链 **`GoatPluginTiktok`**（vendored），**不要**再加 `tiktok-business-ios-sdk` Git |
| Naver | 只链 **`GoatPluginNaver`**（vendored），**不要**官方 Nid SPM |
| MAX | 只链 **`GoatPluginApplovin` (+ Mediation*)**，**不要**单独加官方 `AppLovinSDK` 顶替 Core |

官方 pin 以 **`Versions.json` → `notes`** 为准。

---

## 九、版本升级（迁移后日常）

| 场景 | 做法 |
|------|------|
| 升 Core | 将 SPM 包版本改为新 **`packageReleaseTag`** |
| 只升某渠道 | 通常仍跟 Core tag；插件二进制在同 tag 的 `Artifacts` 内，见 release 说明 |
| 解析异常 | **File → Packages → Reset Package Caches**，再 **Resolve Package Versions** |

**不要**用 CocoaPods 的 `plugin-ios-*` zip 与 SPM 混链同一 Target。

---

## 十、验证清单

- [ ] 工程仅用 `.xcodeproj` 打开，无 `Pods`、无 `[CP]` 脚本
- [ ] **Package Dependencies** 中 Goat 仓版本 = 目标 `packageReleaseTag`
- [ ] Target 已链 **`GoatSDKCore`** + 所需 **`GoatPlugin*`**
- [ ] **Other Linker Flags** 含 **`-ObjC`**
- [ ] **无**手拖系统库 / 旧 Goat xcframework / 重复第三方
- [ ] `#import <GoatSDK/GoatSDK.h>` 编译通过
- [ ] 冷启动在 `didFinishLaunching` 调用 SDK 初始化（与旧集成一致）
- [ ] 实机跑通：登录、支付、归因、广告等你启用的渠道

---

## 十一、常见问题

### 1. “Please make sure it is a package collection URL”

进了 **Package Collection** 入口；应使用 **Add Package Dependencies**，填 **Git 仓库 URL**，并保证 GitLab 已登录/VPN。

### 2. 大量 duplicate symbol

仍保留旧 Pod 第三方、或同时链了官方 Firebase/AppsFlyer 与 `GoatPlugin*`。去掉重复依赖。

### 3. Naver `FTj` / duplicate

勿链官方 Nid SPM；仅 **`GoatPluginNaver`**。

### 4. TikTok 解析失败 / Pangle 冲突

勿改 Goat 包去拉官方 TikTok Git（与 MAX Pangle 等同源冲突），见 `Versions.json` notes。

### 5. 仍想用 Artifactory zip、不用 SPM

走 **Framework 集成**（下载 `sdk-ios-*.zip`、`plugin-ios-*.zip`），与 SPM 是 **另一条线**，不要与 SPM 混在同一 Target。

---

## 十二、参考

- SPM 集成摘要：[`README.md`](README.md)
- 版本与第三方说明：[`Versions.json`](Versions.json)
- SPM 示例工程（无 Pod）：内部 `Project-Demo/example-ios-objc-spm`