// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "Folio",
    platforms: [.macOS(.v14)],
    targets: [
        .target(name: "Transaction"),
        .target(name: "Position", dependencies: ["Transaction"]),
        .target(name: "CashDeposit", dependencies: ["Transaction"]),
        .target(name: "NewTransaction", dependencies: ["Transaction"]),
        .target(
            name: "Portfolio",
            dependencies: ["NewTransaction", "Position", "Transaction"]
        ),
        .executableTarget(
            name: "Folio",
            dependencies: ["Portfolio", "Position", "Transaction"]
        ),
        .testTarget(
            name: "TransactionTests",
            dependencies: ["Transaction"]
        ),
        .testTarget(
            name: "PositionTests",
            dependencies: ["Position", "Transaction", "TransactionTests"]
        ),
        .testTarget(
            name: "CashDepositTests",
            dependencies: ["CashDeposit", "Transaction", "TransactionTests"]
        )
    ]
)
