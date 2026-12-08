import CIApplicationServices
import CIDomain

private struct StoredQuote: Sendable {
    let asset: AssetID
    let text: String
}

public actor InMemoryQuoteStore: QuoteStore {
    private var values: [AssetID: StoredQuote] = [:]
    public init() {}

    public func save(_ quote: Quote) {
        values[quote.asset] = StoredQuote(asset: quote.asset, text: quote.text)
    }

    public func quote(for asset: AssetID) -> Quote? {
        guard let value = values[asset] else { return nil }
        return Quote(asset: value.asset, text: value.text)
    }
}
