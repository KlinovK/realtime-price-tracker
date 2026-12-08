@testable import CoinInsightSP03
import Foundation
import SwiftData
import XCTest

final class AtomicStoreTests: XCTestCase {
    @MainActor func testCommittedMutationsAndReopen() throws {
        let directory = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: directory) }
        let url = directory.appendingPathComponent("sp03.sqlite")
        let container = try makeFileContainer(at: url)
        let store = AtomicStore(container: container)
        let initial = try store.mutate(.create("unrelated", 7))
        XCTAssertEqual(initial, CommittedState(holdings: ["unrelated": 7], snapshots: [.init(mutation: "create", asset: "unrelated", unitsAfter: 7)]))
        let created = try store.mutate(.create("bitcoin", 2))
        XCTAssertEqual(created.holdings, ["unrelated": 7, "bitcoin": 2])
        XCTAssertTrue(created.snapshots.contains(.init(mutation: "create", asset: "bitcoin", unitsAfter: 2)))
        let updated = try store.mutate(.update("bitcoin", 5))
        XCTAssertEqual(updated.holdings["bitcoin"], 5)
        XCTAssertTrue(updated.snapshots.contains(.init(mutation: "update", asset: "bitcoin", unitsAfter: 5)))
        let removed = try store.mutate(.remove("bitcoin"))
        XCTAssertEqual(removed.holdings, ["unrelated": 7])
        XCTAssertEqual(removed.snapshots.count, 4)
        XCTAssertTrue(removed.snapshots.contains(.init(mutation: "remove", asset: "bitcoin", unitsAfter: 0)))
        XCTAssertEqual(try AtomicStore(container: container).read(), removed)
        XCTAssertEqual(try AtomicStore(container: makeFileContainer(at: url)).read(), removed)
    }

    @MainActor func testRollbackAndRetry() throws {
        let directory = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: directory) }
        let url = directory.appendingPathComponent("sp03.sqlite")
        let container = try makeFileContainer(at: url)
        let store = AtomicStore(container: container)
        try store.mutate(.create("unrelated", 7))
        try store.mutate(.create("bitcoin", 2))
        let baseline = try store.read()
        for failure in [InjectedFailure.afterHolding, .afterSnapshot] {
            var published = false
            XCTAssertThrowsError(try store.mutate(.update("bitcoin", 5), failure: failure, afterCommit: { published = true })) {
                XCTAssertEqual($0 as? StoreError, .injected(failure))
            }
            XCTAssertFalse(published)
            XCTAssertEqual(try AtomicStore(container: container).read(), baseline)
            XCTAssertEqual(try AtomicStore(container: makeFileContainer(at: url)).read(), baseline)
        }
        let retry = try store.mutate(.update("bitcoin", 5))
        XCTAssertEqual(retry.holdings, ["unrelated": 7, "bitcoin": 5])
        XCTAssertEqual(retry.snapshots.count, baseline.snapshots.count + 1)
        XCTAssertEqual(try AtomicStore(container: makeFileContainer(at: url)).read(), retry)
    }

    @MainActor func testCancellationBoundary() async throws {
        let directory = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: directory) }
        let url = directory.appendingPathComponent("sp03.sqlite")
        let container = try makeFileContainer(at: url)
        let store = AtomicStore(container: container)
        let baseline = try store.mutate(.create("unrelated", 7))
        let before = Task { @MainActor in
            withUnsafeCurrentTask { $0?.cancel() }
            return try store.mutate(.create("bitcoin", 2))
        }
        do {
            _ = try await before.value
            XCTFail("Cancelled operation returned success")
        } catch is CancellationError {
            XCTAssertEqual(try AtomicStore(container: makeFileContainer(at: url)).read(), baseline)
        }
        let atCommit = Task { @MainActor in
            try store.mutate(.create("bitcoin", 2), beforeCommit: {
                withUnsafeCurrentTask { $0?.cancel() }
            })
        }
        do {
            _ = try await atCommit.value
            XCTFail("Pre-commit cancellation returned success")
        } catch is CancellationError {
            XCTAssertEqual(try AtomicStore(container: makeFileContainer(at: url)).read(), baseline)
        }
        let after = Task { @MainActor in
            try store.mutate(.create("bitcoin", 2), afterCommit: {
                withUnsafeCurrentTask { $0?.cancel() }
            })
        }
        let committed = try await after.value
        XCTAssertEqual(committed.holdings["bitcoin"], 2)
        XCTAssertEqual(try AtomicStore(container: makeFileContainer(at: url)).read(), committed)
    }

    @MainActor func testRejectsUnrelatedPendingChanges() throws {
        let directory = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: directory) }
        let url = directory.appendingPathComponent("sp03.sqlite")
        let container = try makeFileContainer(at: url)
        let context = ModelContext(container)
        context.autosaveEnabled = false
        context.insert(Holding(asset: "pending", units: 99))
        let store = AtomicStore(context: context)
        XCTAssertThrowsError(try store.mutate(.create("bitcoin", 2))) {
            XCTAssertEqual($0 as? StoreError, .pendingChanges)
        }
        XCTAssertTrue(context.hasChanges)
        XCTAssertEqual(try context.fetch(FetchDescriptor<Holding>()).map(\.asset), ["pending"])
        XCTAssertEqual(try AtomicStore(container: makeFileContainer(at: url)).read(),
                       CommittedState(holdings: [:], snapshots: []))
        context.rollback()
    }
}
