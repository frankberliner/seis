// swift-tools-version: 6.0
// vfg-stream: NVIDIA Video Frame Generation (VFG) on MLX as a stdin/stdout frame server for Seis.
// FrameGeneration*.swift come from DLSSMac (Apache-2.0); see Tools/vfg-stream/NOTICE.
import PackageDescription

let package = Package(
    name: "vfg-stream",
    platforms: [.macOS(.v14)],
    dependencies: [
        // Must match the MLX build of Vendor/Runtimes/DLSS5/runtime/mlx.metallib, which vfg-stream loads.
        .package(url: "https://github.com/ml-explore/mlx-swift", exact: "0.33.1"),
    ],
    targets: [
        .executableTarget(
            name: "vfg-stream",
            dependencies: [
                .product(name: "MLX", package: "mlx-swift"),
                .product(name: "MLXNN", package: "mlx-swift"),
            ],
            swiftSettings: [.swiftLanguageMode(.v5)]
        ),
    ]
)
