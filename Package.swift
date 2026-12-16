// swift-tools-version: 6.0
import PackageDescription

// Remote integration: goatSdkSpmGitUrl in RepositoryUrls.json
// Third-party: local .xcframework dirs + managers .zip; oversize slices use Artifactory url+checksum (Artifacts/remote-artifacts.json).
// Regenerate: prepare-artifacts.sh -> sync-remote-artifacts.py -> render-package-vendored.py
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
    dependencies: [],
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
                .linkedLibrary("resolv"),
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
            ],
        ),

        .binaryTarget(
            name: "AppsFlyerSdkManagerBinary",
            path: "Artifacts/GoatPluginAppsflyer/AppsFlyerSdkManager.xcframework.zip"
        ),
        .binaryTarget(
            name: "AppsFlyerLibVendorBinary",
            path: "Artifacts/GoatPluginAppsflyer/AppsFlyerLib.xcframework"
        ),
        .target(
            name: "GoatPluginAppsflyer",
            dependencies: ["GoatSDKCore", "AppsFlyerSdkManagerBinary", "AppsFlyerLibVendorBinary"],
            path: "Sources/GoatPluginAppsflyer",
        ),

        .binaryTarget(
            name: "FacebookSdkManagerBinary",
            path: "Artifacts/GoatPluginFacebook/FacebookSdkManager.xcframework.zip"
        ),
        .binaryTarget(
            name: "FBAEMKitVendorBinary",
            path: "Artifacts/GoatPluginFacebook/FBAEMKit.xcframework"
        ),
        .binaryTarget(
            name: "FBSDKCoreKitVendorBinary",
            path: "Artifacts/GoatPluginFacebook/FBSDKCoreKit.xcframework"
        ),
        .binaryTarget(
            name: "FBSDKCoreKitBasicsVendorBinary",
            path: "Artifacts/GoatPluginFacebook/FBSDKCoreKit_Basics.xcframework"
        ),
        .binaryTarget(
            name: "FBSDKLoginKitVendorBinary",
            path: "Artifacts/GoatPluginFacebook/FBSDKLoginKit.xcframework"
        ),
        .binaryTarget(
            name: "FBSDKShareKitVendorBinary",
            path: "Artifacts/GoatPluginFacebook/FBSDKShareKit.xcframework"
        ),
        .target(
            name: "GoatPluginFacebook",
            dependencies: ["GoatSDKCore", "FacebookSdkManagerBinary", "FBAEMKitVendorBinary", "FBSDKCoreKitVendorBinary", "FBSDKCoreKitBasicsVendorBinary", "FBSDKLoginKitVendorBinary", "FBSDKShareKitVendorBinary"],
            path: "Sources/GoatPluginFacebook",
            linkerSettings: [
                .linkedLibrary("c++"),
                .linkedLibrary("z"),
                .linkedFramework("Accelerate"),
            ],
        ),

        .binaryTarget(
            name: "FirebaseSdkManagerBinary",
            path: "Artifacts/GoatPluginFirebase/FirebaseSdkManager.xcframework.zip"
        ),
        .binaryTarget(
            name: "FBLPromisesVendorBinary",
            path: "Artifacts/GoatPluginFirebase/FBLPromises.xcframework"
        ),
        .binaryTarget(
            name: "FirebaseAnalyticsVendorBinary",
            path: "Artifacts/GoatPluginFirebase/FirebaseAnalytics.xcframework"
        ),
        .binaryTarget(
            name: "FirebaseCoreVendorBinary",
            path: "Artifacts/GoatPluginFirebase/FirebaseCore.xcframework"
        ),
        .binaryTarget(
            name: "FirebaseCoreInternalVendorBinary",
            path: "Artifacts/GoatPluginFirebase/FirebaseCoreInternal.xcframework"
        ),
        .binaryTarget(
            name: "FirebaseInstallationsVendorBinary",
            path: "Artifacts/GoatPluginFirebase/FirebaseInstallations.xcframework"
        ),
        .binaryTarget(
            name: "GoogleAdsOnDeviceConversionVendorBinary",
            path: "Artifacts/GoatPluginFirebase/GoogleAdsOnDeviceConversion.xcframework"
        ),
        .binaryTarget(
            name: "GoogleAppMeasurementVendorBinary",
            path: "Artifacts/GoatPluginFirebase/GoogleAppMeasurement.xcframework"
        ),
        .binaryTarget(
            name: "GoogleAppMeasurementIdentitySupportVendorBinary",
            path: "Artifacts/GoatPluginFirebase/GoogleAppMeasurementIdentitySupport.xcframework"
        ),
        .binaryTarget(
            name: "GoogleUtilitiesVendorBinary",
            path: "Artifacts/GoatPluginFirebase/GoogleUtilities.xcframework"
        ),
        .binaryTarget(
            name: "nanopbVendorBinary",
            path: "Artifacts/GoatPluginFirebase/nanopb.xcframework"
        ),
        .binaryTarget(
            name: "FirebaseAppCheckInteropVendorBinary",
            path: "Artifacts/GoatPluginFirebase/FirebaseAppCheckInterop.xcframework"
        ),
        .binaryTarget(
            name: "FirebaseAuthVendorBinary",
            path: "Artifacts/GoatPluginFirebase/FirebaseAuth.xcframework"
        ),
        .binaryTarget(
            name: "FirebaseAuthInteropVendorBinary",
            path: "Artifacts/GoatPluginFirebase/FirebaseAuthInterop.xcframework"
        ),
        .binaryTarget(
            name: "GTMSessionFetcherVendorBinary",
            path: "Artifacts/GoatPluginFirebase/GTMSessionFetcher.xcframework"
        ),
        .binaryTarget(
            name: "RecaptchaInteropVendorBinary",
            path: "Artifacts/GoatPluginFirebase/RecaptchaInterop.xcframework"
        ),
        .binaryTarget(
            name: "FirebaseCrashlyticsVendorBinary",
            path: "Artifacts/GoatPluginFirebase/FirebaseCrashlytics.xcframework"
        ),
        .binaryTarget(
            name: "FirebaseMessagingVendorBinary",
            path: "Artifacts/GoatPluginFirebase/FirebaseMessaging.xcframework"
        ),
        .binaryTarget(
            name: "FirebaseABTestingVendorBinary",
            path: "Artifacts/GoatPluginFirebase/FirebaseABTesting.xcframework"
        ),
        .binaryTarget(
            name: "FirebaseCoreExtensionVendorBinary",
            path: "Artifacts/GoatPluginFirebase/FirebaseCoreExtension.xcframework"
        ),
        .binaryTarget(
            name: "FirebasePerformanceVendorBinary",
            path: "Artifacts/GoatPluginFirebase/FirebasePerformance.xcframework"
        ),
        .binaryTarget(
            name: "FirebaseRemoteConfigVendorBinary",
            path: "Artifacts/GoatPluginFirebase/FirebaseRemoteConfig.xcframework"
        ),
        .binaryTarget(
            name: "FirebaseRemoteConfigInteropVendorBinary",
            path: "Artifacts/GoatPluginFirebase/FirebaseRemoteConfigInterop.xcframework"
        ),
        .binaryTarget(
            name: "FirebaseSessionsVendorBinary",
            path: "Artifacts/GoatPluginFirebase/FirebaseSessions.xcframework"
        ),
        .binaryTarget(
            name: "FirebaseSharedSwiftVendorBinary",
            path: "Artifacts/GoatPluginFirebase/FirebaseSharedSwift.xcframework"
        ),
        .binaryTarget(
            name: "GoogleDataTransportVendorBinary",
            path: "Artifacts/GoatPluginFirebase/GoogleDataTransport.xcframework"
        ),
        .binaryTarget(
            name: "PromisesVendorBinary",
            path: "Artifacts/GoatPluginFirebase/Promises.xcframework"
        ),
        .binaryTarget(
            name: "AppAuthVendorBinary",
            path: "Artifacts/GoatPluginFirebase/AppAuth.xcframework"
        ),
        .binaryTarget(
            name: "AppCheckCoreVendorBinary",
            path: "Artifacts/GoatPluginFirebase/AppCheckCore.xcframework"
        ),
        .binaryTarget(
            name: "GTMAppAuthVendorBinary",
            path: "Artifacts/GoatPluginFirebase/GTMAppAuth.xcframework"
        ),
        .binaryTarget(
            name: "GoogleSignInVendorBinary",
            path: "Artifacts/GoatPluginFirebase/GoogleSignIn.xcframework"
        ),
        .target(
            name: "GoatPluginFirebase",
            dependencies: ["GoatSDKCore", "FirebaseSdkManagerBinary", "FBLPromisesVendorBinary", "FirebaseAnalyticsVendorBinary", "FirebaseCoreVendorBinary", "FirebaseCoreInternalVendorBinary", "FirebaseInstallationsVendorBinary", "GoogleAdsOnDeviceConversionVendorBinary", "GoogleAppMeasurementVendorBinary", "GoogleAppMeasurementIdentitySupportVendorBinary", "GoogleUtilitiesVendorBinary", "nanopbVendorBinary", "FirebaseAppCheckInteropVendorBinary", "FirebaseAuthVendorBinary", "FirebaseAuthInteropVendorBinary", "GTMSessionFetcherVendorBinary", "RecaptchaInteropVendorBinary", "FirebaseCrashlyticsVendorBinary", "FirebaseMessagingVendorBinary", "FirebaseABTestingVendorBinary", "FirebaseCoreExtensionVendorBinary", "FirebasePerformanceVendorBinary", "FirebaseRemoteConfigVendorBinary", "FirebaseRemoteConfigInteropVendorBinary", "FirebaseSessionsVendorBinary", "FirebaseSharedSwiftVendorBinary", "GoogleDataTransportVendorBinary", "PromisesVendorBinary", "AppAuthVendorBinary", "AppCheckCoreVendorBinary", "GTMAppAuthVendorBinary", "GoogleSignInVendorBinary"],
            path: "Sources/GoatPluginFirebase",
            linkerSettings: [
                .linkedLibrary("c++"),
                .linkedLibrary("sqlite3"),
                .linkedLibrary("z"),
                .linkedFramework("Security"),
                .linkedFramework("SystemConfiguration"),
            ],
        ),

        .binaryTarget(
            name: "TiktokSdkManagerBinary",
            path: "Artifacts/GoatPluginTiktok/TiktokSdkManager.xcframework.zip"
        ),
        .binaryTarget(
            name: "TikTokBusinessSDKVendorBinary",
            path: "Artifacts/GoatPluginTiktok/TikTokBusinessSDK.xcframework"
        ),
        .target(
            name: "GoatPluginTiktok",
            dependencies: ["GoatSDKCore", "TiktokSdkManagerBinary", "TikTokBusinessSDKVendorBinary"],
            path: "Sources/GoatPluginTiktok",
            linkerSettings: [
                .linkedLibrary("c++"),
            ],
        ),

        .binaryTarget(
            name: "NaverSdkManagerBinary",
            path: "Artifacts/GoatPluginNaver/NaverSdkManager.xcframework.zip"
        ),
        .binaryTarget(
            name: "NidCoreVendorBinary",
            path: "Artifacts/GoatPluginNaver/NidCore.xcframework"
        ),
        .binaryTarget(
            name: "NidThirdPartyLoginVendorBinary",
            path: "Artifacts/GoatPluginNaver/NidThirdPartyLogin.xcframework"
        ),
        .target(
            name: "GoatPluginNaver",
            dependencies: ["GoatSDKCore", "NaverSdkManagerBinary", "NidCoreVendorBinary", "NidThirdPartyLoginVendorBinary"],
            path: "Sources/GoatPluginNaver",
        ),

        .binaryTarget(
            name: "VKSdkManagerBinary",
            path: "Artifacts/GoatPluginVK/VKSdkManager.xcframework.zip"
        ),
        .binaryTarget(
            name: "VKCaptchaSDKVendorBinary",
            path: "Artifacts/GoatPluginVK/VKCaptchaSDK.xcframework"
        ),
        .binaryTarget(
            name: "VKIDVendorBinary",
            path: "Artifacts/GoatPluginVK/VKID.xcframework"
        ),
        .binaryTarget(
            name: "VKIDCoreVendorBinary",
            path: "Artifacts/GoatPluginVK/VKIDCore.xcframework"
        ),
        .target(
            name: "GoatPluginVK",
            dependencies: ["GoatSDKCore", "VKSdkManagerBinary", "VKCaptchaSDKVendorBinary", "VKIDVendorBinary", "VKIDCoreVendorBinary"],
            path: "Sources/GoatPluginVK",
            exclude: [
                "VKID-Resources.bundle",
                "VKID-Core-Resources.bundle",
            ],
        ),

        .binaryTarget(
            name: "MaxSdkManagerBinary",
            path: "Artifacts/GoatPluginApplovin/MaxSdkManager.xcframework.zip"
        ),
        .binaryTarget(
            name: "PAGAdSDKVendorBinary",
            url: "https://repo.goatgames.com/artifactory/goatgames/com/goatgames/sdk/spm-ios-PAGAdSDK/5.13.7-3fd01c3e659aede0/spm-ios-PAGAdSDK-5.13.7-3fd01c3e659aede0.zip",
            checksum: "3fd01c3e659aede087f07cbe89c815983185cb2bb4417715078b12862b54338e"
        ),
        .binaryTarget(
            name: "AppLovinMediationBidMachineAdapterVendorBinary",
            path: "Artifacts/GoatPluginApplovin/AppLovinMediationBidMachineAdapter.xcframework"
        ),
        .binaryTarget(
            name: "AppLovinMediationByteDanceAdapterVendorBinary",
            path: "Artifacts/GoatPluginApplovin/AppLovinMediationByteDanceAdapter.xcframework"
        ),
        .binaryTarget(
            name: "AppLovinMediationFacebookAdapterVendorBinary",
            path: "Artifacts/GoatPluginApplovin/AppLovinMediationFacebookAdapter.xcframework"
        ),
        .binaryTarget(
            name: "AppLovinMediationGoogleAdapterVendorBinary",
            path: "Artifacts/GoatPluginApplovin/AppLovinMediationGoogleAdapter.xcframework"
        ),
        .binaryTarget(
            name: "AppLovinMediationMintegralAdapterVendorBinary",
            path: "Artifacts/GoatPluginApplovin/AppLovinMediationMintegralAdapter.xcframework"
        ),
        .binaryTarget(
            name: "AppLovinMediationMolocoAdapterVendorBinary",
            path: "Artifacts/GoatPluginApplovin/AppLovinMediationMolocoAdapter.xcframework"
        ),
        .binaryTarget(
            name: "AppLovinMediationUnityAdsAdapterVendorBinary",
            path: "Artifacts/GoatPluginApplovin/AppLovinMediationUnityAdsAdapter.xcframework"
        ),
        .binaryTarget(
            name: "AppLovinMediationYandexAdapterVendorBinary",
            path: "Artifacts/GoatPluginApplovin/AppLovinMediationYandexAdapter.xcframework"
        ),
        .binaryTarget(
            name: "AppLovinSDKVendorBinary",
            path: "Artifacts/GoatPluginApplovin/AppLovinSDK.xcframework"
        ),
        .binaryTarget(
            name: "AppMetricaAdSupportVendorBinary",
            path: "Artifacts/GoatPluginApplovin/AppMetricaAdSupport.xcframework"
        ),
        .binaryTarget(
            name: "AppMetricaCoreVendorBinary",
            path: "Artifacts/GoatPluginApplovin/AppMetricaCore.xcframework"
        ),
        .binaryTarget(
            name: "AppMetricaCoreExtensionVendorBinary",
            path: "Artifacts/GoatPluginApplovin/AppMetricaCoreExtension.xcframework"
        ),
        .binaryTarget(
            name: "AppMetricaCoreUtilsVendorBinary",
            path: "Artifacts/GoatPluginApplovin/AppMetricaCoreUtils.xcframework"
        ),
        .binaryTarget(
            name: "AppMetricaCrashesVendorBinary",
            path: "Artifacts/GoatPluginApplovin/AppMetricaCrashes.xcframework"
        ),
        .binaryTarget(
            name: "AppMetricaEncodingUtilsVendorBinary",
            path: "Artifacts/GoatPluginApplovin/AppMetricaEncodingUtils.xcframework"
        ),
        .binaryTarget(
            name: "AppMetricaFMDBVendorBinary",
            path: "Artifacts/GoatPluginApplovin/AppMetricaFMDB.xcframework"
        ),
        .binaryTarget(
            name: "AppMetricaHostStateVendorBinary",
            path: "Artifacts/GoatPluginApplovin/AppMetricaHostState.xcframework"
        ),
        .binaryTarget(
            name: "AppMetricaIDSyncVendorBinary",
            path: "Artifacts/GoatPluginApplovin/AppMetricaIDSync.xcframework"
        ),
        .binaryTarget(
            name: "AppMetricaIdentifiersVendorBinary",
            path: "Artifacts/GoatPluginApplovin/AppMetricaIdentifiers.xcframework"
        ),
        .binaryTarget(
            name: "AppMetricaKeychainVendorBinary",
            path: "Artifacts/GoatPluginApplovin/AppMetricaKeychain.xcframework"
        ),
        .binaryTarget(
            name: "AppMetricaLibraryAdapterVendorBinary",
            path: "Artifacts/GoatPluginApplovin/AppMetricaLibraryAdapter.xcframework"
        ),
        .binaryTarget(
            name: "AppMetricaLogVendorBinary",
            path: "Artifacts/GoatPluginApplovin/AppMetricaLog.xcframework"
        ),
        .binaryTarget(
            name: "AppMetricaLogSwiftVendorBinary",
            path: "Artifacts/GoatPluginApplovin/AppMetricaLogSwift.xcframework"
        ),
        .binaryTarget(
            name: "AppMetricaNetworkVendorBinary",
            path: "Artifacts/GoatPluginApplovin/AppMetricaNetwork.xcframework"
        ),
        .binaryTarget(
            name: "AppMetricaPlatformVendorBinary",
            path: "Artifacts/GoatPluginApplovin/AppMetricaPlatform.xcframework"
        ),
        .binaryTarget(
            name: "AppMetricaProtobufVendorBinary",
            path: "Artifacts/GoatPluginApplovin/AppMetricaProtobuf.xcframework"
        ),
        .binaryTarget(
            name: "AppMetricaProtobufUtilsVendorBinary",
            path: "Artifacts/GoatPluginApplovin/AppMetricaProtobufUtils.xcframework"
        ),
        .binaryTarget(
            name: "AppMetricaStorageUtilsVendorBinary",
            path: "Artifacts/GoatPluginApplovin/AppMetricaStorageUtils.xcframework"
        ),
        .binaryTarget(
            name: "AppMetricaSynchronizationVendorBinary",
            path: "Artifacts/GoatPluginApplovin/AppMetricaSynchronization.xcframework"
        ),
        .binaryTarget(
            name: "BidMachineVendorBinary",
            path: "Artifacts/GoatPluginApplovin/BidMachine.xcframework"
        ),
        .binaryTarget(
            name: "ChartboostSDKVendorBinary",
            path: "Artifacts/GoatPluginApplovin/ChartboostSDK.xcframework"
        ),
        .binaryTarget(
            name: "FBAudienceNetworkVendorBinary",
            path: "Artifacts/GoatPluginApplovin/FBAudienceNetwork.xcframework"
        ),
        .binaryTarget(
            name: "GoogleMobileAdsVendorBinary",
            path: "Artifacts/GoatPluginApplovin/GoogleMobileAds.xcframework"
        ),
        .binaryTarget(
            name: "UserMessagingPlatformVendorBinary",
            path: "Artifacts/GoatPluginApplovin/UserMessagingPlatform.xcframework"
        ),
        .binaryTarget(
            name: "IronSourceAdQualitySDKVendorBinary",
            path: "Artifacts/GoatPluginApplovin/IronSourceAdQualitySDK.xcframework"
        ),
        .binaryTarget(
            name: "KSCrashVendorBinary",
            path: "Artifacts/GoatPluginApplovin/KSCrash.xcframework"
        ),
        .binaryTarget(
            name: "MTGSDKVendorBinary",
            path: "Artifacts/GoatPluginApplovin/MTGSDK.xcframework"
        ),
        .binaryTarget(
            name: "MTGSDKBannerVendorBinary",
            path: "Artifacts/GoatPluginApplovin/MTGSDKBanner.xcframework"
        ),
        .binaryTarget(
            name: "MTGSDKBiddingVendorBinary",
            path: "Artifacts/GoatPluginApplovin/MTGSDKBidding.xcframework"
        ),
        .binaryTarget(
            name: "MTGSDKInterstitialVideoVendorBinary",
            path: "Artifacts/GoatPluginApplovin/MTGSDKInterstitialVideo.xcframework"
        ),
        .binaryTarget(
            name: "MTGSDKNativeAdvancedVendorBinary",
            path: "Artifacts/GoatPluginApplovin/MTGSDKNativeAdvanced.xcframework"
        ),
        .binaryTarget(
            name: "MTGSDKNewInterstitialVendorBinary",
            path: "Artifacts/GoatPluginApplovin/MTGSDKNewInterstitial.xcframework"
        ),
        .binaryTarget(
            name: "MTGSDKRewardVendorBinary",
            path: "Artifacts/GoatPluginApplovin/MTGSDKReward.xcframework"
        ),
        .binaryTarget(
            name: "MTGSDKSplashVendorBinary",
            path: "Artifacts/GoatPluginApplovin/MTGSDKSplash.xcframework"
        ),
        .binaryTarget(
            name: "MolocoSDKVendorBinary",
            path: "Artifacts/GoatPluginApplovin/MolocoSDK.xcframework"
        ),
        .binaryTarget(
            name: "OMSDKAppodealVendorBinary",
            path: "Artifacts/GoatPluginApplovin/OMSDK_Appodeal.xcframework"
        ),
        .binaryTarget(
            name: "UnityAdsVendorBinary",
            path: "Artifacts/GoatPluginApplovin/UnityAds.xcframework"
        ),
        .binaryTarget(
            name: "UnityCoherenceLibVendorBinary",
            path: "Artifacts/GoatPluginApplovin/UnityCoherenceLib.xcframework"
        ),
        .binaryTarget(
            name: "VungleAdsSDKVendorBinary",
            path: "Artifacts/GoatPluginApplovin/VungleAdsSDK.xcframework"
        ),
        .binaryTarget(
            name: "YandexMobileAdsVendorBinary",
            path: "Artifacts/GoatPluginApplovin/YandexMobileAds.xcframework"
        ),
        .target(
            name: "GoatPluginApplovin",
            dependencies: ["GoatSDKCore", "MaxSdkManagerBinary", "AppLovinMediationGoogleAdapterVendorBinary", "AppLovinSDKVendorBinary", "ChartboostSDKVendorBinary", "GoogleMobileAdsVendorBinary", "UserMessagingPlatformVendorBinary", "VungleAdsSDKVendorBinary"],
            path: "Sources/GoatPluginApplovin",
            linkerSettings: [
                .linkedLibrary("c++"),
                .linkedLibrary("z"),
                .linkedFramework("Accelerate"),
                .linkedFramework("AdSupport"),
                .linkedFramework("AppTrackingTransparency"),
                .linkedFramework("StoreKit"),
                .linkedFramework("WebKit"),
            ],
        ),

        .target(
            name: "GoatPluginApplovinMediationGoogle",
            dependencies: ["GoatPluginApplovin"],
            path: "Sources/GoatPluginApplovinMediationGoogle",
        ),
        .target(
            name: "GoatPluginApplovinMediationMeta",
            dependencies: ["GoatPluginApplovin", "AppLovinMediationFacebookAdapterVendorBinary", "FBAudienceNetworkVendorBinary"],
            path: "Sources/GoatPluginApplovinMediationMeta",
        ),
        .target(
            name: "GoatPluginApplovinMediationMintegral",
            dependencies: ["GoatPluginApplovin", "AppLovinMediationMintegralAdapterVendorBinary", "MTGSDKBannerVendorBinary", "MTGSDKBiddingVendorBinary", "MTGSDKInterstitialVideoVendorBinary", "MTGSDKNativeAdvancedVendorBinary", "MTGSDKNewInterstitialVendorBinary", "MTGSDKRewardVendorBinary", "MTGSDKSplashVendorBinary", "MTGSDKVendorBinary", "PAGAdSDKVendorBinary", "TikTokBusinessSDKVendorBinary"],
            path: "Sources/GoatPluginApplovinMediationMintegral",
            resources: [
                .copy("PAGAdSDK.bundle"),
                .copy("MTGResources.bundle"),
            ],
        ),
        .target(
            name: "GoatPluginApplovinMediationPangle",
            dependencies: ["GoatPluginApplovin", "AppLovinMediationByteDanceAdapterVendorBinary", "PAGAdSDKVendorBinary", "TikTokBusinessSDKVendorBinary"],
            path: "Sources/GoatPluginApplovinMediationPangle",
            resources: [
                .copy("PAGAdSDK.bundle"),
            ],
        ),
        .target(
            name: "GoatPluginApplovinMediationUnityAds",
            dependencies: ["GoatPluginApplovin", "AppLovinMediationUnityAdsAdapterVendorBinary", "UnityAdsVendorBinary", "UnityCoherenceLibVendorBinary"],
            path: "Sources/GoatPluginApplovinMediationUnityAds",
        ),
        .target(
            name: "GoatPluginApplovinMediationBidMachine",
            dependencies: ["GoatPluginApplovin", "AppLovinMediationBidMachineAdapterVendorBinary", "BidMachineVendorBinary", "OMSDKAppodealVendorBinary"],
            path: "Sources/GoatPluginApplovinMediationBidMachine",
        ),
        .target(
            name: "GoatPluginApplovinMediationMoloco",
            dependencies: ["GoatPluginApplovin", "AppLovinMediationMolocoAdapterVendorBinary", "MolocoSDKVendorBinary"],
            path: "Sources/GoatPluginApplovinMediationMoloco",
        ),
        .target(
            name: "GoatPluginApplovinMediationYandex",
            dependencies: ["GoatPluginApplovin", "AppLovinMediationYandexAdapterVendorBinary", "AppMetricaAdSupportVendorBinary", "AppMetricaCoreExtensionVendorBinary", "AppMetricaCoreUtilsVendorBinary", "AppMetricaCoreVendorBinary", "AppMetricaCrashesVendorBinary", "AppMetricaEncodingUtilsVendorBinary", "AppMetricaFMDBVendorBinary", "AppMetricaHostStateVendorBinary", "AppMetricaIDSyncVendorBinary", "AppMetricaIdentifiersVendorBinary", "AppMetricaKeychainVendorBinary", "AppMetricaLibraryAdapterVendorBinary", "AppMetricaLogSwiftVendorBinary", "AppMetricaLogVendorBinary", "AppMetricaNetworkVendorBinary", "AppMetricaPlatformVendorBinary", "AppMetricaProtobufUtilsVendorBinary", "AppMetricaProtobufVendorBinary", "AppMetricaStorageUtilsVendorBinary", "AppMetricaSynchronizationVendorBinary", "IronSourceAdQualitySDKVendorBinary", "KSCrashVendorBinary", "YandexMobileAdsVendorBinary"],
            path: "Sources/GoatPluginApplovinMediationYandex",
        ),
        .target(
            name: "GoatPluginApplovinMediationLiftoff",
            dependencies: ["GoatPluginApplovin"],
            path: "Sources/GoatPluginApplovinMediationLiftoff",
        ),
        .target(
            name: "GoatPluginApplovinMediationChartboost",
            dependencies: ["GoatPluginApplovin"],
            path: "Sources/GoatPluginApplovinMediationChartboost",
        ),
        .target(
            name: "GoatPluginApplovinMediationAll",
            dependencies: ["GoatPluginApplovin", "GoatPluginApplovinMediationMeta", "GoatPluginApplovinMediationMintegral", "GoatPluginApplovinMediationPangle", "GoatPluginApplovinMediationUnityAds", "GoatPluginApplovinMediationBidMachine", "GoatPluginApplovinMediationMoloco", "GoatPluginApplovinMediationYandex"],
            path: "Sources/GoatPluginApplovinMediationAll"
        ),

    ]
)
