// swift-tools-version: 6.0
import PackageDescription

/// Standalone Goat SDK Core (maps to GoatSDKCore.podspec 5.10.0).
/// Add this package directory only in Xcode to avoid pulling plugin third-party SDKs.
let package = Package(
    name: "GoatSDKCore",
    platforms: [.iOS(.v15)],
    products: [
        .library(name: "GoatSDKCore", targets: ["GoatSDKCore"]),
    ],
    targets: [
        .binaryTarget(
            name: "GoatSDKBinary",
            path: "../Artifacts/GoatSDKCore/GoatSDK.xcframework.zip"
        ),
        .binaryTarget(
            name: "GoatBasicBinary",
            path: "../Artifacts/GoatSDKCore/GoatBasic.xcframework.zip"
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
                .linkedLibrary("sqlite3"),
                .linkedLibrary("z"),
                .linkedLibrary("compression"),
            ]
        ),
    ]
)
