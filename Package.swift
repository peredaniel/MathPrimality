// swift-tools-version: 6.0

import PackageDescription

let package = Package(
    name: "MathPrimality",
    platforms: [
        .iOS(.v15),
        .tvOS(.v15),
        .macOS(.v12),
        .watchOS(.v8),
        .visionOS(.v1),
    ],
    products: [
        .library(name: "MathPrimality", targets: ["MathPrimality"]),
    ],
    targets: [
        .target(name: "MathPrimality"),
        .target(
            name: "MathPrimalityTestSupport",
            path: "Tests/MathPrimalityTestSupport",
            resources: [.process("Resources")]
        ),
        .testTarget(
            name: "MathPrimalityTests",
            dependencies: ["MathPrimality", "MathPrimalityTestSupport"]
        ),
        .testTarget(
            name: "MathPrimalityPerformanceTests",
            dependencies: ["MathPrimality", "MathPrimalityTestSupport"]
        ),
    ]
)
