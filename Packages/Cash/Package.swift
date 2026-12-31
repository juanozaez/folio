// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "Cash",
    platforms: [.macOS(.v14)],
    products: [
        .library(name: "Cash", targets: ["Cash"])
    ],
    targets: [
        .target(name: "Cash"),
        .testTarget(
            name: "CashTests",
            dependencies: ["Cash"]
        )
    ]
)
