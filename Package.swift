// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "validation-package",
    platforms: [
        .iOS(.v17),
        .macOS(.v14)
    ],
    products: [
        .library(
            name: "Validation",
            targets: ["Validation"]
        )
    ],
    targets: [
        .target(
            name: "Validation",
            dependencies: [],
            path: "sources/validation"
        )
    ]
)
