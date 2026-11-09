// swift-tools-version: 6.0
import PackageDescription

// Single root manifest for remote Git (tagged releases). Do not use .package(path:) here —
// nested local packages are "unstable" when resolving from a version tag.
// Core-only: add this repo with package directory `GoatSDKCore` (see README).
let package = Package(
    name: "GoatSDK",
    platforms: [.iOS(.v15)],
    products: [
        .library(name: "GoatSDKCore", targets: ["GoatSDKCore"]),
        .library(name: "GoatPluginApplovin", targets: ["GoatPluginApplovin"]),
        .library(name: "GoatPluginAppsflyer", targets: ["GoatPluginAppsflyer"]),
        .library(name: "GoatPluginFacebook", targets: ["GoatPluginFacebook"]),
        .library(name: "GoatPluginFirebase", targets: ["GoatPluginFirebase"]),
        .library(name: "GoatPluginNaver", targets: ["GoatPluginNaver"]),
        .library(name: "GoatPluginTiktok", targets: ["GoatPluginTiktok"]),
        .library(name: "GoatPluginVK", targets: ["GoatPluginVK"]),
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
        .package(url: "https://github.com/AppsFlyerSDK/AppsFlyerFramework.git", exact: "7.0.4"),
        .package(url: "https://github.com/facebook/facebook-ios-sdk", exact: "17.0.0"),
        .package(url: "https://github.com/firebase/firebase-ios-sdk", exact: "13.1.0"),
        .package(url: "https://github.com/google/GoogleSignIn-iOS", exact: "10.1.0"),
        .package(url: "https://github.com/naver/naveridlogin-sdk-ios-swift", exact: "5.1.0"),
        .package(url: "https://github.com/VKCOM/vkid-ios-sdk.git", exact: "2.9.5"),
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
        .target(
            name: "GoatPluginNaver",
            dependencies: [
                "GoatSDKCore",
                "NaverSdkManagerBinary",
                .product(name: "NidThirdPartyLogin", package: "naveridlogin-sdk-ios-swift"),
            ],
            path: "GoatSDKPlugins/Sources/GoatPluginNaver"
        ),

        .binaryTarget(
            name: "VKSdkManagerBinary",
            path: "Artifacts/GoatPluginVK/VKSdkManager.xcframework.zip"
        ),
        .target(
            name: "GoatPluginVK",
            dependencies: [
                "GoatSDKCore",
                "VKSdkManagerBinary",
                .product(name: "VKID", package: "vkid-ios-sdk"),
            ],
            path: "GoatSDKPlugins/Sources/GoatPluginVK",
            sources: ["Module.swift"]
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

    ]
)
