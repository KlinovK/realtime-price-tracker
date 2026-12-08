public struct AssetID: Hashable, Sendable {
    public let value: String
    public init(_ value: String) { self.value = value }
}

public struct Quote: Equatable, Sendable {
    public let asset: AssetID
    public let text: String
    public init(asset: AssetID, text: String) {
        self.asset = asset
        self.text = text
    }
}
