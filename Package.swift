// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "MrMacintosh",
    platforms: [.macOS(.v13)],
    targets: [
        .executableTarget(
            name: "MrMacintosh",
            path: "Sources/MrMacintosh"
        )
    ]
)
