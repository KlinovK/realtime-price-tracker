# SP-02 — SPM module graph feasibility

Status: **DONE after independent review, PR #13 integration and successful post-merge CI**. Risk: medium. Baseline: remote `main` `1395d5d1afb1d1f1addee2e9301418c641595528` on 2026-12-07. The [isolated package](../../experiments/sp-02-spm-module-graph/Package.swift) is not part of the production Xcode project. This tests the [candidate boundaries](../../ARCHITECTURE.md#target-architecture-and-sa-decisions); it does not approve their final names or edges.

## Architecture hypothesis and actual graph

The candidate boundaries compile with a pure Domain, application contracts, separate synthetic infrastructure, feature reducers, and one app composition root. `CIDomain` and `CIApplicationServices` are the experiment's namespaced Swift target names for the documented Domain and ApplicationServices boundaries. An initial build using the bare `ApplicationServices` name failed because it shadowed Apple's `ApplicationServices` framework in TCA transitive dependencies: the compiler reported that a macOS 12 dependency imported the experiment's macOS 13 module. Both Swift Build and native SwiftPM reproduced this. Namespacing resolved it; production module naming remains an M02 decision.

Arrows mean “depends on.” TCA is the exact external ComposableArchitecture product; the diagram omits test-target edges.

```mermaid
flowchart LR
  AppFeature --> MarketsFeature & AssetDetailsFeature & PortfolioFeature & AIAnalysisFeature & DesignSystem
  AppFeature --> Networking & Persistence & CIApplicationServices & CIDomain & TCA
  MarketsFeature --> CIApplicationServices & CIDomain & TCA
  AssetDetailsFeature --> CIDomain & TCA
  PortfolioFeature --> CIDomain & TCA
  AIAnalysisFeature --> TCA
  Networking --> CIApplicationServices & CIDomain
  Persistence --> CIApplicationServices & CIDomain
  CIApplicationServices --> CIDomain
```

`CIDomain` and `DesignSystem` have no package target dependency. `CIDomain` imports no framework. `AIAnalysisFeature` imports only TCA and contains static Demo Mode state; it has no financial or AI service dependency. The app root constructs `SyntheticQuoteProvider` and `InMemoryQuoteStore`, injects both into `QuoteGateway`, and supplies its refresh closure through the `MarketsFeature` TCA dependency. The provider DTO and stored record are private to their infrastructure modules; features receive only Sendable `Quote` values. No feature imports concrete infrastructure. `AppFeature` composes four feature reducers and imports DesignSystem for a compiling SwiftUI view.

The public surface is limited to cross-target values, service contracts/gateway, concrete constructors used by the app root, feature reducers/state/actions, and the demo view. Swift 6 mode enforces complete concurrency checking; `QuoteProvider`, `QuoteStore`, `QuoteGateway`, `AssetID`, `Quote`, and `MarketClient` have explicit Sendable contracts. Actor-isolated `InMemoryQuoteStore` satisfies the async store contract. The prototype uses synthetic strings and memory only; it has no network call, financial arithmetic, SwiftData model, production feature behavior, or app migration.

## Boundary enforcement and negative cases

[`verify_graph.py`](../../experiments/sp-02-spm-module-graph/verify_graph.py) reads actual `swift package dump-package` metadata and checks the candidate allowed direct edges, source imports, Domain independence, AIAnalysisFeature isolation, and cycles. It has no third-party dependency and is proposed for M02 adaptation only after the graph is approved. [`verify_negative.py`](../../experiments/sp-02-spm-module-graph/verify_negative.py) modifies only disposable copies: a MarketsFeature → Networking edge is rejected by the policy check, and a CIDomain → AppFeature cycle is rejected by SwiftPM `package describe`. The valid package remains unchanged.

The independent SP-02 review found a blocking verifier defect: mandatory checks used Python `assert`, which disappears under `-O` or `PYTHONOPTIMIZE=1`, allowing unconditional PASS messages. The focused F1 correction replaced these with explicit mutation, exit-status and expected-diagnostic checks; separate re-review verified the correction before PR #13 integration. The review finding remains historical evidence.

SwiftPM detects declared cycles and the compiler catches unresolved imports. The policy script additionally detects direct dependencies outside this candidate allowlist. It does not prove semantic API purity, DTO/model leakage through a permissible target, runtime actor correctness, or final production dependency direction; those require source/API review and M02 invalid fixtures against the approved graph. The test target can import more modules by design and is outside the production-edge allowlist.

## Verification

- Installed Xcode 27.2 (27B52), Apple Swift 6.4.2, iOS 27.2 SDK. Manifest: Swift tools 6.4, Swift language mode 6, iOS deployment target 26.2, macOS 13.0. No compiler diagnostic suppression was added.
- `DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer swift package resolve`: passed from the package directory. The isolated `Package.resolved` pins 14 packages; all local checkout revisions matched its exact recorded revisions. TCA 1.26.2 is pinned here only as the SP-01 feasibility candidate; its revision is `377da4061db10d26337a71bb279c506bb951f50f`.
- `DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer swift test --scratch-path /private/tmp/sp02-scratch-namespaced-20261207 --disable-automatic-resolution`: package compiled; 3 macOS XCTest tests passed, 0 failed. Tests cover a market feature dependency override, parent-child TCA composition, and constructor-injected provider/store behavior.
- `DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer python3 verify_graph.py`: passed. `python3 verify_negative.py`: prohibited edge and SwiftPM cycle both rejected.
- `DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer xcodebuild test -scheme CoinInsightSP02 -destination 'platform=iOS Simulator,id=FCBBE6AC-CE80-49B6-8141-4F7043477565' -onlyUsePackageVersionsFromResolvedFile -skipMacroValidation -derivedDataPath /private/tmp/sp02-ios-derived-20261207 -resultBundlePath /private/tmp/sp02-ios-20261207.xcresult -parallel-testing-enabled NO -maximum-concurrent-test-simulator-destinations 1 CODE_SIGNING_ALLOWED=NO -quiet`: 3 passed, 0 failed, 0 skipped, 0 runtime warnings on installed iPhone 18 Pro / iOS 27.2. No simulator was booted at inventory; no runtime or device was installed or created. `-skipMacroValidation` is limited to this isolated experiment because the [SP-01 review](SP-01-independent-review.md) found local Xcode macro trust failures without it. It is not a production CI bypass.
- `bash verify_quality.sh`: repository-pinned SwiftLint 0.65.1 and SwiftFormat 0.64.7 archives passed SHA-256/version checks; 0 lint violations and 0 formatting changes in 11 prototype Swift files.
- `git diff --check`: required before commit. No production application source, dependency lock, Xcode project, or CI file was edited.

### F1 negative-verifier correction evidence

On the unchanged SP-02 package graph, `python3 verify_graph.py` exited 0 with `PASS: candidate graph and source imports`. Before correction, `PYTHONOPTIMIZE=1 python3 verify_negative.py` exited 0 and printed both PASS lines even though its three `assert` checks were disabled. After correction, `python3 verify_negative.py`, `python3 -O verify_negative.py`, and `PYTHONOPTIMIZE=1 python3 verify_negative.py` each exited 0 and printed both PASS lines only after checking the actual prohibited-edge and cycle diagnostics.

Disposable copied-package regressions ran in normal and `-O` modes; every case exited 1. When a stub checker accepted the forbidden edge (exit 0), the verifier reported `FAIL: forbidden edge was not rejected for the expected reason (exit 0)`. When the cycle mutation source was absent, it reported `FAIL: cycle mutation source was not found exactly once`. When the checker failed for an unrelated reason (exit 1), it reported `FAIL: forbidden edge was not rejected for the expected reason (exit 1): unrelated checker failure`. The temporary fixture directory was removed on completion. No invalid manifest or fixture was retained in the repository.

The prior macOS 3/3 tests, iOS 3/3 tests on installed iPhone 18 Pro / iOS 27.2, locked-resolution check, and pinned lint/format evidence remain applicable because the package manifest, lock, Swift sources, tests, Xcode project and toolchain inputs did not change. No new build, simulator boot, runtime download or device creation was needed. The checker import-scan limitation and untested end-to-end composition root remain deferred to M02; TG-02 remains OPEN and CP-01 incomplete. This F1 result does not claim independent review passed.

Exact resolved versions are: combine-schedulers 1.2.2, swift-case-paths 1.10.0, swift-clocks 1.1.1, swift-collections 1.7.6, swift-composable-architecture 1.26.2, swift-concurrency-extras 1.4.3, swift-custom-dump 1.7.3, swift-dependencies 1.17.2, swift-identified-collections 1.1.1, swift-issue-reporting 2.1.2, swift-navigation 2.11.2, swift-perception 2.0.12, swift-sharing 2.10.1, and swift-syntax 604.0.0. Full revisions are recorded in the experiment lockfile.

## Acceptance assessment

| Criterion | Status | Evidence or limit |
| --- | --- | --- |
| AC-01 isolated package | PASS | Separate `experiments/sp-02-spm-module-graph` manifest; no Xcode project reference. |
| AC-02 canonical toolchain | PASS | Xcode 27.2 / Swift 6.4.2 local macOS and iOS builds. |
| AC-03 Swift 6 strict concurrency | PASS | Swift 6 mode; Sendable/actor-checked source compiled. |
| AC-04 candidate graph compiles | PASS | Ten production-like target boundaries compile; namespaced core targets. |
| AC-05 no cycles | PASS | Valid package builds; negative cycle rejected. |
| AC-06 Domain independence | PASS | CIDomain has no target dependencies or imports. |
| AC-07 infrastructure isolation | PASS | Private DTO/store types; features import contracts and Domain values. |
| AC-08 explicit injection | PASS | Gateway constructor and market dependency override tested. |
| AC-09 TCA composition | PASS | AppFeature scopes child reducers; parent action test passed. |
| AC-10 independent feature tests | PASS | MarketsFeature TestStore test passed. |
| AC-11 enforceable boundaries | CONDITIONAL | Metadata/import check works for candidate edges; final graph and semantic APIs need M02 review. |
| AC-12 negative verification | PASS | Disposable forbidden edge and cycle rejected. |
| AC-13 locked resolution | PASS | Exact TCA pin, 14 resolved revisions matched. |
| AC-14 production unchanged | PASS | Diff review limited to experiment and SP-02 status/evidence docs. |
| AC-15 reproducible evidence | PASS | Commands, lockfile, checker, negative cases and result bundle recorded. |

## Remaining M02 decisions and prerequisites

- Approve production module names and allowed edges, including whether the app target itself or AppFeature owns concrete composition. The namespacing collision rules out an unqualified `ApplicationServices` Swift module name in this toolchain/package graph; the architecture's conceptual boundary remains unchanged.
- Select and pin the production TCA release, resolve macro plugin trust without a production CI bypass, and build/test full affected targets on required runtimes. SP-02 does not close TG-01 or TG-02.
- Prove actual provider DTO, SwiftData model, actor, feature and navigation boundaries in production source. Extend the checker to the approved targets; demonstrate failing import/cycle fixtures before making it a CI gate. Validate test-only dependency isolation and resources.
- Keep TG-02, QG-01/02/05 and CP-01 OPEN. SP-03–06 and M02 were not executed.

## Engineering learning review

1. **Module names are linker/compiler names, not merely diagram labels.** The first `ApplicationServices` target collided with Apple's framework in a transitive package; the namespaced `CIApplicationServices` target in [`Package.swift`](../../experiments/sp-02-spm-module-graph/Package.swift) compiled. CoinInsight needs a reviewed naming scheme before M02 creates real targets. Exercise: inspect the manifest and identify every target that directly depends on `CIApplicationServices`.
2. **SPM edges and policy edges differ.** SwiftPM rejects the cycle in [`verify_negative.py`](../../experiments/sp-02-spm-module-graph/verify_negative.py), while [`verify_graph.py`](../../experiments/sp-02-spm-module-graph/verify_graph.py) rejects a declared MarketsFeature → Networking edge that SwiftPM would otherwise permit. Exercise: add a different forbidden edge in a disposable manifest JSON and predict which check will reject it.
3. **Constructor and feature injection meet at the composition root.** [`DemoComposition.makeStore`](../../experiments/sp-02-spm-module-graph/Sources/AppFeature/AppFeature.swift) constructs concrete infrastructure, then injects a Sendable closure into a TCA feature dependency. The [tests](../../experiments/sp-02-spm-module-graph/Tests/CoinInsightSP02Tests/ModuleGraphTests.swift) verify the two sides independently. Exercise: trace a `.refresh` action from MarketsFeature through the gateway to the stored Quote without changing the app root.
