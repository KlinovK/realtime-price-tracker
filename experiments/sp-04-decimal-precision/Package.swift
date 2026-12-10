// swift-tools-version: 6.4
import PackageDescription

let package = Package(
    name: "CoinInsightSP04",
    platforms: [.iOS("26.2"), .macOS("14.0")],
    products: [.library(name: "CoinInsightSP04", targets: ["CoinInsightSP04"])],
    targets: [
        .target(name: "CoinInsightSP04"),
        .testTarget(name: "CoinInsightSP04Tests", dependencies: ["CoinInsightSP04"]),
    ],
    swiftLanguageModes: [.v6]
)
