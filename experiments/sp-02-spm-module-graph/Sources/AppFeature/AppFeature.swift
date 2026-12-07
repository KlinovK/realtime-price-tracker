import AIAnalysisFeature
import CIApplicationServices
import AssetDetailsFeature
import ComposableArchitecture
import DesignSystem
import CIDomain
import MarketsFeature
import Networking
import Persistence
import PortfolioFeature
import SwiftUI

@Reducer
public struct AppFeature {
    public init() {}

    @ObservableState
    public struct State: Equatable {
        public var markets = MarketsFeature.State()
        public var details = AssetDetailsFeature.State()
        public var portfolio = PortfolioFeature.State()
        public var analysis = AIAnalysisFeature.State()
        public init() {}
    }
    public enum Action: Equatable {
        case markets(MarketsFeature.Action)
        case details(AssetDetailsFeature.Action)
        case portfolio(PortfolioFeature.Action)
        case analysis(AIAnalysisFeature.Action)
    }
    public var body: some Reducer<State, Action> {
        Scope(\.markets, action: \.markets) { MarketsFeature() }
        Scope(\.details, action: \.details) { AssetDetailsFeature() }
        Scope(\.portfolio, action: \.portfolio) { PortfolioFeature() }
        Scope(\.analysis, action: \.analysis) { AIAnalysisFeature() }
    }
}

public enum DemoComposition {
    @MainActor public static func makeStore() -> StoreOf<AppFeature> {
        let gateway = QuoteGateway(provider: SyntheticQuoteProvider(), store: InMemoryQuoteStore())
        return Store(initialState: AppFeature.State()) { AppFeature() } withDependencies: {
            $0.marketClient = MarketClient { asset in try await gateway.refresh(asset) }
        }
    }
}

public struct DemoAppView: View {
    public let store: StoreOf<AppFeature>
    public init(store: StoreOf<AppFeature>) { self.store = store }
    public var body: some View { DemoLabel("SP-02 composition") }
}
