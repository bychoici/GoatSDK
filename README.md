# Goat Games iOS SDK (Swift Package Manager)


## Products

必须添加：`GoatSDKCore`、
按需添加：`GoatPluginAppsflyer`、`GoatPluginFacebook`、`GoatPluginFirebase`、`GoatPluginTiktok`、`GoatPluginVK`、`GoatPluginNaver`、`GoatPluginApplovin`。

**AppLovin MAX**：必须先添加 `GoatPluginApplovin`（**默认捆绑** `MaxSdkManager` + **AppLovinSDK** + **Google / Chartboost / Liftoff** adapter，Core 与 MAX 不可解耦）。其余 mediation（Meta、Mintegral、Pangle 等）按需添加 `GoatPluginApplovinMediation*`；迁移期可用 `GoatPluginApplovinMediationAll`（不含已默认捆绑的三家网络）。

各模块构建版本与第三方 SPM 依赖说明见 [`Versions.json`](Versions.json)（`modules` 与 `notes`）。

## 仓库地址（SPM）

```text
https://github.com/bychoici/GoatSDK.git
```

## 集成步骤

1. Xcode → **File → Add Package Dependencies…** → 上列 URL  
2. **Dependency Rule**：**Exact Version** = [`Versions.json`](Versions.json) 中的 `packageReleaseTag`（与 Core 二进制内 `GOAT_SDK_VERSION` 一致，见 `Versions.json`）  
3. App Target → Frameworks → 勾选 `GoatSDKCore` 及需要的 `GoatPlugin*`  
4. **Build Settings → Other Linker Flags**：`-ObjC`
5. **Build Settings**（Unity / 非 SPM 工程）：`ENABLE_BITCODE` = NO；`Runpath Search Paths` 含 `@executable_path/Frameworks` 与 `/usr/lib/swift`；**Enable Modules** = YES；Swift 5。  

仅链 `GoatSDKCore` 即可开发；接入某渠道时再添加对应 `GoatPlugin*`。

## 资源

`GoatSource.bundle` 由 `GoatSDKCore` target 打入 App，无需手工拷贝 bundle。

