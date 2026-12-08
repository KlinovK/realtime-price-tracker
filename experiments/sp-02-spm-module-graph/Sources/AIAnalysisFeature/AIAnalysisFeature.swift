import ComposableArchitecture

@Reducer
public struct AIAnalysisFeature {
    public init() {}

    @ObservableState
    public struct State: Equatable {
        public var isVisible = false
        public init() {}
    }
    public enum Action: Equatable { case showDemo }
    public var body: some Reducer<State, Action> {
        Reduce { state, action in
            if case .showDemo = action { state.isVisible = true }
            return .none
        }
    }
}
