import Foundation

nonisolated enum AssetID: Hashable, Sendable {
    case bitcoin
    case ethereum
}

nonisolated struct InputSnapshot: Equatable, Sendable {
    let revision: UInt64
    let quantities: [AssetID: Decimal]
    let pricesInUSDT: [AssetID: Decimal]
}

nonisolated struct Valuation: Equatable, Sendable {
    let revision: UInt64
    let valuesInUSDT: [AssetID: Decimal]
    let missingPrices: Set<AssetID>

    static func calculate(from input: InputSnapshot) -> Valuation {
        var valuesInUSDT: [AssetID: Decimal] = [:]
        var missingPrices: Set<AssetID> = []
        for (asset, quantity) in input.quantities {
            guard let price = input.pricesInUSDT[asset] else {
                missingPrices.insert(asset)
                continue
            }
            // The probe uses small, exact Decimal vectors from trusted fixtures.
            valuesInUSDT[asset] = quantity * price
        }
        return Valuation(revision: input.revision, valuesInUSDT: valuesInUSDT, missingPrices: missingPrices)
    }
}

nonisolated enum Publication: Equatable, Sendable {
    case published
    case obsolete(calculated: UInt64, current: UInt64)
    case cancelled
}

actor CalculationStore {
    private var current: InputSnapshot
    private(set) var lastPublished: Valuation?

    init(quantities: [AssetID: Decimal], pricesInUSDT: [AssetID: Decimal]) {
        current = InputSnapshot(revision: 0, quantities: quantities, pricesInUSDT: pricesInUSDT)
    }

    // Models a successful commit to the in-memory fixture.
    func commit(quantities: [AssetID: Decimal], pricesInUSDT: [AssetID: Decimal]) {
        current = InputSnapshot(
            revision: current.revision + 1,
            quantities: quantities,
            pricesInUSDT: pricesInUSDT
        )
    }

    func snapshot() -> InputSnapshot {
        current
    }

    func publish(_ result: Valuation) -> Publication {
        guard !Task.isCancelled else { return .cancelled }
        guard result.revision == current.revision else {
            return .obsolete(calculated: result.revision, current: current.revision)
        }
        lastPublished = result
        return .published
    }
}
