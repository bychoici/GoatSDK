// swift-tools-version: 6.0
import PackageDescription

// Single root manifest for remote Git (tagged releases). Do not use .package(path:) here —
// nested local packages are "unstable" when resolving from a version tag.
// Core-only: add this repo with package directory `GoatSDKCore` (see README).
let package = Package(
    name: "GoatSDK",
    platforms: [.iOS(.v15)],
    products: [
        .library(name: "GoatSDKCore", targets: ["GoatSDKCoreProduct"]),
        .library(name: "GoatPluginApplovin", targets: ["GoatPluginApplovinProduct"]),
        .library(name: "GoatPluginAppsflyer", targets: ["GoatPluginAppsflyerProduct"]),
        .library(name: "GoatPluginFacebook", targets: ["GoatPluginFacebookProduct"]),
        .library(name: "GoatPluginFirebase", targets: ["GoatPluginFirebaseProduct"]),
        .library(name: "GoatPluginNaver", targets: ["GoatPluginNaverProduct"]),
        .library(name: "GoatPluginTiktok", targets: ["GoatPluginTiktokProduct"]),
        .library(name: "GoatPluginVK", targets: ["GoatPluginVKProduct"]),
    ],
    dependencies: [
        .package(url: "https://github.com/AppLovin/AppLovin-MAX-Swift-Package.git", exact: "13.6.4"),
        .package(url: "https://github.com/AppLovin/AppLovin-MAX-Swift-Package-Google.git", exact: "13110000.0.0"),
        .package(url: "https://github.com/AppLovin/AppLovin-MAX-Swift-Package-Meta.git", exact: "6220004.0.0"),
        .package(url: "https://github.com/AppLovin/AppLovin-MAX-Swift-Package-Mintegral.git", exact: "801070001.0.0"),
        .package(url: "https://github.com/AppLovin/AppLovin-MAX-Swift-Package-Pangle.git", exact: "803000800.0.0"),
        .package(url: "https://github.com/AppLovin/AppLovin-MAX-Swift-Package-UnityAds.git", exact: "4210000.0.0"),
        .package(url: "https://github.com/AppLovin/AppLovin-MAX-Swift-Package-BidMachine.git", exact: "308020000.0.0"),
        .package(url: "https://github.com/AppLovin/AppLovin-MAX-Swift-Package-Moloco.git", exact: "4110100.0.0"),
        .package(url: "https://github.com/AppLovin/AppLovin-MAX-Swift-Package-Yandex.git", exact: "8050001.0.0"),
        .package(url: "https://github.com/AppLovin/AppLovin-MAX-Swift-Package-Liftoff.git", exact: "7070601.0.0"),
        .package(url: "https://github.com/AppLovin/AppLovin-MAX-Swift-Package-Chartboost.git", exact: "9130000.0.0"),
        .package(url: "https://github.com/AppsFlyerSDK/AppsFlyerFramework.git", exact: "6.17.8"),
        .package(url: "https://github.com/facebook/facebook-ios-sdk", exact: "17.0.0"),
        .package(url: "https://github.com/firebase/firebase-ios-sdk", exact: "12.10.0"),
        .package(url: "https://github.com/google/GoogleSignIn-iOS", from: "8.0.0"),
    ],
    targets: [
        .binaryTarget(
            name: "GoatSDKBinary",
            path: "Artifacts/GoatSDKCore/GoatSDK.xcframework.zip"
        ),
        .binaryTarget(
            name: "GoatBasicBinary",
            path: "Artifacts/GoatSDKCore/GoatBasic.xcframework.zip"
        ),
        .target(
            name: "GoatSDKCore",
            dependencies: ["GoatSDKBinary", "GoatBasicBinary"],
            path: "GoatSDKCore/Sources/GoatSDKCore",
            resources: [
                .copy("GoatSource.bundle"),
                .copy("PrivacyInfo.xcprivacy"),
            ],
            linkerSettings: [
                .linkedLibrary("c++"),
                .linkedLibrary("sqlite3"),
                .linkedLibrary("z"),
                .linkedLibrary("compression"),
            ]
        ),

        .binaryTarget(
            name: "AppsFlyerSdkManagerBinary",
            path: "Artifacts/GoatPluginAppsflyer/AppsFlyerSdkManager.xcframework.zip"
        ),
        .target(
            name: "GoatPluginAppsflyer",
            dependencies: [
                "GoatSDKCore",
                "AppsFlyerSdkManagerBinary",
                .product(name: "AppsFlyerLib", package: "AppsFlyerFramework"),
            ],
            path: "GoatSDKPlugins/Sources/GoatPluginAppsflyer"
        ),

        .binaryTarget(
            name: "FacebookSdkManagerBinary",
            path: "Artifacts/GoatPluginFacebook/FacebookSdkManager.xcframework.zip"
        ),
        .target(
            name: "GoatPluginFacebook",
            dependencies: [
                "GoatSDKCore",
                "FacebookSdkManagerBinary",
                .product(name: "FacebookCore", package: "facebook-ios-sdk"),
                .product(name: "FacebookLogin", package: "facebook-ios-sdk"),
                .product(name: "FacebookShare", package: "facebook-ios-sdk"),
            ],
            path: "GoatSDKPlugins/Sources/GoatPluginFacebook"
        ),

        .binaryTarget(
            name: "FirebaseSdkManagerBinary",
            path: "Artifacts/GoatPluginFirebase/FirebaseSdkManager.xcframework.zip"
        ),
        .target(
            name: "GoatPluginFirebase",
            dependencies: [
                "GoatSDKCore",
                "FirebaseSdkManagerBinary",
                .product(name: "FirebaseAnalytics", package: "firebase-ios-sdk"),
                .product(name: "FirebaseAuth", package: "firebase-ios-sdk"),
                .product(name: "FirebaseCrashlytics", package: "firebase-ios-sdk"),
                .product(name: "FirebaseMessaging", package: "firebase-ios-sdk"),
                .product(name: "FirebaseRemoteConfig", package: "firebase-ios-sdk"),
                .product(name: "GoogleSignIn", package: "GoogleSignIn-iOS"),
            ],
            path: "GoatSDKPlugins/Sources/GoatPluginFirebase"
        ),

        .binaryTarget(
            name: "TiktokSdkManagerBinary",
            path: "Artifacts/GoatPluginTiktok/TiktokSdkManager.xcframework.zip"
        ),
        .binaryTarget(
            name: "TikTokBusinessSDKBinary",
            path: "Artifacts/GoatPluginTiktok/TikTokBusinessSDK.xcframework.zip"
        ),
        .target(
            name: "GoatPluginTiktok",
            dependencies: [
                "GoatSDKCore",
                "TiktokSdkManagerBinary",
                "TikTokBusinessSDKBinary",
            ],
            path: "GoatSDKPlugins/Sources/GoatPluginTiktok",
            linkerSettings: [.linkedLibrary("c++")]
        ),

        .binaryTarget(
            name: "NaverSdkManagerBinary",
            path: "Artifacts/GoatPluginNaver/NaverSdkManager.xcframework.zip"
        ),
        .binaryTarget(
            name: "NidThirdPartyLoginBinary",
            path: "Artifacts/GoatPluginNaver/NidThirdPartyLogin.xcframework.zip"
        ),
        .binaryTarget(
            name: "NidCoreBinary",
            path: "Artifacts/GoatPluginNaver/NidCore.xcframework.zip"
        ),
        .target(
            name: "GoatPluginNaver",
            dependencies: [
                "GoatSDKCore",
                "NaverSdkManagerBinary",
                "NidThirdPartyLoginBinary",
                "NidCoreBinary",
            ],
            path: "GoatSDKPlugins/Sources/GoatPluginNaver"
        ),

        .binaryTarget(
            name: "VKSdkManagerBinary",
            path: "Artifacts/GoatPluginVK/VKSdkManager.xcframework.zip"
        ),
        .binaryTarget(
            name: "VKIDBinary",
            path: "Artifacts/GoatPluginVK/VKID.xcframework.zip"
        ),
        .binaryTarget(
            name: "VKIDCoreBinary",
            path: "Artifacts/GoatPluginVK/VKIDCore.xcframework.zip"
        ),
        .binaryTarget(
            name: "VKCaptchaSDKBinary",
            path: "Artifacts/GoatPluginVK/VKCaptchaSDK.xcframework.zip"
        ),
        .target(
            name: "GoatPluginVK",
            dependencies: [
                "GoatSDKCore",
                "VKSdkManagerBinary",
                "VKIDBinary",
                "VKIDCoreBinary",
                "VKCaptchaSDKBinary",
            ],
            path: "GoatSDKPlugins/Sources/GoatPluginVK",
            resources: [
                .copy("VKID-Resources.bundle"),
                .copy("VKID-Core-Resources.bundle"),
                .copy("VKCaptchaSDKResources.bundle"),
            ]
        ),

        .binaryTarget(
            name: "MaxSdkManagerBinary",
            path: "Artifacts/GoatPluginApplovin/MaxSdkManager.xcframework.zip"
        ),
        .target(
            name: "GoatPluginApplovin",
            dependencies: [
                "GoatSDKCore",
                "MaxSdkManagerBinary",
                .product(name: "AppLovinSDK", package: "AppLovin-MAX-Swift-Package"),
                .product(name: "AppLovinMediationGoogleAdapter", package: "AppLovin-MAX-Swift-Package-Google"),
                .product(name: "AppLovinMediationFacebookAdapter", package: "AppLovin-MAX-Swift-Package-Meta"),
                .product(name: "AppLovinMediationMintegralAdapter", package: "AppLovin-MAX-Swift-Package-Mintegral"),
                .product(name: "AppLovinMediationByteDanceAdapter", package: "AppLovin-MAX-Swift-Package-Pangle"),
                .product(name: "AppLovinMediationUnityAdsAdapter", package: "AppLovin-MAX-Swift-Package-UnityAds"),
                .product(name: "AppLovinMediationBidMachineAdapter", package: "AppLovin-MAX-Swift-Package-BidMachine"),
                .product(name: "AppLovinMediationMolocoAdapter", package: "AppLovin-MAX-Swift-Package-Moloco"),
                .product(name: "AppLovinMediationYandexAdapter", package: "AppLovin-MAX-Swift-Package-Yandex"),
                .product(name: "AppLovinMediationVungleAdapter", package: "AppLovin-MAX-Swift-Package-Liftoff"),
                .product(name: "AppLovinMediationChartboostAdapter", package: "AppLovin-MAX-Swift-Package-Chartboost"),
            ],
            path: "GoatSDKPlugins/Sources/GoatPluginApplovin"
        ),

        .target(
            name: "GoatSDKCoreProduct",
            dependencies: ["GoatSDKCore"],
            path: "Sources/GoatSDKCoreProduct"
        ),
        .target(
            name: "GoatPluginApplovinProduct",
            dependencies: ["GoatSDKCore", "GoatPluginApplovin"],
            path: "Sources/GoatPluginApplovinProduct"
        ),
        .target(
            name: "GoatPluginAppsflyerProduct",
            dependencies: ["GoatSDKCore", "GoatPluginAppsflyer"],
            path: "Sources/GoatPluginAppsflyerProduct"
        ),
        .target(
            name: "GoatPluginFacebookProduct",
            dependencies: ["GoatSDKCore", "GoatPluginFacebook"],
            path: "Sources/GoatPluginFacebookProduct"
        ),
        .target(
            name: "GoatPluginFirebaseProduct",
            dependencies: ["GoatSDKCore", "GoatPluginFirebase"],
            path: "Sources/GoatPluginFirebaseProduct"
        ),
        .target(
            name: "GoatPluginNaverProduct",
            dependencies: ["GoatSDKCore", "GoatPluginNaver"],
            path: "Sources/GoatPluginNaverProduct"
        ),
        .target(
            name: "GoatPluginTiktokProduct",
            dependencies: ["GoatSDKCore", "GoatPluginTiktok"],
            path: "Sources/GoatPluginTiktokProduct"
        ),
        .target(
            name: "GoatPluginVKProduct",
            dependencies: ["GoatSDKCore", "GoatPluginVK"],
            path: "Sources/GoatPluginVKProduct"
        ),
    ]
)
