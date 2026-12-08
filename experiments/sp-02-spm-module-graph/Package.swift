// swift-tools-version: 6.4
import PackageDescription

let tca: Target.Dependency = .product(name: "ComposableArchitecture", package: "swift-composable-architecture")
let package = Package(
    name: "CoinInsightSP02",
    platforms: [.iOS("26.2"), .macOS("13.0")],
    products: [.library(name: "AppFeature", targets: ["AppFeature"])],
    dependencies: [.package(url: "https://github.com/pointfreeco/swift-composable-architecture", exact: "1.26.2")],
    targets: [
        .target(name: "CIDomain", path: "Sources/Domain"),
        .target(name: "CIApplicationServices", dependencies: ["CIDomain"], path: "Sources/ApplicationServices"),
        .target(name: "Networking", dependencies: ["CIDomain", "CIApplicationServices"]),
        .target(name: "Persistence", dependencies: ["CIDomain", "CIApplicationServices"]),
        .target(name: "DesignSystem"),
        .target(name: "MarketsFeature", dependencies: ["CIDomain", "CIApplicationServices", tca]),
        .target(name: "AssetDetailsFeature", dependencies: ["CIDomain", tca]),
        .target(name: "PortfolioFeature", dependencies: ["CIDomain", tca]),
        .target(name: "AIAnalysisFeature", dependencies: [tca]),
        .target(name: "AppFeature", dependencies: ["CIDomain", "CIApplicationServices", "Networking", "Persistence", "DesignSystem", "MarketsFeature", "AssetDetailsFeature", "PortfolioFeature", "AIAnalysisFeature", tca]),
        .testTarget(name: "CoinInsightSP02Tests", dependencies: ["AppFeature", "MarketsFeature", "PortfolioFeature", "CIApplicationServices", "Networking", "Persistence", "CIDomain", tca]),
    ],
    swiftLanguageModes: [.v6]
)
