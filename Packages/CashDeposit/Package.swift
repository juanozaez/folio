// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "CashDeposit",
    platforms: [.macOS(.v14)],
    products: [
        .library(name: "CashDeposit", targets: ["CashDeposit"])
    ],
    dependencies: [
        .package(path: "../Transaction")
    ],
    targets: [
        .target(
            name: "CashDeposit",
            dependencies: [
                .product(name: "Transaction", package: "transaction")
            ]
        ),
        .testTarget(
            name: "CashDepositTests",
            dependencies: [
                "CashDeposit",
                .product(name: "Transaction", package: "transaction"),
                .product(name: "TransactionTestSupport", package: "transaction")
            ]
        )
    ]
)
