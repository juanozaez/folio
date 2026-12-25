// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "Position",
    platforms: [.macOS(.v14)],
    products: [
        .library(name: "Position", targets: ["Position"]),
        .library(name: "PositionInfrastructure", targets: ["PositionInfrastructure"])
    ],
    targets: [
        .target(name: "Position"),
        .target(name: "PositionInfrastructure", dependencies: ["Position"]),
        .testTarget(
            name: "PositionTests",
            dependencies: ["Position", "PositionInfrastructure"]
        )
    ]
)
