import CIApplicationServices
import ComposableArchitecture
import CIDomain

public struct MarketClient: Sendable {
    public var refresh: @Sendable (AssetID) async throws -> Quote
    public init(refresh: @escaping @Sendable (AssetID) async throws -> Quote) { self.refresh = refresh }
}

private enum MarketClientKey: DependencyKey {
    static let liveValue = MarketClient { asset in Quote(asset: asset, text: "Synthetic quote") }
    static let testValue = MarketClient { _ in throw MarketError.unavailable }
}

public enum MarketError: Error, Sendable { case unavailable }

public extension DependencyValues {
    var marketClient: MarketClient {
        get { self[MarketClientKey.self] }
        set { self[MarketClientKey.self] = newValue }
    }
}

@Reducer
public struct MarketsFeature {
    public init() {}

    @ObservableState
    public struct State: Equatable {
        public var quote: Quote?
        public init() {}
    }

    public enum Action: Equatable {
        case refresh(AssetID)
        case loaded(Quote)
    }

    @Dependency(MarketClientKey.self) var client

    public var body: some Reducer<State, Action> {
        Reduce { state, action in
            switch action {
            case let .refresh(asset):
                return .run { [client] send in
                    let quote = try await client.refresh(asset)
                    await send(.loaded(quote))
                }
            case let .loaded(quote):
                state.quote = quote
                return .none
            }
        }
    }
}
