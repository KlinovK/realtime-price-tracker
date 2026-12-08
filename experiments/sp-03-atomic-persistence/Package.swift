// swift-tools-version: 6.4
import PackageDescription

let package = Package(
    name: "CoinInsightSP03",
    platforms: [.iOS("26.2"), .macOS("14.0")],
    products: [.library(name: "CoinInsightSP03", targets: ["CoinInsightSP03"])],
    targets: [
        .target(name: "CoinInsightSP03"),
        .testTarget(name: "CoinInsightSP03Tests", dependencies: ["CoinInsightSP03"]),
    ],
    swiftLanguageModes: [.v6]
)
