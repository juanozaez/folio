// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "Folio",
    platforms: [.macOS(.v14)],
    targets: [
        .target(name: "ExchangeRates", path: "Sources/Market/ExchangeRates"),
        .target(
            name: "Stock",
            path: "Sources/Market/Stock",
            resources: [.copy("Resources/StockLogos")]
        ),
        .target(name: "Transaction"),
        .target(name: "Position", dependencies: ["ExchangeRates", "Stock", "Transaction"]),
        .target(name: "CashDeposit", dependencies: ["ExchangeRates", "Transaction"]),
        .target(name: "NewTransaction", dependencies: ["Transaction"]),
        .target(name: "NewCashDeposit", dependencies: ["CashDeposit"]),
        .target(
            name: "Portfolio",
            dependencies: ["CashDeposit", "NewCashDeposit", "NewTransaction", "Position", "Stock", "Transaction"]
        ),
        .executableTarget(
            name: "Folio",
            dependencies: [
                "CashDeposit",
                "ExchangeRates",
                "Portfolio",
                "Position",
                "Stock",
                "Transaction",
            ]
        ),
        .testTarget(
            name: "ExchangeRatesTests",
            dependencies: ["ExchangeRates"]
        ),
        .testTarget(
            name: "StockTests",
            dependencies: ["Stock"]
        ),
        .testTarget(
            name: "TransactionTests",
            dependencies: ["Transaction"]
        ),
        .testTarget(
            name: "PositionTests",
            dependencies: [
                "ExchangeRates",
                "ExchangeRatesTests",
                "Position",
                "Stock",
                "StockTests",
                "Transaction",
                "TransactionTests",
            ]
        ),
        .testTarget(
            name: "CashDepositTests",
            dependencies: ["CashDeposit", "ExchangeRates", "ExchangeRatesTests", "Transaction", "TransactionTests"]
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
                "ExchangeRates",
                "NewCashDeposit",
                "NewTransaction",
                "Position",
                "Stock",
                "Transaction",
            ]
        )
    ]
)
