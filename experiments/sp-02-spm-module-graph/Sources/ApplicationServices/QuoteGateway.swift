import CIDomain

public protocol QuoteProvider: Sendable {
    func fetch(_ asset: AssetID) async throws -> Quote
}

public protocol QuoteStore: Sendable {
    func save(_ quote: Quote) async
    func quote(for asset: AssetID) async -> Quote?
}

public struct QuoteGateway: Sendable {
    private let provider: any QuoteProvider
    private let store: any QuoteStore

    public init(provider: any QuoteProvider, store: any QuoteStore) {
        self.provider = provider
        self.store = store
    }

    public func refresh(_ asset: AssetID) async throws -> Quote {
        let quote = try await provider.fetch(asset)
        await store.save(quote)
        return quote
    }
}
