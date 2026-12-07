# SP-01 — Official TCA feasibility evidence

Status: **DONE** after [independent review](SP-01-independent-review.md), PR #12 integration and successful post-merge CI on 2026-12-07. Original implementation evidence recorded 2026-11-30. This is a feasibility candidate, not an approved production dependency pin or a production migration.

## Baseline and provenance

- Expected and verified remote `main`: `9a924ab84f74c1f5e0d8ae967380083c8cf64629` before SP-01 documentation changes. The original Desktop checkout and its existing changes were not touched.
- Xcode 27.2 (27B52), Apple Swift 6.4.2, iOS Simulator SDK 27.2, iPhone 18 Pro iOS 27.2 (device `FCBBE6AC-CE80-49B6-8141-4F7043477565`).
- Candidate: official `pointfreeco/swift-composable-architecture` **1.26.2**, published 2026-08-28. The official GitHub release API reports `draft=false`, `prerelease=false`; it was the latest stable release on 2026-11-30. The [tagged manifest](https://github.com/pointfreeco/swift-composable-architecture/blob/1.26.2/Package.swift) requires Swift tools 6.4, Swift language mode 6, and minimum iOS 16/macOS 13/tvOS 16/watchOS 9. It contains macro targets and transitive Point-Free/Swift packages. See the [release](https://github.com/pointfreeco/swift-composable-architecture/releases/tag/1.26.2), [official README](https://github.com/pointfreeco/swift-composable-architecture/blob/1.26.2/README.md), [TestStore guide](https://github.com/pointfreeco/swift-composable-architecture/blob/1.26.2/Sources/ComposableArchitecture/Documentation.docc/Articles/TestingTCA.md), and [1.25 migration guide](https://github.com/pointfreeco/swift-composable-architecture/blob/1.26.2/Sources/ComposableArchitecture/Documentation.docc/Articles/MigrationGuides/MigratingTo1.25.md).
- The isolated [experiment](../../experiments/sp-01-tca/Package.swift) pins the candidate exactly and declares iOS 26.2, Swift 6 mode, complete strict concurrency, and MainActor default isolation for production-like source. The app project already uses `SWIFT_DEFAULT_ACTOR_ISOLATION = MainActor`, `SWIFT_STRICT_CONCURRENCY = complete`, `SWIFT_VERSION = 6.0`, and iOS 26.2. The experiment's XCTest target has strict concurrency and Swift 6 but does not use MainActor default isolation: XCTestCase initializers are nonisolated, so its async test methods are explicitly `@MainActor`.

The isolated `Package.resolved` records these exact versions:

| Package | Version | Package | Version |
| --- | --- | --- | --- |
| combine-schedulers | 1.2.2 | swift-case-paths | 1.10.0 |
| swift-clocks | 1.1.1 | swift-collections | 1.7.6 |
| swift-composable-architecture | 1.26.2 | swift-concurrency-extras | 1.4.3 |
| swift-custom-dump | 1.7.3 | swift-dependencies | 1.17.2 |
| swift-identified-collections | 1.1.1 | swift-issue-reporting | 2.1.2 |
| swift-navigation | 2.11.2 | swift-perception | 2.0.12 |
| swift-sharing | 2.10.1 | swift-syntax | 604.0.0 |

## Prototype and verification

The experiment is a standalone Swift package outside the production Xcode project. `QuoteFeature` owns observable loading, quote, error, and generation state. `QuoteClient` is a `Sendable` async function dependency supplied through TCA Dependencies; its live fixture is synthetic and has no network access. Tests override it with immediate success, controlled failure, and an actor-gated delayed response. A cancellable `.run` effect uses one explicit cancellation ID. A monotonically increasing generation rejects stale responses even when cancellation races with completion. `QuoteAppFeature` scopes the child reducer, routes actions, observes accepted quote state, and routes an explicit child stop. SwiftUI `QuoteAppView` scopes a `StoreOf<QuoteFeature>` for `QuoteView`.

Commands run from the standalone package directory:

```sh
swift package resolve
swift package dump-package
swift build
swift test
xcodebuild build -scheme CoinInsightSP01 -destination 'platform=iOS Simulator,id=FCBBE6AC-CE80-49B6-8141-4F7043477565' -onlyUsePackageVersionsFromResolvedFile -skipMacroValidation CODE_SIGNING_ALLOWED=NO -quiet
xcodebuild test -scheme CoinInsightSP01 -destination 'platform=iOS Simulator,id=FCBBE6AC-CE80-49B6-8141-4F7043477565' -onlyUsePackageVersionsFromResolvedFile -skipMacroValidation CODE_SIGNING_ALLOWED=NO -quiet
```

For reproducible Xcode output, supply fresh paths under `/private/tmp` with `-derivedDataPath` and, for tests, `-resultBundlePath`. The first Xcode iOS build stopped at the macro trust prompt because the copied package location changed the stored macro fingerprint. `-skipMacroValidation` was used only for this reviewed, exact-version, official package in the isolated experiment. It does not suppress Swift compiler diagnostics. The subsequent iOS build succeeded. The iOS simulator test result bundle reported **6 passed, 0 failed, 0 skipped, 0 runtime warnings** on iPhone 18 Pro / iOS 27.2. The retained package was also resolved and tested from its repository location: **6 macOS TestStore tests passed, 0 failed**. iOS 26.2 is a configured deployment target; execution on an iOS 26.2 runtime was not claimed.

The repository-pinned SwiftLint 0.65.1 and SwiftFormat 0.64.7 archives were downloaded into `/private/tmp`, SHA-256 checked against `scripts/swift-quality.sh`, and run on both prototype Swift files with the repository configurations. SwiftLint found 0 violations; SwiftFormat found 0 files requiring formatting. `git diff --check` is part of final branch verification.

## Concurrency findings and limits

- Swift 6.4 rejected `@Dependency(\.quoteClient)` because the synthesized `KeyPath<DependencyValues, QuoteClient>` did not satisfy this release's `Sendable` key-path initializer. The documented `@Dependency(QuoteClientKey.self)` initializer compiled without a suppression. This is an API/diagnostic interaction, not evidence that TCA cannot compile under Swift 6.
- MainActor default isolation made the nested cancellation ID's synthesized `Hashable` conformance actor isolated. Declaring that stateless ID `nonisolated` made `Hashable & Sendable` valid without weakening the source target's isolation.
- MainActor default isolation on the XCTest target conflicted with XCTestCase's nonisolated initializers. Explicit MainActor test methods preserve actor correctness.
- The `QuoteGate` actor makes request A/B ordering deterministic. Cancellation and generation checking are independent protections. The parent test verifies explicit child stop routing and canceled effects. Automatic cancellation on optional child removal or navigation dismissal remains untested and must be proved in production integration if used.
- This verifies the representative package and SwiftUI view compile, reducer behavior, and simulator TestStore execution. It does not verify the full app's dependency graph, UI interaction, production migration, CI, older-runtime execution, or actual market data behavior.

## Acceptance and gate assessment

Acceptance items 1–14 and 17–20 are met for the isolated scope: official stable provenance; canonical Swift/iOS compatibility; preserved strictness; observable state, reducer, Store view, dependency injection, async effects, cancellation, generation guard, parent-child composition, deterministic tests; no production source/dependency/CI change, no SP-02 or M02 work. Item 15 is met by the standalone source package, resolved lock, commands, and this evidence. Item 16 is addressed by the recommendation below. The caveats above apply to simulator execution and macro trust.

**Recommendation:** Adopt TCA 1.26.2 as the *tested feasibility candidate*, subject to owner selection of the production pin and M02 integration proof. The reducer, dependency and TestStore APIs fit the proposed incremental architecture, and the exact package compiled and tested with the canonical toolchain. The transitive graph, macros, actor-isolation details, and migration from the custom Store require deliberate integration. Do not choose a different release without a new compatibility reason and test. Do not migrate the app during SP-01.

**TG-01 remains OPEN.** SP-01 supplies representative compile/test evidence. The gate additionally requires the selected pinned production version, full affected-target build, reducer tests in CI, and version-lock evidence at M02/CP-01. SP-01 does not close QG-01, QG-02, QG-05, or CP-01.

Keep `experiments/sp-01-tca` only through the TCA production selection and M02 integration decision; then remove it or archive the evidence if redundant. Its `Package.resolved` is independent of the production app's lock.

## Engineering learning review

1. **State and reducer modeling.** In [`QuoteFeature.State`](../../experiments/sp-01-tca/Sources/CoinInsightSP01/QuoteFeature.swift), `@ObservableState` exposes loading and quote state; `QuoteFeature.body` alone mutates it:
   ```swift
   @ObservableState
   public struct State: Equatable {
       public var isLoading = false
       public var quote: String?
   ```
   CoinInsight needs this boundary to keep market UI state coherent while SwiftData remains UI-facing truth. Exercise: trace `.load` then `.response` and list each state mutation.
2. **Dependencies and TestStore.** In [`QuoteFeature.quoteClient`](../../experiments/sp-01-tca/Sources/CoinInsightSP01/QuoteFeature.swift), the actual dependency declaration is:
   ```swift
   @Dependency(QuoteClientKey.self) var quoteClient
   ```
   [`testFailureAndRetry`](../../experiments/sp-01-tca/Tests/CoinInsightSP01Tests/QuoteFeatureTests.swift) overrides it with an actor-gated closure. CoinInsight can test provider failure without network or a service locator. Exercise: identify which test assertion would fail if retry did not clear the error.
3. **Effect lifecycle and ordering.** In [`QuoteFeature.body`](../../experiments/sp-01-tca/Sources/CoinInsightSP01/QuoteFeature.swift), the effect has explicit cancellation identity:
   ```swift
   .cancellable(id: CancelID.load, cancelInFlight: true)
   ```
   The separate response guard is:
   ```swift
   guard generation == state.generation else { return .none }
   ```
   CoinInsight must separate resource cancellation from quote ordering correctness. Exercise: follow `testSupersededRequestAndObsoleteResult` when A finishes after B and explain why B remains visible.
