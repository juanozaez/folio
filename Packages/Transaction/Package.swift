// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "Transaction",
    platforms: [.macOS(.v14)],
    products: [
        .library(name: "Transaction", targets: ["Transaction"])
    ],
    targets: [
        .target(name: "Transaction"),
        .testTarget(
            name: "TransactionTests",
            dependencies: ["Transaction"]
        )
    ]
)
