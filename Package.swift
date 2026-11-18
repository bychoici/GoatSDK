// swift-tools-version: 6.0
import PackageDescription

// Single root manifest for remote Git (tagged releases). Do not use .package(path:) here —
// nested local packages are "unstable" when resolving from a version tag.
// Remote integration: add this repo URL at the repository root (single Package.swift).
let package = Package(
    name: "GoatSDK",
    platforms: [.iOS(.v15)],
    products: [
        .library(name: "GoatSDKCore", targets: ["GoatSDKCore"]),
        .library(name: "GoatPluginApplovin", targets: ["GoatPluginApplovin"]),
        .library(name: "GoatPluginApplovinMediationGoogle", targets: ["GoatPluginApplovinMediationGoogle"]),
        .library(name: "GoatPluginApplovinMediationMeta", targets: ["GoatPluginApplovinMediationMeta"]),
        .library(name: "GoatPluginApplovinMediationMintegral", targets: ["GoatPluginApplovinMediationMintegral"]),
        .library(name: "GoatPluginApplovinMediationPangle", targets: ["GoatPluginApplovinMediationPangle"]),
        .library(name: "GoatPluginApplovinMediationUnityAds", targets: ["GoatPluginApplovinMediationUnityAds"]),
        .library(name: "GoatPluginApplovinMediationBidMachine", targets: ["GoatPluginApplovinMediationBidMachine"]),
        .library(name: "GoatPluginApplovinMediationMoloco", targets: ["GoatPluginApplovinMediationMoloco"]),
        .library(name: "GoatPluginApplovinMediationYandex", targets: ["GoatPluginApplovinMediationYandex"]),
        .library(name: "GoatPluginApplovinMediationLiftoff", targets: ["GoatPluginApplovinMediationLiftoff"]),
        .library(name: "GoatPluginApplovinMediationChartboost", targets: ["GoatPluginApplovinMediationChartboost"]),
        .library(name: "GoatPluginApplovinMediationAll", targets: ["GoatPluginApplovinMediationAll"]),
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
        .package(url: "https://github.com/AppLovin/AppLovin-MAX-Swift-Package-Yandex.git", exact: "8060000.0.0"),
        .package(url: "https://github.com/AppLovin/AppLovin-MAX-Swift-Package-Liftoff.git", exact: "7070601.0.0"),
        .package(url: "https://github.com/AppLovin/AppLovin-MAX-Swift-Package-Chartboost.git", exact: "9130000.0.0"),
        .package(url: "https://github.com/AppsFlyerSDK/AppsFlyerFramework.git", exact: "7.0.4"),
        .package(url: "https://github.com/facebook/facebook-ios-sdk", exact: "17.0.0"),
        .package(url: "https://github.com/firebase/firebase-ios-sdk", exact: "13.1.0"),
        .package(url: "https://github.com/google/GoogleSignIn-iOS", exact: "10.1.0"),
        .package(url: "https://github.com/VKCOM/vkid-ios-sdk.git", exact: "3.0.0"),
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
            path: "Sources/GoatSDKCore",
            resources: [
                .copy("GoatSource.bundle"),
                .copy("PrivacyInfo.xcprivacy"),
            ],
            linkerSettings: [
                .linkedLibrary("c++"),
                .linkedLibrary("compression"),
                .linkedLibrary("sqlite3"),
                .linkedLibrary("z"),
                .linkedFramework("Accelerate"),
                .linkedFramework("AdServices"),
                .linkedFramework("AdSupport"),
                .linkedFramework("AppTrackingTransparency"),
                .linkedFramework("DeviceCheck"),
                .linkedFramework("StoreKit"),
                .linkedFramework("SwiftUI"),
                .linkedFramework("WebKit"),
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
            path: "Sources/GoatPluginAppsflyer"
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
            path: "Sources/GoatPluginFacebook"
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
            path: "Sources/GoatPluginFirebase"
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
            path: "Sources/GoatPluginTiktok",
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
            path: "Sources/GoatPluginNaver"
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
            path: "Sources/GoatPluginVK"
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
            ],
            path: "Sources/GoatPluginApplovin"
        ),

        .target(
            name: "GoatPluginApplovinMediationGoogle",
            dependencies: [
                "GoatPluginApplovin",
                .product(name: "AppLovinSDK", package: "AppLovin-MAX-Swift-Package"),
                .product(name: "AppLovinMediationGoogleAdapter", package: "AppLovin-MAX-Swift-Package-Google"),
            ],
            path: "Sources/GoatPluginApplovinMediationGoogle"
        ),
        .target(
            name: "GoatPluginApplovinMediationMeta",
            dependencies: [
                "GoatPluginApplovin",
                .product(name: "AppLovinSDK", package: "AppLovin-MAX-Swift-Package"),
                .product(name: "AppLovinMediationFacebookAdapter", package: "AppLovin-MAX-Swift-Package-Meta"),
            ],
            path: "Sources/GoatPluginApplovinMediationMeta"
        ),
        .target(
            name: "GoatPluginApplovinMediationMintegral",
            dependencies: [
                "GoatPluginApplovin",
                .product(name: "AppLovinSDK", package: "AppLovin-MAX-Swift-Package"),
                .product(name: "AppLovinMediationMintegralAdapter", package: "AppLovin-MAX-Swift-Package-Mintegral"),
            ],
            path: "Sources/GoatPluginApplovinMediationMintegral"
        ),
        .target(
            name: "GoatPluginApplovinMediationPangle",
            dependencies: [
                "GoatPluginApplovin",
                .product(name: "AppLovinSDK", package: "AppLovin-MAX-Swift-Package"),
                .product(name: "AppLovinMediationByteDanceAdapter", package: "AppLovin-MAX-Swift-Package-Pangle"),
            ],
            path: "Sources/GoatPluginApplovinMediationPangle"
        ),
        .target(
            name: "GoatPluginApplovinMediationUnityAds",
            dependencies: [
                "GoatPluginApplovin",
                .product(name: "AppLovinSDK", package: "AppLovin-MAX-Swift-Package"),
                .product(name: "AppLovinMediationUnityAdsAdapter", package: "AppLovin-MAX-Swift-Package-UnityAds"),
            ],
            path: "Sources/GoatPluginApplovinMediationUnityAds"
        ),
        .target(
            name: "GoatPluginApplovinMediationBidMachine",
            dependencies: [
                "GoatPluginApplovin",
                .product(name: "AppLovinSDK", package: "AppLovin-MAX-Swift-Package"),
                .product(name: "AppLovinMediationBidMachineAdapter", package: "AppLovin-MAX-Swift-Package-BidMachine"),
            ],
            path: "Sources/GoatPluginApplovinMediationBidMachine"
        ),
        .target(
            name: "GoatPluginApplovinMediationMoloco",
            dependencies: [
                "GoatPluginApplovin",
                .product(name: "AppLovinSDK", package: "AppLovin-MAX-Swift-Package"),
                .product(name: "AppLovinMediationMolocoAdapter", package: "AppLovin-MAX-Swift-Package-Moloco"),
            ],
            path: "Sources/GoatPluginApplovinMediationMoloco"
        ),
        .target(
            name: "GoatPluginApplovinMediationYandex",
            dependencies: [
                "GoatPluginApplovin",
                .product(name: "AppLovinSDK", package: "AppLovin-MAX-Swift-Package"),
                .product(name: "AppLovinMediationYandexAdapter", package: "AppLovin-MAX-Swift-Package-Yandex"),
            ],
            path: "Sources/GoatPluginApplovinMediationYandex"
        ),
        .target(
            name: "GoatPluginApplovinMediationLiftoff",
            dependencies: [
                "GoatPluginApplovin",
                .product(name: "AppLovinSDK", package: "AppLovin-MAX-Swift-Package"),
                .product(name: "AppLovinMediationVungleAdapter", package: "AppLovin-MAX-Swift-Package-Liftoff"),
            ],
            path: "Sources/GoatPluginApplovinMediationLiftoff"
        ),
        .target(
            name: "GoatPluginApplovinMediationChartboost",
            dependencies: [
                "GoatPluginApplovin",
                .product(name: "AppLovinSDK", package: "AppLovin-MAX-Swift-Package"),
                .product(name: "AppLovinMediationChartboostAdapter", package: "AppLovin-MAX-Swift-Package-Chartboost"),
            ],
            path: "Sources/GoatPluginApplovinMediationChartboost"
        ),
        .target(
            name: "GoatPluginApplovinMediationAll",
            dependencies: [
                "GoatPluginApplovin",
                .product(name: "AppLovinSDK", package: "AppLovin-MAX-Swift-Package"),
                "GoatPluginApplovinMediationGoogle",
                "GoatPluginApplovinMediationMeta",
                "GoatPluginApplovinMediationMintegral",
                "GoatPluginApplovinMediationPangle",
                "GoatPluginApplovinMediationUnityAds",
                "GoatPluginApplovinMediationBidMachine",
                "GoatPluginApplovinMediationMoloco",
                "GoatPluginApplovinMediationYandex",
                "GoatPluginApplovinMediationLiftoff",
                "GoatPluginApplovinMediationChartboost",
            ],
            path: "Sources/GoatPluginApplovinMediationAll"
        ),

    ]
)
