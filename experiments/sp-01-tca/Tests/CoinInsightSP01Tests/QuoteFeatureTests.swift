import ComposableArchitecture
import XCTest
@testable import CoinInsightSP01

private actor QuoteGate {
    private var started = 0
    private var pending: [Int: CheckedContinuation<String, any Error>] = [:]
    private var waiters: [(Int, CheckedContinuation<Void, Never>)] = []

    func load() async throws -> String {
        started += 1
        let number = started
        let ready = waiters.filter { $0.0 <= started }
        waiters.removeAll { $0.0 <= started }
        ready.forEach { $0.1.resume() }
        return try await withCheckedThrowingContinuation { pending[number] = $0 }
    }

    func waitForStarts(_ count: Int) async {
        if started >= count { return }
        await withCheckedContinuation { waiters.append((count, $0)) }
    }

    func succeed(_ number: Int, _ value: String) {
        pending.removeValue(forKey: number)?.resume(returning: value)
    }

    func fail(_ number: Int) {
        pending.removeValue(forKey: number)?.resume(throwing: QuoteFailure.unavailable)
    }
}

final class QuoteFeatureTests: XCTestCase {
    @MainActor
    func testLoadSuccessAndDependencyOverride() async {
        let store = TestStore(initialState: QuoteFeature.State()) { QuoteFeature() } withDependencies: {
            $0.quoteClient = QuoteClient { "BTCUSDT 42000" }
        }
        await store.send(.load) {
            $0.generation = 1
            $0.isLoading = true
        }
        await store.receive(.response(1, .success("BTCUSDT 42000"))) {
            $0.isLoading = false
            $0.quote = "BTCUSDT 42000"
        }
    }

    @MainActor
    func testFailureAndRetry() async {
        let gate = QuoteGate()
        let store = TestStore(initialState: QuoteFeature.State()) { QuoteFeature() } withDependencies: {
            $0.quoteClient = QuoteClient {
                try await gate.load()
            }
        }
        await store.send(.load) {
            $0.generation = 1
            $0.isLoading = true
        }
        await gate.waitForStarts(1)
        await gate.fail(1)
        await store.receive(.response(1, .failure(.unavailable))) {
            $0.isLoading = false
            $0.error = "Quote unavailable"
        }
        await store.send(.retry) {
            $0.generation = 2
            $0.isLoading = true
            $0.error = nil
        }
        await gate.waitForStarts(2)
        await gate.succeed(2, "BTCUSDT 43000")
        await store.receive(.response(2, .success("BTCUSDT 43000"))) {
            $0.isLoading = false
            $0.quote = "BTCUSDT 43000"
        }
    }

    @MainActor
    func testSupersededRequestAndObsoleteResult() async {
        let gate = QuoteGate()
        let store = TestStore(initialState: QuoteFeature.State()) { QuoteFeature() } withDependencies: {
            $0.quoteClient = QuoteClient { try await gate.load() }
        }
        await store.send(.load) { $0.generation = 1; $0.isLoading = true }
        await gate.waitForStarts(1)
        await store.send(.load) { $0.generation = 2 }
        await gate.waitForStarts(2)
        await gate.succeed(2, "B")
        await store.receive(.response(2, .success("B"))) {
            $0.isLoading = false
            $0.quote = "B"
        }
        await gate.succeed(1, "A") // Cancellation may stop delivery; generation guard is independent.
        await store.send(.response(1, .success("A")))
        await store.finish()
    }

    @MainActor
    func testStopCancelsWithoutError() async {
        let gate = QuoteGate()
        let store = TestStore(initialState: QuoteFeature.State()) { QuoteFeature() } withDependencies: {
            $0.quoteClient = QuoteClient { try await gate.load() }
        }
        await store.send(.load) { $0.generation = 1; $0.isLoading = true }
        await gate.waitForStarts(1)
        await store.send(.stop) { $0.generation = 2; $0.isLoading = false }
        await gate.succeed(1, "late")
        await store.finish()
    }

    @MainActor
    func testParentChildRoutingAndObservation() async {
        let store = TestStore(initialState: QuoteAppFeature.State()) { QuoteAppFeature() } withDependencies: {
            $0.quoteClient = QuoteClient { "BTCUSDT 44000" }
        }
        await store.send(.quote(.load)) {
            $0.quote.generation = 1
            $0.quote.isLoading = true
        }
        await store.receive(.quote(.response(1, .success("BTCUSDT 44000")))) {
            $0.quote.isLoading = false
            $0.quote.quote = "BTCUSDT 44000"
            $0.lastAccepted = "BTCUSDT 44000"
        }
    }

    @MainActor
    func testParentRoutesChildLifecycleStop() async {
        let gate = QuoteGate()
        let store = TestStore(initialState: QuoteAppFeature.State()) { QuoteAppFeature() } withDependencies: {
            $0.quoteClient = QuoteClient { try await gate.load() }
        }
        await store.send(.quote(.load)) {
            $0.quote.generation = 1
            $0.quote.isLoading = true
        }
        await gate.waitForStarts(1)
        await store.send(.quote(.stop)) {
            $0.quote.generation = 2
            $0.quote.isLoading = false
        }
        await gate.succeed(1, "late")
        await store.finish()
    }
}
