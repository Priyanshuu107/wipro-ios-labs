// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "Lab5D",
    platforms: [.macOS(.v13)],
    targets: [
        .executableTarget(
            name: "Lab5D",
            path: "Sources"
        )
    ]
)
