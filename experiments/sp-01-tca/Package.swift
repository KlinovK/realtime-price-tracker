// swift-tools-version: 6.4
import PackageDescription

let package = Package(
    name: "CoinInsightSP01",
    platforms: [.iOS("26.2"), .macOS("13.0")],
    products: [.library(name: "CoinInsightSP01", targets: ["CoinInsightSP01"])],
    dependencies: [
        .package(url: "https://github.com/pointfreeco/swift-composable-architecture", exact: "1.26.2")
    ],
    targets: [
        .target(
            name: "CoinInsightSP01",
            dependencies: [.product(name: "ComposableArchitecture", package: "swift-composable-architecture")],
            swiftSettings: [.defaultIsolation(MainActor.self), .enableExperimentalFeature("StrictConcurrency")]
        ),
        .testTarget(
            name: "CoinInsightSP01Tests",
            dependencies: ["CoinInsightSP01", .product(name: "ComposableArchitecture", package: "swift-composable-architecture")],
            swiftSettings: [.enableExperimentalFeature("StrictConcurrency")]
        )
    ],
    swiftLanguageModes: [.v6]
)
