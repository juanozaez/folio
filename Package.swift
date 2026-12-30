// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "Folio",
    platforms: [.macOS(.v14)],
    dependencies: [
        .package(path: "Packages/Position"),
        .package(path: "Packages/Transaction")
    ],
    targets: [
        .executableTarget(
            name: "Folio",
            dependencies: [
                .product(name: "Position", package: "position"),
                .product(name: "Transaction", package: "transaction")
            ],
            path: "Sources/Folio"
        )
    ]
)
