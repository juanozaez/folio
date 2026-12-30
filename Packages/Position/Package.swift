// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "Position",
    platforms: [.macOS(.v14)],
    products: [
        .library(name: "Position", targets: ["Position"])
    ],
    targets: [
        .target(name: "Position"),
        .testTarget(
            name: "PositionTests",
            dependencies: ["Position"]
        )
    ]
)
