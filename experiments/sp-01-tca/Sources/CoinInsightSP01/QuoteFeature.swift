import ComposableArchitecture
import SwiftUI

public enum QuoteFailure: Error, Equatable, Sendable {
    case unavailable
}

public nonisolated struct QuoteClient: Sendable {
    public var load: @Sendable () async throws -> String

    public init(load: @escaping @Sendable () async throws -> String) {
        self.load = load
    }
}

nonisolated enum QuoteClientKey: DependencyKey {
    static let liveValue = QuoteClient { "BTCUSDT 42000" } // Synthetic fixture; no network.
    static let testValue = QuoteClient { throw QuoteFailure.unavailable }
}

public extension DependencyValues {
    var quoteClient: QuoteClient {
        get { self[QuoteClientKey.self] }
        set { self[QuoteClientKey.self] = newValue }
    }
}

@Reducer
public struct QuoteFeature {
    @ObservableState
    public struct State: Equatable {
        public var isLoading = false
        public var quote: String?
        public var error: String?
        public var generation = 0

        public init() {}
    }

    public enum Action: Equatable {
        case load
        case retry
        case stop
        case response(Int, Result<String, QuoteFailure>)
    }

    @Dependency(QuoteClientKey.self) var quoteClient
    private nonisolated enum CancelID { case load }

    public var body: some Reducer<State, Action> {
        Reduce { state, action in
            switch action {
            case .load, .retry:
                state.generation += 1
                let generation = state.generation
                state.isLoading = true
                state.error = nil
                return .run { [quoteClient] send in
                    do {
                        let quote = try await quoteClient.load()
                        await send(.response(generation, .success(quote)))
                    } catch is CancellationError {
                        // Cancellation is a lifecycle event, not a quote error.
                    } catch {
                        await send(.response(generation, .failure(.unavailable)))
                    }
                }
                .cancellable(id: CancelID.load, cancelInFlight: true)

            case .stop:
                state.generation += 1
                state.isLoading = false
                return .cancel(id: CancelID.load)

            case let .response(generation, result):
                guard generation == state.generation else { return .none }
                state.isLoading = false
                switch result {
                case let .success(quote): state.quote = quote
                case .failure: state.error = "Quote unavailable"
                }
                return .none
            }
        }
    }
}

@Reducer
public struct QuoteAppFeature {
    @ObservableState
    public struct State: Equatable {
        public var quote = QuoteFeature.State()
        public var lastAccepted: String?

        public init() {}
    }

    public enum Action: Equatable {
        case quote(QuoteFeature.Action)
    }

    public var body: some Reducer<State, Action> {
        Scope(\.quote, action: \.quote) { QuoteFeature() }
        Reduce { state, action in
            if case .quote(.response) = action {
                state.lastAccepted = state.quote.quote
            }
            return .none
        }
    }
}

public struct QuoteAppView: View {
    public let store: StoreOf<QuoteAppFeature>

    public init(store: StoreOf<QuoteAppFeature>) { self.store = store }

    public var body: some View {
        VStack {
            QuoteView(store: store.scope(\.quote, action: \.quote))
            Text(store.lastAccepted ?? "No accepted quote")
        }
    }
}

public struct QuoteView: View {
    public let store: StoreOf<QuoteFeature>

    public init(store: StoreOf<QuoteFeature>) { self.store = store }

    public var body: some View {
        VStack {
            Text(store.quote ?? "No quote")
            if store.isLoading { ProgressView() }
            if let error = store.error { Text(error) }
            Button("Load") { store.send(.load) }
            Button("Retry") { store.send(.retry) }
            Button("Stop") { store.send(.stop) }
        }
    }
}
