// swift-tools-version: 6.0
import PackageDescription

// Umbrella package: re-exports GoatSDKCore + all plugins (same products as legacy single Package.swift).
// Core-only integration: add dependency on subdirectory `GoatSDKCore` only (see README).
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
        .package(path: "GoatSDKCore"),
        .package(path: "GoatSDKPlugins"),
    ],
    targets: [
        .target(
            name: "GoatSDKCoreProduct",
            dependencies: [.product(name: "GoatSDKCore", package: "GoatSDKCore")],
            path: "Sources/GoatSDKCoreProduct"
        ),
        .target(
            name: "GoatPluginApplovinProduct",
            dependencies: [
                .product(name: "GoatSDKCore", package: "GoatSDKCore"),
                .product(name: "GoatPluginApplovin", package: "GoatSDKPlugins"),
            ],
            path: "Sources/GoatPluginApplovinProduct"
        ),
        .target(
            name: "GoatPluginAppsflyerProduct",
            dependencies: [
                .product(name: "GoatSDKCore", package: "GoatSDKCore"),
                .product(name: "GoatPluginAppsflyer", package: "GoatSDKPlugins"),
            ],
            path: "Sources/GoatPluginAppsflyerProduct"
        ),
        .target(
            name: "GoatPluginFacebookProduct",
            dependencies: [
                .product(name: "GoatSDKCore", package: "GoatSDKCore"),
                .product(name: "GoatPluginFacebook", package: "GoatSDKPlugins"),
            ],
            path: "Sources/GoatPluginFacebookProduct"
        ),
        .target(
            name: "GoatPluginFirebaseProduct",
            dependencies: [
                .product(name: "GoatSDKCore", package: "GoatSDKCore"),
                .product(name: "GoatPluginFirebase", package: "GoatSDKPlugins"),
            ],
            path: "Sources/GoatPluginFirebaseProduct"
        ),
        .target(
            name: "GoatPluginNaverProduct",
            dependencies: [
                .product(name: "GoatSDKCore", package: "GoatSDKCore"),
                .product(name: "GoatPluginNaver", package: "GoatSDKPlugins"),
            ],
            path: "Sources/GoatPluginNaverProduct"
        ),
        .target(
            name: "GoatPluginTiktokProduct",
            dependencies: [
                .product(name: "GoatSDKCore", package: "GoatSDKCore"),
                .product(name: "GoatPluginTiktok", package: "GoatSDKPlugins"),
            ],
            path: "Sources/GoatPluginTiktokProduct"
        ),
        .target(
            name: "GoatPluginVKProduct",
            dependencies: [
                .product(name: "GoatSDKCore", package: "GoatSDKCore"),
                .product(name: "GoatPluginVK", package: "GoatSDKPlugins"),
            ],
            path: "Sources/GoatPluginVKProduct"
        ),
    ]
)
