import ComposableArchitecture
import CIDomain

@Reducer
public struct AssetDetailsFeature {
    public init() {}

    @ObservableState
    public struct State: Equatable {
        public var selected: AssetID?
        public init() {}
    }
    public enum Action: Equatable { case select(AssetID) }
    public var body: some Reducer<State, Action> {
        Reduce { state, action in
            if case let .select(asset) = action { state.selected = asset }
            return .none
        }
    }
}
