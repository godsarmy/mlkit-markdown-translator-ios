// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "MLKitMarkdownTranslatorMLKitAdapter",
    products: [
        .library(
            name: "MLKitMarkdownTranslatorMLKitAdapter",
            targets: ["MLKitMarkdownTranslatorMLKitAdapter"]
        )
    ],
    dependencies: [
        .package(path: "../..")
    ],
    targets: [
        .target(
            name: "MLKitMarkdownTranslatorMLKitAdapter",
            dependencies: [
                .product(
                    name: "MLKitMarkdownTranslator",
                    package: "mlkit-markdown-translator-ios"
                )
            ],
            path: "Sources/MLKitMarkdownTranslatorMLKitAdapter"
        ),
        .testTarget(
            name: "MLKitMarkdownTranslatorMLKitAdapterTests",
            dependencies: [
                "MLKitMarkdownTranslatorMLKitAdapter",
                .product(
                    name: "MLKitMarkdownTranslator",
                    package: "mlkit-markdown-translator-ios"
                )
            ],
            path: "Tests/MLKitMarkdownTranslatorMLKitAdapterTests"
        )
    ]
)
