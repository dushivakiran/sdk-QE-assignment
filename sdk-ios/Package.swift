// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "sdk-ios",
    platforms: [.iOS(.v15), .macOS(.v12)],
    products: [
        .library(name: "SecureSDK", targets: ["SecureSDK"]),
    ],
    dependencies: [
        // Shared feature files. Real life: .package(url: "<sdk-tests repo>", from: "<version>")
        .package(path: "../sdk-tests"),
    ],
    targets: [
        .target(name: "SecureSDK"),
        .testTarget(
            name: "SecureSDKTests",
            dependencies: ["SecureSDK", .product(name: "SDKTestSpecs", package: "sdk-tests")]
        ),
    ]
)
