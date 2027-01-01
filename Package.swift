// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "Folio",
    platforms: [.macOS(.v14)],
    targets: [
        .target(name: "Market"),
        .target(name: "Transaction"),
        .target(name: "Position", dependencies: ["Transaction"]),
        .target(name: "CashDeposit", dependencies: ["Transaction"]),
        .target(name: "NewTransaction", dependencies: ["Transaction"]),
        .target(name: "NewCashDeposit", dependencies: ["CashDeposit"]),
        .target(
            name: "Portfolio",
            dependencies: ["CashDeposit", "NewCashDeposit", "NewTransaction", "Position", "Transaction"]
        ),
        .executableTarget(
            name: "Folio",
            dependencies: ["CashDeposit", "Market", "Portfolio", "Position", "Transaction"]
        ),
        .testTarget(
            name: "MarketTests",
            dependencies: ["Market"]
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
        ),
        .testTarget(
            name: "NewCashDepositTests",
            dependencies: ["NewCashDeposit", "CashDeposit"]
        ),
        .testTarget(
            name: "PortfolioTests",
            dependencies: [
                "Portfolio",
                "CashDeposit",
                "NewCashDeposit",
                "NewTransaction",
                "Position",
                "Transaction",
            ]
        )
    ]
)
