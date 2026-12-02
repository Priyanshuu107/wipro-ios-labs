// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "Lab10A",
    platforms: [.macOS(.v13), .iOS(.v16)],
    products: [
        .library(name: "Lab10ACore", targets: ["Lab10ACore"])
    ],
    targets: [
        .target(
            name: "Lab10ACore",
            path: "Sources/Lab10ACore"
        ),
        .testTarget(
            name: "Lab10ACoreTests",
            dependencies: ["Lab10ACore"],
            path: "Tests/Lab10ACoreTests"
        )
    ]
)
