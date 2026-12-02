// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "Lab5C",
    platforms: [.macOS(.v13)],
    targets: [
        .executableTarget(
            name: "Lab5C",
            path: "Sources"
        )
    ]
)
