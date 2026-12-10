// swift-tools-version: 6.0
// Package.swift must live at the repository root for SwiftPM git dependencies.
import PackageDescription

let package = Package(
    name: "DesignSystem",
    platforms: [
        .iOS(.v15),
        .macOS(.v12), // lets `swift test` run on the host; not a supported app platform
    ],
    products: [
        .library(name: "DesignTokens", targets: ["DesignTokens"]),
        .library(name: "DesignSystemSwiftUI", targets: ["DesignSystemSwiftUI"]),
        .library(name: "DesignSystemUIKit", targets: ["DesignSystemUIKit"]),
    ],
    targets: [
        .target(
            name: "DesignTokens",
            path: "packages/ios/Sources/DesignTokens"
        ),
        .target(
            name: "DesignSystemFonts",
            dependencies: ["DesignTokens"],
            path: "packages/ios/Sources/DesignSystemFonts",
            resources: [.copy("Resources/Fonts")]
        ),
        .target(
            name: "DesignSystemSwiftUI",
            dependencies: ["DesignTokens", "DesignSystemFonts"],
            path: "packages/ios/Sources/DesignSystemSwiftUI"
        ),
        .target(
            name: "DesignSystemUIKit",
            dependencies: ["DesignTokens", "DesignSystemFonts"],
            path: "packages/ios/Sources/DesignSystemUIKit"
        ),
        .testTarget(
            name: "DesignTokensTests",
            dependencies: ["DesignTokens"],
            path: "packages/ios/Tests/DesignTokensTests"
        ),
        .testTarget(
            name: "DesignSystemSwiftUITests",
            dependencies: ["DesignSystemSwiftUI"],
            path: "packages/ios/Tests/DesignSystemSwiftUITests"
        ),
        .testTarget(
            name: "DesignSystemUIKitTests",
            dependencies: ["DesignSystemUIKit"],
            path: "packages/ios/Tests/DesignSystemUIKitTests"
        ),
    ],
    swiftLanguageModes: [.v6]
)
