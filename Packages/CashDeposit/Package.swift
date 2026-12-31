// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "CashDeposit",
    platforms: [.macOS(.v14)],
    products: [
        .library(name: "CashDeposit", targets: ["CashDeposit"])
    ],
    targets: [
        .target(name: "CashDeposit"),
        .testTarget(
            name: "CashDepositTests",
            dependencies: ["CashDeposit"]
        )
    ]
)
