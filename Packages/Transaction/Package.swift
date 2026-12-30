// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "Transaction",
    platforms: [.macOS(.v14)],
    products: [
        .library(name: "Transaction", targets: ["Transaction"]),
        .library(name: "TransactionTestSupport", targets: ["TransactionTestSupport"])
    ],
    targets: [
        .target(name: "Transaction"),
        .target(
            name: "TransactionTestSupport",
            dependencies: ["Transaction"],
            path: "Tests/TransactionTests/Shared"
        ),
        .testTarget(
            name: "TransactionTests",
            dependencies: ["Transaction", "TransactionTestSupport"],
            exclude: ["Shared"]
        )
    ]
)
