# Goat Games iOS SDK (Swift Package Manager)


## Products

必须添加：`GoatSDKCore`、
按需添加：`GoatPluginAppsflyer`、`GoatPluginFacebook`、`GoatPluginFirebase`、`GoatPluginVK`、`GoatPluginNaver`、`GoatPluginApplovin`。

**TikTok 事件（二选一）**：无 `GoatPluginApplovinMediationPangle` → **`GoatPluginTiktok`**（仓内 vendored zip，`GOAT_LIB/Tiktok`）；有 Pangle → **`GoatPluginTiktokWithPangle`**（与 MAX 共用 `AdsGlobalPackage` 的 TikTok）。勿同时勾选二者。

**AppLovin MAX**：必须先添加 `GoatPluginApplovin`（**默认捆绑** `MaxSdkManager` + **AppLovinSDK** + **Google / Chartboost / Liftoff** adapter，Core 与 MAX 不可解耦）。其余 mediation（Meta、Mintegral、Pangle 等）按需添加 `GoatPluginApplovinMediation*`；迁移期可用 `GoatPluginApplovinMediationAll`（不含已默认捆绑的三家网络）。

各模块构建版本与第三方 SPM 依赖说明见 [`Versions.json`](Versions.json)（`modules` 与 `notes`）。

## 仓库地址（SPM）

GoatSDK 主仓（见 [`RepositoryUrls.json`](RepositoryUrls.json) → `goatSdkSpmGitUrl`）：

```text
https://github.com/bychoici/GoatSDK.git
```

第三方 SDK 通过 **GitHub Swift Package** 解析（见 `Package.swift` → `dependencies` 与 [`Versions.json`](Versions.json) `notes`）。仓库内 `Artifacts/` 仅含 **GoatSDKCore** 与各 ***SdkManager** `.xcframework.zip`；**TikTok**、**Naver Nid** 无官方可替代 SPM 的仍随仓 zip。

历史 **整包 vendored** 发布见 git tag **`5.13.1-vendored-full`**（第三方全部 xcframework 落盘）；日常发版为 GitHub 直连模式。

## 工程要求（接入前必读）

Goat iOS SDK **Swift Package 集成仅支持符合 Apple 当前规范的 Xcode 工程**。仍在使用 **Legacy Build System（旧构建系统）** 或长期未升级的导出工程 **无法** 正确解析、链接 SPM 依赖（常见表现：Add Package 长时间停在 **Preparing to validate…**、Package Resolve 失败、Package Dependencies 异常）。**Apple 已弃用 Legacy 构建系统；贵方须先将工程升级为新格式，再按本文接入 GoatSDK。**

### 必须满足

| 项 | 要求 |
|----|------|
| Xcode | **15+**（建议与发版说明一致；部分 vendored 依赖可能要求更高版本） |
| 构建系统 | **New Build System（新构建系统，Default）** — **勿使用 Legacy Build System** |
| 工程 | 用当前 Xcode 打开工程/Workspace，若提示 **Upgrade Project / Compatibility** 须完成升级后再集成 |
| 集成入口 | 菜单 **File → Add Package Dependencies…** 可用，且能对 App Target 勾选 `GoatSDKCore` / `GoatPlugin*` |
| 部署与链接 | **iOS Deployment Target ≥ 15**；App Target **Other Linker Flags** 含 **`-ObjC`** |

### 从 Legacy 工程迁移（游戏研发自检）

1. **Xcode** → **File → Project Settings…**（或 Workspace 的 **Workspace Settings…**）  
2. **Build System** 选 **New Build System (Default)**，保存。  
3. 对工程执行 **Clean Build Folder**，必要时 **File → Packages → Reset Package Caches**，再重新 Resolve。  
4. Unity / 第三方导出壳：使用**支持 New Build System 与 SPM 的导出模板**重新生成或升级 iOS 工程，勿在旧壳上仅追加 Package 指望通过校验。  
5. 移除与 Goat 相关的**旧手动 framework / 重复 Embed**（改由 SPM 产物提供），避免 *Multiple commands produce* 等冲突。

完成上述升级后，再执行下文「集成步骤」。未完成升级的工程不属于 Goat SPM 支持范围，需由贵方 iOS 侧先完成工程现代化改造。

## 集成步骤

1. Xcode → **File → Add Package Dependencies…** → 上列 **GitHub** URL  
2. **Dependency Rule**：**Exact Version** = [`Versions.json`](Versions.json) 中的 `packageReleaseTag`（与 Core 二进制内 `GOAT_SDK_VERSION` 一致，见 `Versions.json`）  
3. App Target → Frameworks → 勾选 `GoatSDKCore` 及需要的 `GoatPlugin*`  
4. **Build Settings → Other Linker Flags**：`-ObjC`
5. **Build Settings**（Unity / 非 SPM 工程）：`ENABLE_BITCODE` = NO；`Runpath Search Paths` 含 `@executable_path/Frameworks` 与 `/usr/lib/swift`；**Enable Modules** = YES；Swift 5。  

仅链 `GoatSDKCore` 即可开发；接入某渠道时再添加对应 `GoatPlugin*`。

## 资源

`GoatSource.bundle` 由 `GoatSDKCore` target 打入 App，无需手工拷贝 bundle。

