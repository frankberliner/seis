// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "Seis",
    platforms: [.macOS("27.0")],
    targets: [
        .executableTarget(
            name: "Seis",
            path: "Sources/Seis",
            swiftSettings: [.swiftLanguageMode(.v5)]
        ),
    ]
)
