// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "Folio",
    platforms: [.macOS(.v14)],
    targets: [
        .target(name: "ExchangeRates", path: "Sources/Market/ExchangeRates"),
        .target(name: "StockPrices", path: "Sources/Market/StockPrices"),
        .target(name: "Transaction"),
        .target(name: "Position", dependencies: ["ExchangeRates", "StockPrices", "Transaction"]),
        .target(name: "CashDeposit", dependencies: ["ExchangeRates", "Transaction"]),
        .target(name: "NewTransaction", dependencies: ["Transaction"]),
        .target(name: "NewCashDeposit", dependencies: ["CashDeposit"]),
        .target(
            name: "Portfolio",
            dependencies: ["CashDeposit", "NewCashDeposit", "NewTransaction", "Position", "Transaction"],
            resources: [.copy("Resources/CompanyLogos")]
        ),
        .executableTarget(
            name: "Folio",
            dependencies: [
                "CashDeposit",
                "ExchangeRates",
                "Portfolio",
                "Position",
                "StockPrices",
                "Transaction",
            ]
        ),
        .testTarget(
            name: "ExchangeRatesTests",
            dependencies: ["ExchangeRates"]
        ),
        .testTarget(
            name: "StockPricesTests",
            dependencies: ["StockPrices"]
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
                "StockPrices",
                "StockPricesTests",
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
                "StockPrices",
                "Transaction",
            ]
        )
    ]
)
