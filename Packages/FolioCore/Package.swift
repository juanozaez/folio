// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "FolioCore",
    platforms: [.macOS(.v14)],
    products: [
        .library(name: "FolioCore", targets: ["FolioCore"]),
        .library(name: "FolioSampleData", targets: ["FolioSampleData"])
    ],
    targets: [
        .target(name: "FolioCore"),
        .target(name: "FolioSampleData", dependencies: ["FolioCore"]),
        .testTarget(
            name: "FolioCoreTests",
            dependencies: ["FolioCore", "FolioSampleData"]
        )
    ]
)
