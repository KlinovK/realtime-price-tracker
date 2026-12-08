import CIApplicationServices
import CIDomain

private struct ProviderDTO: Sendable {
    let symbol: String
    let display: String
}

public struct SyntheticQuoteProvider: QuoteProvider {
    public init() {}

    public func fetch(_ asset: AssetID) async throws -> Quote {
        let dto = ProviderDTO(symbol: asset.value, display: "Synthetic quote")
        return Quote(asset: AssetID(dto.symbol), text: dto.display)
    }
}
