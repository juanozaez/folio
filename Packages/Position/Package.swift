// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "Position",
    platforms: [.macOS(.v14)],
    products: [
        .library(name: "Position", targets: ["Position"])
    ],
    dependencies: [
        .package(path: "../Transaction")
    ],
    targets: [
        .target(
            name: "Position",
            dependencies: [
                .product(name: "Transaction", package: "transaction")
            ]
        ),
        .testTarget(
            name: "PositionTests",
            dependencies: [
                "Position",
                .product(name: "Transaction", package: "transaction"),
                .product(name: "TransactionTestSupport", package: "transaction")
            ]
        )
    ]
)
