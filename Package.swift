// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "SwiftInference",
    platforms: [.macOS(.v13), .iOS(.v16)],
    products: [
        .library(name: "SwiftInference", targets: ["SwiftInference"]),
        .executable(name: "stroke", targets: ["Demo"])
    ],
    targets: [
        .target(name: "SwiftInference", resources: [.copy("Stroke.mlmodel")]),
        .executableTarget(name: "Demo", dependencies: ["SwiftInference"]),
        .testTarget(name: "SwiftInferenceTests", dependencies: ["SwiftInference"])
    ]
)
