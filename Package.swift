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
            name: "AppsflyerAppsFlyerLibVendorBinary",
            path: "Artifacts/GoatPluginAppsflyer/AppsFlyerLib.xcframework"
        ),
        .target(
            name: "GoatPluginAppsflyer",
            dependencies: ["GoatSDKCore", "AppsFlyerSdkManagerBinary", "AppsflyerAppsFlyerLibVendorBinary"],
            path: "Sources/GoatPluginAppsflyer",
        ),

        .binaryTarget(
            name: "FacebookSdkManagerBinary",
            path: "Artifacts/GoatPluginFacebook/FacebookSdkManager.xcframework.zip"
        ),
        .binaryTarget(
            name: "FacebookFBAEMKitVendorBinary",
            path: "Artifacts/GoatPluginFacebook/FBAEMKit.xcframework"
        ),
        .binaryTarget(
            name: "FacebookFBSDKCoreKitVendorBinary",
            path: "Artifacts/GoatPluginFacebook/FBSDKCoreKit.xcframework"
        ),
        .binaryTarget(
            name: "FacebookFBSDKCoreKitBasicsVendorBinary",
            path: "Artifacts/GoatPluginFacebook/FBSDKCoreKit_Basics.xcframework"
        ),
        .binaryTarget(
            name: "FacebookFBSDKLoginKitVendorBinary",
            path: "Artifacts/GoatPluginFacebook/FBSDKLoginKit.xcframework"
        ),
        .binaryTarget(
            name: "FacebookFBSDKShareKitVendorBinary",
            path: "Artifacts/GoatPluginFacebook/FBSDKShareKit.xcframework"
        ),
        .target(
            name: "GoatPluginFacebook",
            dependencies: ["GoatSDKCore", "FacebookSdkManagerBinary", "FacebookFBAEMKitVendorBinary", "FacebookFBSDKCoreKitVendorBinary", "FacebookFBSDKCoreKitBasicsVendorBinary", "FacebookFBSDKLoginKitVendorBinary", "FacebookFBSDKShareKitVendorBinary"],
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
            name: "FirebaseFBLPromisesVendorBinary",
            path: "Artifacts/GoatPluginFirebase/FBLPromises.xcframework"
        ),
        .binaryTarget(
            name: "FirebaseFirebaseAnalyticsVendorBinary",
            path: "Artifacts/GoatPluginFirebase/FirebaseAnalytics.xcframework"
        ),
        .binaryTarget(
            name: "FirebaseFirebaseCoreVendorBinary",
            path: "Artifacts/GoatPluginFirebase/FirebaseCore.xcframework"
        ),
        .binaryTarget(
            name: "FirebaseFirebaseCoreInternalVendorBinary",
            path: "Artifacts/GoatPluginFirebase/FirebaseCoreInternal.xcframework"
        ),
        .binaryTarget(
            name: "FirebaseFirebaseInstallationsVendorBinary",
            path: "Artifacts/GoatPluginFirebase/FirebaseInstallations.xcframework"
        ),
        .binaryTarget(
            name: "FirebaseGoogleAdsOnDeviceConversionVendorBinary",
            path: "Artifacts/GoatPluginFirebase/GoogleAdsOnDeviceConversion.xcframework"
        ),
        .binaryTarget(
            name: "FirebaseGoogleAppMeasurementVendorBinary",
            path: "Artifacts/GoatPluginFirebase/GoogleAppMeasurement.xcframework"
        ),
        .binaryTarget(
            name: "FirebaseGoogleAppMeasurementIdentitySupportVendorBinary",
            path: "Artifacts/GoatPluginFirebase/GoogleAppMeasurementIdentitySupport.xcframework"
        ),
        .binaryTarget(
            name: "FirebaseGoogleUtilitiesVendorBinary",
            path: "Artifacts/GoatPluginFirebase/GoogleUtilities.xcframework"
        ),
        .binaryTarget(
            name: "FirebasenanopbVendorBinary",
            path: "Artifacts/GoatPluginFirebase/nanopb.xcframework"
        ),
        .binaryTarget(
            name: "FirebaseFirebaseAppCheckInteropVendorBinary",
            path: "Artifacts/GoatPluginFirebase/FirebaseAppCheckInterop.xcframework"
        ),
        .binaryTarget(
            name: "FirebaseFirebaseAuthVendorBinary",
            path: "Artifacts/GoatPluginFirebase/FirebaseAuth.xcframework"
        ),
        .binaryTarget(
            name: "FirebaseFirebaseAuthInteropVendorBinary",
            path: "Artifacts/GoatPluginFirebase/FirebaseAuthInterop.xcframework"
        ),
        .binaryTarget(
            name: "FirebaseGTMSessionFetcherVendorBinary",
            path: "Artifacts/GoatPluginFirebase/GTMSessionFetcher.xcframework"
        ),
        .binaryTarget(
            name: "FirebaseRecaptchaInteropVendorBinary",
            path: "Artifacts/GoatPluginFirebase/RecaptchaInterop.xcframework"
        ),
        .binaryTarget(
            name: "FirebaseFirebaseCrashlyticsVendorBinary",
            path: "Artifacts/GoatPluginFirebase/FirebaseCrashlytics.xcframework"
        ),
        .binaryTarget(
            name: "FirebaseFirebaseMessagingVendorBinary",
            path: "Artifacts/GoatPluginFirebase/FirebaseMessaging.xcframework"
        ),
        .binaryTarget(
            name: "FirebaseFirebaseABTestingVendorBinary",
            path: "Artifacts/GoatPluginFirebase/FirebaseABTesting.xcframework"
        ),
        .binaryTarget(
            name: "FirebaseFirebaseCoreExtensionVendorBinary",
            path: "Artifacts/GoatPluginFirebase/FirebaseCoreExtension.xcframework"
        ),
        .binaryTarget(
            name: "FirebaseFirebasePerformanceVendorBinary",
            path: "Artifacts/GoatPluginFirebase/FirebasePerformance.xcframework"
        ),
        .binaryTarget(
            name: "FirebaseFirebaseRemoteConfigVendorBinary",
            path: "Artifacts/GoatPluginFirebase/FirebaseRemoteConfig.xcframework"
        ),
        .binaryTarget(
            name: "FirebaseFirebaseRemoteConfigInteropVendorBinary",
            path: "Artifacts/GoatPluginFirebase/FirebaseRemoteConfigInterop.xcframework"
        ),
        .binaryTarget(
            name: "FirebaseFirebaseSessionsVendorBinary",
            path: "Artifacts/GoatPluginFirebase/FirebaseSessions.xcframework"
        ),
        .binaryTarget(
            name: "FirebaseFirebaseSharedSwiftVendorBinary",
            path: "Artifacts/GoatPluginFirebase/FirebaseSharedSwift.xcframework"
        ),
        .binaryTarget(
            name: "FirebaseGoogleDataTransportVendorBinary",
            path: "Artifacts/GoatPluginFirebase/GoogleDataTransport.xcframework"
        ),
        .binaryTarget(
            name: "FirebasePromisesVendorBinary",
            path: "Artifacts/GoatPluginFirebase/Promises.xcframework"
        ),
        .binaryTarget(
            name: "FirebaseAppAuthVendorBinary",
            path: "Artifacts/GoatPluginFirebase/AppAuth.xcframework"
        ),
        .binaryTarget(
            name: "FirebaseAppCheckCoreVendorBinary",
            path: "Artifacts/GoatPluginFirebase/AppCheckCore.xcframework"
        ),
        .binaryTarget(
            name: "FirebaseGTMAppAuthVendorBinary",
            path: "Artifacts/GoatPluginFirebase/GTMAppAuth.xcframework"
        ),
        .binaryTarget(
            name: "FirebaseGoogleSignInVendorBinary",
            path: "Artifacts/GoatPluginFirebase/GoogleSignIn.xcframework"
        ),
        .target(
            name: "GoatPluginFirebase",
            dependencies: ["GoatSDKCore", "FirebaseSdkManagerBinary", "FirebaseFBLPromisesVendorBinary", "FirebaseFirebaseAnalyticsVendorBinary", "FirebaseFirebaseCoreVendorBinary", "FirebaseFirebaseCoreInternalVendorBinary", "FirebaseFirebaseInstallationsVendorBinary", "FirebaseGoogleAdsOnDeviceConversionVendorBinary", "FirebaseGoogleAppMeasurementVendorBinary", "FirebaseGoogleAppMeasurementIdentitySupportVendorBinary", "FirebaseGoogleUtilitiesVendorBinary", "FirebasenanopbVendorBinary", "FirebaseFirebaseAppCheckInteropVendorBinary", "FirebaseFirebaseAuthVendorBinary", "FirebaseFirebaseAuthInteropVendorBinary", "FirebaseGTMSessionFetcherVendorBinary", "FirebaseRecaptchaInteropVendorBinary", "FirebaseFirebaseCrashlyticsVendorBinary", "FirebaseFirebaseMessagingVendorBinary", "FirebaseFirebaseABTestingVendorBinary", "FirebaseFirebaseCoreExtensionVendorBinary", "FirebaseFirebasePerformanceVendorBinary", "FirebaseFirebaseRemoteConfigVendorBinary", "FirebaseFirebaseRemoteConfigInteropVendorBinary", "FirebaseFirebaseSessionsVendorBinary", "FirebaseFirebaseSharedSwiftVendorBinary", "FirebaseGoogleDataTransportVendorBinary", "FirebasePromisesVendorBinary", "FirebaseAppAuthVendorBinary", "FirebaseAppCheckCoreVendorBinary", "FirebaseGTMAppAuthVendorBinary", "FirebaseGoogleSignInVendorBinary"],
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
            name: "TiktokTikTokBusinessSDKVendorBinary",
            path: "Artifacts/GoatPluginTiktok/TikTokBusinessSDK.xcframework"
        ),
        .target(
            name: "GoatPluginTiktok",
            dependencies: ["GoatSDKCore", "TiktokSdkManagerBinary", "TiktokTikTokBusinessSDKVendorBinary"],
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
            name: "NaverNidCoreVendorBinary",
            path: "Artifacts/GoatPluginNaver/NidCore.xcframework"
        ),
        .binaryTarget(
            name: "NaverNidThirdPartyLoginVendorBinary",
            path: "Artifacts/GoatPluginNaver/NidThirdPartyLogin.xcframework"
        ),
        .target(
            name: "GoatPluginNaver",
            dependencies: ["GoatSDKCore", "NaverSdkManagerBinary", "NaverNidCoreVendorBinary", "NaverNidThirdPartyLoginVendorBinary"],
            path: "Sources/GoatPluginNaver",
        ),

        .binaryTarget(
            name: "VKSdkManagerBinary",
            path: "Artifacts/GoatPluginVK/VKSdkManager.xcframework.zip"
        ),
        .binaryTarget(
            name: "VKVKCaptchaSDKVendorBinary",
            path: "Artifacts/GoatPluginVK/VKCaptchaSDK.xcframework"
        ),
        .binaryTarget(
            name: "VKVKIDVendorBinary",
            path: "Artifacts/GoatPluginVK/VKID.xcframework"
        ),
        .binaryTarget(
            name: "VKVKIDCoreVendorBinary",
            path: "Artifacts/GoatPluginVK/VKIDCore.xcframework"
        ),
        .target(
            name: "GoatPluginVK",
            dependencies: ["GoatSDKCore", "VKSdkManagerBinary", "VKVKCaptchaSDKVendorBinary", "VKVKIDVendorBinary", "VKVKIDCoreVendorBinary"],
            path: "Sources/GoatPluginVK",
            resources: [
                .copy("VKID-Resources.bundle"),
                .copy("VKID-Core-Resources.bundle"),
            ],
        ),

        .binaryTarget(
            name: "MaxSdkManagerBinary",
            path: "Artifacts/GoatPluginApplovin/MaxSdkManager.xcframework.zip"
        ),
        .binaryTarget(
            name: "AdsGlobalPAGAdSDKVendorBinary",
            url: "https://repo.goatgames.com/artifactory/goatgames/com/goatgames/sdk/spm-ios-PAGAdSDK/5.13.5-53be1c31cf01b0d4/spm-ios-PAGAdSDK-5.13.5-53be1c31cf01b0d4.zip",
            checksum: "53be1c31cf01b0d499a4457fa6dfbf9eac28686f5c2f6d6954d163d05dacb090"
        ),
        .binaryTarget(
            name: "AdsGlobalTikTokBusinessSDKVendorBinary",
            path: "Artifacts/GoatPluginApplovin/TikTokBusinessSDK.xcframework"
        ),
        .binaryTarget(
            name: "AppLovinMediationBidMachineAdapterAppLovinMediationBidMachineAdapterVendorBinary",
            path: "Artifacts/GoatPluginApplovin/AppLovinMediationBidMachineAdapter.xcframework"
        ),
        .binaryTarget(
            name: "AppLovinMediationByteDanceAdapterAppLovinMediationByteDanceAdapterVendorBinary",
            path: "Artifacts/GoatPluginApplovin/AppLovinMediationByteDanceAdapter.xcframework"
        ),
        .binaryTarget(
            name: "AppLovinMediationFacebookAdapterAppLovinMediationFacebookAdapterVendorBinary",
            path: "Artifacts/GoatPluginApplovin/AppLovinMediationFacebookAdapter.xcframework"
        ),
        .binaryTarget(
            name: "AppLovinMediationGoogleAdapterAppLovinMediationGoogleAdapterVendorBinary",
            path: "Artifacts/GoatPluginApplovin/AppLovinMediationGoogleAdapter.xcframework"
        ),
        .binaryTarget(
            name: "AppLovinMediationMintegralAdapterAppLovinMediationMintegralAdapterVendorBinary",
            path: "Artifacts/GoatPluginApplovin/AppLovinMediationMintegralAdapter.xcframework"
        ),
        .binaryTarget(
            name: "AppLovinMediationMolocoAdapterAppLovinMediationMolocoAdapterVendorBinary",
            path: "Artifacts/GoatPluginApplovin/AppLovinMediationMolocoAdapter.xcframework"
        ),
        .binaryTarget(
            name: "AppLovinMediationUnityAdsAdapterAppLovinMediationUnityAdsAdapterVendorBinary",
            path: "Artifacts/GoatPluginApplovin/AppLovinMediationUnityAdsAdapter.xcframework"
        ),
        .binaryTarget(
            name: "AppLovinMediationYandexAdapterAppLovinMediationYandexAdapterVendorBinary",
            path: "Artifacts/GoatPluginApplovin/AppLovinMediationYandexAdapter.xcframework"
        ),
        .binaryTarget(
            name: "AppLovinSDKAppLovinSDKVendorBinary",
            path: "Artifacts/GoatPluginApplovin/AppLovinSDK.xcframework"
        ),
        .binaryTarget(
            name: "AppMetricaAdSupportAppMetricaAdSupportVendorBinary",
            path: "Artifacts/GoatPluginApplovin/AppMetricaAdSupport.xcframework"
        ),
        .binaryTarget(
            name: "AppMetricaCoreAppMetricaCoreVendorBinary",
            path: "Artifacts/GoatPluginApplovin/AppMetricaCore.xcframework"
        ),
        .binaryTarget(
            name: "AppMetricaCoreExtensionAppMetricaCoreExtensionVendorBinary",
            path: "Artifacts/GoatPluginApplovin/AppMetricaCoreExtension.xcframework"
        ),
        .binaryTarget(
            name: "AppMetricaCoreUtilsAppMetricaCoreUtilsVendorBinary",
            path: "Artifacts/GoatPluginApplovin/AppMetricaCoreUtils.xcframework"
        ),
        .binaryTarget(
            name: "AppMetricaCrashesAppMetricaCrashesVendorBinary",
            path: "Artifacts/GoatPluginApplovin/AppMetricaCrashes.xcframework"
        ),
        .binaryTarget(
            name: "AppMetricaEncodingUtilsAppMetricaEncodingUtilsVendorBinary",
            path: "Artifacts/GoatPluginApplovin/AppMetricaEncodingUtils.xcframework"
        ),
        .binaryTarget(
            name: "AppMetricaFMDBAppMetricaFMDBVendorBinary",
            path: "Artifacts/GoatPluginApplovin/AppMetricaFMDB.xcframework"
        ),
        .binaryTarget(
            name: "AppMetricaHostStateAppMetricaHostStateVendorBinary",
            path: "Artifacts/GoatPluginApplovin/AppMetricaHostState.xcframework"
        ),
        .binaryTarget(
            name: "AppMetricaIDSyncAppMetricaIDSyncVendorBinary",
            path: "Artifacts/GoatPluginApplovin/AppMetricaIDSync.xcframework"
        ),
        .binaryTarget(
            name: "AppMetricaIdentifiersAppMetricaIdentifiersVendorBinary",
            path: "Artifacts/GoatPluginApplovin/AppMetricaIdentifiers.xcframework"
        ),
        .binaryTarget(
            name: "AppMetricaKeychainAppMetricaKeychainVendorBinary",
            path: "Artifacts/GoatPluginApplovin/AppMetricaKeychain.xcframework"
        ),
        .binaryTarget(
            name: "AppMetricaLibraryAdapterAppMetricaLibraryAdapterVendorBinary",
            path: "Artifacts/GoatPluginApplovin/AppMetricaLibraryAdapter.xcframework"
        ),
        .binaryTarget(
            name: "AppMetricaLogAppMetricaLogVendorBinary",
            path: "Artifacts/GoatPluginApplovin/AppMetricaLog.xcframework"
        ),
        .binaryTarget(
            name: "AppMetricaLogSwiftAppMetricaLogSwiftVendorBinary",
            path: "Artifacts/GoatPluginApplovin/AppMetricaLogSwift.xcframework"
        ),
        .binaryTarget(
            name: "AppMetricaNetworkAppMetricaNetworkVendorBinary",
            path: "Artifacts/GoatPluginApplovin/AppMetricaNetwork.xcframework"
        ),
        .binaryTarget(
            name: "AppMetricaPlatformAppMetricaPlatformVendorBinary",
            path: "Artifacts/GoatPluginApplovin/AppMetricaPlatform.xcframework"
        ),
        .binaryTarget(
            name: "AppMetricaProtobufAppMetricaProtobufVendorBinary",
            path: "Artifacts/GoatPluginApplovin/AppMetricaProtobuf.xcframework"
        ),
        .binaryTarget(
            name: "AppMetricaProtobufUtilsAppMetricaProtobufUtilsVendorBinary",
            path: "Artifacts/GoatPluginApplovin/AppMetricaProtobufUtils.xcframework"
        ),
        .binaryTarget(
            name: "AppMetricaStorageUtilsAppMetricaStorageUtilsVendorBinary",
            path: "Artifacts/GoatPluginApplovin/AppMetricaStorageUtils.xcframework"
        ),
        .binaryTarget(
            name: "AppMetricaSynchronizationAppMetricaSynchronizationVendorBinary",
            path: "Artifacts/GoatPluginApplovin/AppMetricaSynchronization.xcframework"
        ),
        .binaryTarget(
            name: "BidMachineBidMachineVendorBinary",
            path: "Artifacts/GoatPluginApplovin/BidMachine.xcframework"
        ),
        .binaryTarget(
            name: "ChartboostSDKChartboostSDKVendorBinary",
            path: "Artifacts/GoatPluginApplovin/ChartboostSDK.xcframework"
        ),
        .binaryTarget(
            name: "FBAudienceNetworkFBAudienceNetworkVendorBinary",
            path: "Artifacts/GoatPluginApplovin/FBAudienceNetwork.xcframework"
        ),
        .binaryTarget(
            name: "GoogleMobileAdsSDKGoogleMobileAdsVendorBinary",
            path: "Artifacts/GoatPluginApplovin/GoogleMobileAds.xcframework"
        ),
        .binaryTarget(
            name: "GoogleUserMessagingPlatformUserMessagingPlatformVendorBinary",
            path: "Artifacts/GoatPluginApplovin/UserMessagingPlatform.xcframework"
        ),
        .binaryTarget(
            name: "IronSourceAdQualitySDKIronSourceAdQualitySDKVendorBinary",
            path: "Artifacts/GoatPluginApplovin/IronSourceAdQualitySDK.xcframework"
        ),
        .binaryTarget(
            name: "KSCrashKSCrashVendorBinary",
            path: "Artifacts/GoatPluginApplovin/KSCrash.xcframework"
        ),
        .binaryTarget(
            name: "MintegralAdSDKMTGSDKVendorBinary",
            path: "Artifacts/GoatPluginApplovin/MTGSDK.xcframework"
        ),
        .binaryTarget(
            name: "MintegralAdSDKMTGSDKBannerVendorBinary",
            path: "Artifacts/GoatPluginApplovin/MTGSDKBanner.xcframework"
        ),
        .binaryTarget(
            name: "MintegralAdSDKMTGSDKBiddingVendorBinary",
            path: "Artifacts/GoatPluginApplovin/MTGSDKBidding.xcframework"
        ),
        .binaryTarget(
            name: "MintegralAdSDKMTGSDKInterstitialVideoVendorBinary",
            path: "Artifacts/GoatPluginApplovin/MTGSDKInterstitialVideo.xcframework"
        ),
        .binaryTarget(
            name: "MintegralAdSDKMTGSDKNativeAdvancedVendorBinary",
            path: "Artifacts/GoatPluginApplovin/MTGSDKNativeAdvanced.xcframework"
        ),
        .binaryTarget(
            name: "MintegralAdSDKMTGSDKNewInterstitialVendorBinary",
            path: "Artifacts/GoatPluginApplovin/MTGSDKNewInterstitial.xcframework"
        ),
        .binaryTarget(
            name: "MintegralAdSDKMTGSDKRewardVendorBinary",
            path: "Artifacts/GoatPluginApplovin/MTGSDKReward.xcframework"
        ),
        .binaryTarget(
            name: "MintegralAdSDKMTGSDKSplashVendorBinary",
            path: "Artifacts/GoatPluginApplovin/MTGSDKSplash.xcframework"
        ),
        .binaryTarget(
            name: "MolocoSDKiOSMolocoSDKVendorBinary",
            path: "Artifacts/GoatPluginApplovin/MolocoSDK.xcframework"
        ),
        .binaryTarget(
            name: "OMSDKAppodealOMSDKAppodealVendorBinary",
            path: "Artifacts/GoatPluginApplovin/OMSDK_Appodeal.xcframework"
        ),
        .binaryTarget(
            name: "UnityAdsUnityAdsVendorBinary",
            path: "Artifacts/GoatPluginApplovin/UnityAds.xcframework"
        ),
        .binaryTarget(
            name: "UnityCoherenceLibUnityCoherenceLibVendorBinary",
            path: "Artifacts/GoatPluginApplovin/UnityCoherenceLib.xcframework"
        ),
        .binaryTarget(
            name: "VungleAdsVungleAdsSDKVendorBinary",
            path: "Artifacts/GoatPluginApplovin/VungleAdsSDK.xcframework"
        ),
        .binaryTarget(
            name: "YandexMobileAdsYandexMobileAdsVendorBinary",
            path: "Artifacts/GoatPluginApplovin/YandexMobileAds.xcframework"
        ),
        .target(
            name: "GoatPluginApplovin",
            dependencies: ["GoatSDKCore", "MaxSdkManagerBinary", "AppLovinMediationGoogleAdapterAppLovinMediationGoogleAdapterVendorBinary", "AppLovinSDKAppLovinSDKVendorBinary", "ChartboostSDKChartboostSDKVendorBinary", "GoogleMobileAdsSDKGoogleMobileAdsVendorBinary", "GoogleUserMessagingPlatformUserMessagingPlatformVendorBinary", "VungleAdsVungleAdsSDKVendorBinary"],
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
            dependencies: ["GoatPluginApplovin", "AppLovinMediationFacebookAdapterAppLovinMediationFacebookAdapterVendorBinary", "FBAudienceNetworkFBAudienceNetworkVendorBinary"],
            path: "Sources/GoatPluginApplovinMediationMeta",
        ),
        .target(
            name: "GoatPluginApplovinMediationMintegral",
            dependencies: ["GoatPluginApplovin", "AdsGlobalPAGAdSDKVendorBinary", "AdsGlobalTikTokBusinessSDKVendorBinary", "AppLovinMediationMintegralAdapterAppLovinMediationMintegralAdapterVendorBinary", "MintegralAdSDKMTGSDKBannerVendorBinary", "MintegralAdSDKMTGSDKBiddingVendorBinary", "MintegralAdSDKMTGSDKInterstitialVideoVendorBinary", "MintegralAdSDKMTGSDKNativeAdvancedVendorBinary", "MintegralAdSDKMTGSDKNewInterstitialVendorBinary", "MintegralAdSDKMTGSDKRewardVendorBinary", "MintegralAdSDKMTGSDKSplashVendorBinary", "MintegralAdSDKMTGSDKVendorBinary"],
            path: "Sources/GoatPluginApplovinMediationMintegral",
            resources: [
                .copy("PAGAdSDK.bundle"),
                .copy("MTGResources.bundle"),
            ],
        ),
        .target(
            name: "GoatPluginApplovinMediationPangle",
            dependencies: ["GoatPluginApplovin", "AdsGlobalPAGAdSDKVendorBinary", "AdsGlobalTikTokBusinessSDKVendorBinary", "AppLovinMediationByteDanceAdapterAppLovinMediationByteDanceAdapterVendorBinary"],
            path: "Sources/GoatPluginApplovinMediationPangle",
            resources: [
                .copy("PAGAdSDK.bundle"),
            ],
        ),
        .target(
            name: "GoatPluginApplovinMediationUnityAds",
            dependencies: ["GoatPluginApplovin", "AppLovinMediationUnityAdsAdapterAppLovinMediationUnityAdsAdapterVendorBinary", "UnityAdsUnityAdsVendorBinary", "UnityCoherenceLibUnityCoherenceLibVendorBinary"],
            path: "Sources/GoatPluginApplovinMediationUnityAds",
        ),
        .target(
            name: "GoatPluginApplovinMediationBidMachine",
            dependencies: ["GoatPluginApplovin", "AppLovinMediationBidMachineAdapterAppLovinMediationBidMachineAdapterVendorBinary", "BidMachineBidMachineVendorBinary", "OMSDKAppodealOMSDKAppodealVendorBinary"],
            path: "Sources/GoatPluginApplovinMediationBidMachine",
        ),
        .target(
            name: "GoatPluginApplovinMediationMoloco",
            dependencies: ["GoatPluginApplovin", "AppLovinMediationMolocoAdapterAppLovinMediationMolocoAdapterVendorBinary", "MolocoSDKiOSMolocoSDKVendorBinary"],
            path: "Sources/GoatPluginApplovinMediationMoloco",
        ),
        .target(
            name: "GoatPluginApplovinMediationYandex",
            dependencies: ["GoatPluginApplovin", "AppLovinMediationYandexAdapterAppLovinMediationYandexAdapterVendorBinary", "AppMetricaAdSupportAppMetricaAdSupportVendorBinary", "AppMetricaCoreAppMetricaCoreVendorBinary", "AppMetricaCoreExtensionAppMetricaCoreExtensionVendorBinary", "AppMetricaCoreUtilsAppMetricaCoreUtilsVendorBinary", "AppMetricaCrashesAppMetricaCrashesVendorBinary", "AppMetricaEncodingUtilsAppMetricaEncodingUtilsVendorBinary", "AppMetricaFMDBAppMetricaFMDBVendorBinary", "AppMetricaHostStateAppMetricaHostStateVendorBinary", "AppMetricaIDSyncAppMetricaIDSyncVendorBinary", "AppMetricaIdentifiersAppMetricaIdentifiersVendorBinary", "AppMetricaKeychainAppMetricaKeychainVendorBinary", "AppMetricaLibraryAdapterAppMetricaLibraryAdapterVendorBinary", "AppMetricaLogAppMetricaLogVendorBinary", "AppMetricaLogSwiftAppMetricaLogSwiftVendorBinary", "AppMetricaNetworkAppMetricaNetworkVendorBinary", "AppMetricaPlatformAppMetricaPlatformVendorBinary", "AppMetricaProtobufAppMetricaProtobufVendorBinary", "AppMetricaProtobufUtilsAppMetricaProtobufUtilsVendorBinary", "AppMetricaStorageUtilsAppMetricaStorageUtilsVendorBinary", "AppMetricaSynchronizationAppMetricaSynchronizationVendorBinary", "IronSourceAdQualitySDKIronSourceAdQualitySDKVendorBinary", "KSCrashKSCrashVendorBinary", "YandexMobileAdsYandexMobileAdsVendorBinary"],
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
