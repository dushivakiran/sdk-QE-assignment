// swift-tools-version:5.9
// Packages the shared feature files as a Swift package for the iOS repo.
// Real life: consumed with .package(url: "<sdk-tests repo>", from: "<version>").
import PackageDescription

let package = Package(
    name: "sdk-tests",
    platforms: [.iOS(.v15), .macOS(.v12)],
    products: [
        .library(name: "SDKTestSpecs", targets: ["SDKTestSpecs"]),
    ],
    targets: [
        .target(
            name: "SDKTestSpecs",
            path: ".",
            exclude: ["packaging/android", "scripts", "README.md", "levels.yml", "boundaries.yml", "compatibility"],
            sources: ["packaging/ios"],
            resources: [.copy("features")]
        ),
    ]
)
