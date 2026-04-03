// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "MLKitMarkdownTranslator",
    platforms: [
        .iOS("15.5")
    ],
    products: [
        .library(
            name: "MLKitMarkdownTranslator",
            targets: ["MLKitMarkdownTranslator"]
        )
    ],
    dependencies: [
        .package(url: "https://github.com/apple/swift-markdown", from: "0.5.0")
    ],
    targets: [
        .target(
            name: "MLKitMarkdownTranslator",
            dependencies: [
                .product(name: "Markdown", package: "swift-markdown")
            ],
            path: "Sources/MLKitMarkdownTranslator"
        ),
        .testTarget(
            name: "MLKitMarkdownTranslatorTests",
            dependencies: ["MLKitMarkdownTranslator"],
            path: "Tests/MLKitMarkdownTranslatorTests"
        )
    ]
)
