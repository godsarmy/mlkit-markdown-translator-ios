// swift-tools-version: 5.9

import PackageDescription

let package = Package(
    name: "ExampleApp",
    platforms: [
        .iOS("15.5"),
        .macOS(.v14),
    ],
    products: [
        // An xtool project should contain exactly one library product,
        // representing the main app.
        .library(
            name: "ExampleApp",
            targets: ["ExampleApp"]
        ),
    ],
    dependencies: [
        .package(path: "../../Adapter/MLKitMarkdownTranslatorMLKitAdapter")
    ],
    targets: [
        .target(
            name: "ExampleApp",
            dependencies: [
                .product(name: "MLKitMarkdownTranslatorMLKitAdapter", package: "MLKitMarkdownTranslatorMLKitAdapter")
            ]
        ),
    ]
)
