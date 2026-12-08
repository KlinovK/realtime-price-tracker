import Foundation
import SwiftData

@Model
public final class Holding {
    public var asset: String
    public var units: Int

    public init(asset: String, units: Int) {
        self.asset = asset
        self.units = units
    }
}

@Model
public final class PortfolioSnapshot {
    public var mutation: String
    public var asset: String
    public var unitsAfter: Int

    public init(mutation: String, asset: String, unitsAfter: Int) {
        self.mutation = mutation
        self.asset = asset
        self.unitsAfter = unitsAfter
    }
}

public struct CommittedState: Equatable, Sendable {
    public let holdings: [String: Int]
    public let snapshots: [SnapshotValue]

    public init(holdings: [String: Int], snapshots: [SnapshotValue]) {
        self.holdings = holdings
        self.snapshots = snapshots
    }
}

public struct SnapshotValue: Equatable, Sendable {
    public let mutation: String
    public let asset: String
    public let unitsAfter: Int

    public init(mutation: String, asset: String, unitsAfter: Int) {
        self.mutation = mutation
        self.asset = asset
        self.unitsAfter = unitsAfter
    }
}

public enum Mutation: Sendable {
    case create(String, Int)
    case update(String, Int)
    case remove(String)
}

public enum InjectedFailure: Equatable, Sendable {
    case none
    case afterHolding
    case afterSnapshot
}

public enum StoreError: Error, Equatable {
    case injected(InjectedFailure)
    case missingHolding
    case duplicateHolding
    case pendingChanges
}

@MainActor
public final class AtomicStore {
    private let context: ModelContext

    public convenience init(container: ModelContainer) {
        self.init(context: ModelContext(container))
    }

    init(context: ModelContext) {
        self.context = context
        context.autosaveEnabled = false
    }

    public func read() throws -> CommittedState {
        let holdings = try context.fetch(FetchDescriptor<Holding>())
        let snapshots = try context.fetch(FetchDescriptor<PortfolioSnapshot>())
        return CommittedState(
            holdings: Dictionary(uniqueKeysWithValues: holdings.map { ($0.asset, $0.units) }),
            snapshots: snapshots.map { SnapshotValue(mutation: $0.mutation, asset: $0.asset, unitsAfter: $0.unitsAfter) }
                .sorted { ($0.asset, $0.mutation, $0.unitsAfter) < ($1.asset, $1.mutation, $1.unitsAfter) }
        )
    }

    @discardableResult
    public func mutate(
        _ mutation: Mutation,
        failure: InjectedFailure = .none,
        beforeCommit: () -> Void = {},
        afterCommit: () -> Void = {}
    ) throws -> CommittedState {
        guard !context.hasChanges else { throw StoreError.pendingChanges }
        try Task.checkCancellation()
        var result = try read()
        do {
            try context.transaction {
                let holdings = try context.fetch(FetchDescriptor<Holding>())
                let asset: String
                let unitsAfter: Int
                let kind: String
                switch mutation {
                case let .create(value, units):
                    guard !holdings.contains(where: { $0.asset == value }) else { throw StoreError.duplicateHolding }
                    context.insert(Holding(asset: value, units: units))
                    asset = value
                    unitsAfter = units
                    kind = "create"
                case let .update(value, units):
                    guard let holding = holdings.first(where: { $0.asset == value }) else { throw StoreError.missingHolding }
                    holding.units = units
                    asset = value
                    unitsAfter = units
                    kind = "update"
                case let .remove(value):
                    guard let holding = holdings.first(where: { $0.asset == value }) else { throw StoreError.missingHolding }
                    context.delete(holding)
                    asset = value
                    unitsAfter = 0
                    kind = "remove"
                }
                if failure == .afterHolding { throw StoreError.injected(failure) }
                context.insert(PortfolioSnapshot(mutation: kind, asset: asset, unitsAfter: unitsAfter))
                result = try read()
                beforeCommit()
                try Task.checkCancellation()
                if failure == .afterSnapshot { throw StoreError.injected(failure) }
            }
        } catch {
            context.rollback()
            throw error
        }
        afterCommit()
        return result
    }
}

public func makeFileContainer(at url: URL) throws -> ModelContainer {
    let configuration = ModelConfiguration(
        "SP03", schema: Schema([Holding.self, PortfolioSnapshot.self]),
        url: url, allowsSave: true, cloudKitDatabase: .none
    )
    return try ModelContainer(for: Holding.self, PortfolioSnapshot.self, configurations: configuration)
}
