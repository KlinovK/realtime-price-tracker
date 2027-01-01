// swift-tools-version: 6.4
import PackageDescription

let concurrencySettings: [SwiftSetting] = [
    .defaultIsolation(MainActor.self),
    .enableUpcomingFeature("MemberImportVisibility"),
    .enableUpcomingFeature("InferIsolatedConformances"),
    .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
    .treatAllWarnings(as: .error),
]

let package = Package(
    name: "CoinInsightSP05",
    platforms: [.iOS("26.2"), .macOS("14.0")],
    targets: [
        .target(name: "CoinInsightSP05", swiftSettings: concurrencySettings),
        .testTarget(
            name: "CoinInsightSP05Tests",
            dependencies: ["CoinInsightSP05"],
            swiftSettings: concurrencySettings
        ),
    ],
    swiftLanguageModes: [.v6]
)
