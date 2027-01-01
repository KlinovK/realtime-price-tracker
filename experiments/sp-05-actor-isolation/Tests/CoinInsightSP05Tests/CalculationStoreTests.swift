import Foundation
import XCTest
@testable import CoinInsightSP05

nonisolated final class CalculationStoreTests: XCTestCase {
    func testSplitReadCanMixRevisionsInsideOneActor() async {
        let store = CalculationStore(quantities: [.bitcoin: 2], pricesInUSDT: [.bitcoin: 10])
        let checkpoint = Checkpoint()
        let before = await store.snapshot()
        let reader = Task { await store.splitRead(at: checkpoint) }

        await checkpoint.waitForArrival()
        await store.commit(quantities: [.bitcoin: 3], pricesInUSDT: [.bitcoin: 20])
        let after = await store.snapshot()
        checkpoint.release()
        let mixed = await reader.value

        XCTAssertEqual(before, InputSnapshot(revision: 0, quantities: [.bitcoin: 2], pricesInUSDT: [.bitcoin: 10]))
        XCTAssertEqual(after, InputSnapshot(revision: 1, quantities: [.bitcoin: 3], pricesInUSDT: [.bitcoin: 20]))
        XCTAssertEqual(mixed, InputSnapshot(revision: 1, quantities: [.bitcoin: 2], pricesInUSDT: [.bitcoin: 20]))
        XCTAssertEqual(Valuation.calculate(from: before).valuesInUSDT, [.bitcoin: 20])
        XCTAssertEqual(Valuation.calculate(from: after).valuesInUSDT, [.bitcoin: 60])
        XCTAssertEqual(Valuation.calculate(from: mixed).valuesInUSDT, [.bitcoin: 40])
    }

    func testHoldingCommitRejectsOldSnapshotAndAllowsFreshRetry() async {
        let store = CalculationStore(quantities: [.bitcoin: 1], pricesInUSDT: [.bitcoin: 10])
        let initial = Valuation.calculate(from: await store.snapshot())
        let initialPublication = await store.publish(initial)
        XCTAssertEqual(initialPublication, .published)
        await store.commit(quantities: [.bitcoin: 2], pricesInUSDT: [.bitcoin: 10])

        let checkpoint = Checkpoint()
        let calculation = Task {
            let input = await store.snapshot()
            await checkpoint.pause()
            let result = Valuation.calculate(from: input)
            return (result, await store.publish(result))
        }
        await checkpoint.waitForArrival()
        await store.commit(quantities: [.bitcoin: 3], pricesInUSDT: [.bitcoin: 10])
        checkpoint.release()
        let (oldResult, rejected) = await calculation.value
        let lastAfterRejection = await store.lastPublished

        XCTAssertEqual(oldResult, Valuation(revision: 1, valuesInUSDT: [.bitcoin: 20], missingPrices: []))
        XCTAssertEqual(rejected, .obsolete(calculated: 1, current: 2))
        XCTAssertEqual(lastAfterRejection, initial)

        let fresh = Valuation.calculate(from: await store.snapshot())
        let accepted = await store.publish(fresh)
        let lastAfterRetry = await store.lastPublished
        XCTAssertEqual(fresh, Valuation(revision: 2, valuesInUSDT: [.bitcoin: 30], missingPrices: []))
        XCTAssertEqual(accepted, .published)
        XCTAssertEqual(lastAfterRetry, fresh)
    }

    func testQuoteCommitsRejectCompletedResultEvenWhenPriceReturnsToOriginal() async {
        let store = CalculationStore(quantities: [.bitcoin: 2], pricesInUSDT: [.bitcoin: 10])
        let checkpoint = Checkpoint()
        let calculation = Task {
            let result = Valuation.calculate(from: await store.snapshot())
            await checkpoint.pause()
            return (result, await store.publish(result))
        }

        await checkpoint.waitForArrival()
        await store.commit(quantities: [.bitcoin: 2], pricesInUSDT: [.bitcoin: 20])
        let intermediate = await store.snapshot()
        await store.commit(quantities: [.bitcoin: 2], pricesInUSDT: [.bitcoin: 10])
        let current = await store.snapshot()
        checkpoint.release()
        let (oldResult, rejected) = await calculation.value
        let lastAfterRejection = await store.lastPublished

        XCTAssertEqual(intermediate.revision, 1)
        XCTAssertEqual(intermediate.pricesInUSDT, [.bitcoin: 20])
        XCTAssertEqual(current.revision, 2)
        XCTAssertEqual(oldResult.valuesInUSDT, [.bitcoin: 20])
        XCTAssertEqual(oldResult.valuesInUSDT, Valuation.calculate(from: current).valuesInUSDT)
        XCTAssertEqual(rejected, .obsolete(calculated: 0, current: 2))
        XCTAssertNil(lastAfterRejection)
    }

    func testSameRevisionPublishesAcrossSuspensionWithMissingPriceExplicit() async {
        let store = CalculationStore(
            quantities: [.bitcoin: Decimal(5) / 4, .ethereum: 1],
            pricesInUSDT: [.bitcoin: 10]
        )
        let checkpoint = Checkpoint()
        let calculation = Task {
            let result = Valuation.calculate(from: await store.snapshot())
            await checkpoint.pause()
            return await store.publish(result)
        }

        await checkpoint.waitForArrival()
        let concurrentRead = await store.snapshot()
        let beforePublication = await store.lastPublished
        checkpoint.release()
        let accepted = await calculation.value
        let lastPublished = await store.lastPublished

        XCTAssertEqual(concurrentRead.revision, 0)
        XCTAssertNil(beforePublication)
        XCTAssertEqual(accepted, .published)
        XCTAssertEqual(
            lastPublished,
            Valuation(revision: 0, valuesInUSDT: [.bitcoin: Decimal(25) / 2], missingPrices: [.ethereum])
        )
    }

    func testCancelledCalculationDoesNotPublishEvenAtCurrentRevision() async {
        let store = CalculationStore(quantities: [.bitcoin: 2], pricesInUSDT: [.bitcoin: 10])
        let checkpoint = Checkpoint()
        let calculation = Task {
            let result = Valuation.calculate(from: await store.snapshot())
            await checkpoint.pause()
            return await store.publish(result)
        }

        await checkpoint.waitForArrival()
        calculation.cancel()
        checkpoint.release()
        let rejected = await calculation.value
        let lastPublished = await store.lastPublished

        XCTAssertEqual(rejected, .cancelled)
        XCTAssertNil(lastPublished)
    }
}

private extension CalculationStore {
    // Deliberately flawed control. Both reads are isolated to the same actor.
    func splitRead(at checkpoint: Checkpoint) async -> InputSnapshot {
        let quantities = snapshot().quantities
        await checkpoint.pause()
        let later = snapshot()
        return InputSnapshot(revision: later.revision, quantities: quantities, pricesInUSDT: later.pricesInUSDT)
    }
}

private nonisolated struct Checkpoint: Sendable {
    private let arrived = XCTestExpectation(description: "Task reached its suspension checkpoint")
    private let stream: AsyncStream<Void>
    private let continuation: AsyncStream<Void>.Continuation

    init() {
        (stream, continuation) = AsyncStream.makeStream(bufferingPolicy: .bufferingNewest(1))
    }

    func pause() async {
        arrived.fulfill()
        var iterator = stream.makeAsyncIterator()
        _ = await iterator.next()
    }

    func waitForArrival() async {
        let arrival = await XCTWaiter.fulfillment(of: [arrived], timeout: 5)
        XCTAssertEqual(arrival, .completed)
    }

    func release() {
        continuation.yield(())
        continuation.finish()
    }
}
