import AppFeature
import CIApplicationServices
import ComposableArchitecture
import CIDomain
import MarketsFeature
import Networking
import Persistence
import PortfolioFeature
import XCTest

final class ModuleGraphTests: XCTestCase {
    @MainActor func testMarketFeatureDependencyOverride() async {
        let asset = AssetID("bitcoin")
        let quote = Quote(asset: asset, text: "42")
        let store = TestStore(initialState: MarketsFeature.State()) { MarketsFeature() } withDependencies: {
            $0.marketClient = MarketClient { _ in quote }
        }
        await store.send(.refresh(asset))
        await store.receive(.loaded(quote)) { $0.quote = quote }
    }

    @MainActor func testParentChildComposition() async {
        let asset = AssetID("bitcoin")
        let store = TestStore(initialState: AppFeature.State()) { AppFeature() }
        await store.send(.portfolio(.select(asset))) { $0.portfolio.selected = asset }
        await store.send(.details(.select(asset))) { $0.details.selected = asset }
        await store.send(.analysis(.showDemo)) { $0.analysis.isVisible = true }
    }

    func testConstructorInjectedInfrastructure() async throws {
        let asset = AssetID("bitcoin")
        let stored = InMemoryQuoteStore()
        let gateway = QuoteGateway(provider: SyntheticQuoteProvider(), store: stored)
        let result = try await gateway.refresh(asset)
        XCTAssertEqual(result, Quote(asset: asset, text: "Synthetic quote"))
        let saved = await stored.quote(for: asset)
        XCTAssertEqual(saved, result)
    }
}
