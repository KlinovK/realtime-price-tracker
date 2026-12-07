# SP-01 — Independent technical review

Review of PR #12 at `2715b51c36f1e52461d81a58f8dc38262ae4fb68`, against `main` at `29e6d81337aa62c1560dad0b544e23c031d88167`, on 2026-12-07. This is a separate AI technical review, not human GitHub approval. Risk: medium. Result: no P0 or P1 findings; feasibility scope reviewed and merged as `1d480d26207d5c9ad78cbe0b98cfb30168b50b0a`. [Post-merge CI](https://github.com/KlinovK/realtime-price-tracker/actions/runs/47761866431) passed.

## Findings

- **P2 — Macro trust is a local reproducibility condition.** The [experiment command](SP-01-official-TCA-feasibility.md#prototype-and-verification) uses `-skipMacroValidation`. Repeating its iOS test without that flag failed before compilation because Xcode required renewed approval for `ComposableArchitectureMacros`, `CasePathsMacros`, `DependenciesMacrosPlugin`, and `PerceptionMacros`. The exact TCA 1.26.2 release is official and stable; all 14 local checkouts matched `Package.resolved`, including those four plugin packages. The flag bypasses local plugin trust validation, so the successful isolated test is not evidence that an unapproved production or CI macro build will work. At M02, establish reproducible plugin trust without a production CI bypass, review the selected macro dependency provenance, and test the full app with the approved pin.
- **P2 — The A/B test proves two protections separately.** In [the test](../../experiments/sp-01-tca/Tests/CoinInsightSP01Tests/QuoteFeatureTests.swift), B's result is accepted after A starts, then A's loader is resumed. The test manually sends `.response(1, .success("A"))` to exercise the [generation guard](../../experiments/sp-01-tca/Sources/CoinInsightSP01/QuoteFeature.swift). It does not show the canceled A effect delivering that action to the reducer. Removing the guard would fail the manual-action assertion; cancellation suppresses the effect-delivered action. Retain both protections, and add production ordering/race evidence at M02 and later quote integration where needed. Do not describe this test as proof that a canceled A effect delivered a stale action.

No P3 finding requires a change. All six tests make state or action assertions, use an actor gate rather than timing sleeps for delayed responses, resume pending continuations, override the network-free dependency, and finish outstanding effects. Parent-child scoping and explicit stop are covered. Optional-child automatic cancellation, on-screen SwiftUI interaction, iOS 26.2 runtime execution, and production integration remain unverified.

## Verification

- Xcode 27.2 (27B52), Swift 6.4.2; installed canonical iPhone 18 Pro / iOS 27.2, UDID `FCBBE6AC-CE80-49B6-8141-4F7043477565`. No simulator was booted at inventory time; one existing simulator destination was used. No runtime or device was installed or created.
- `swift package resolve`: passed; `Package.resolved` unchanged. All 14 checked-out revisions matched the lock.
- `swift test --disable-automatic-resolution`: 6 passed, 0 failed on macOS.
- `xcodebuild test` on that UDID with `-onlyUsePackageVersionsFromResolvedFile`, `-parallel-testing-enabled NO`, and `-maximum-concurrent-test-simulator-destinations 1`, without `-skipMacroValidation`: failed before compilation on the four macro trust errors above.
- The same serial iOS test with `-skipMacroValidation`: 6 passed, 0 failed, 0 skipped, 0 runtime warnings; result bundle `/private/tmp/sp01-review-skip-macro-20261207.xcresult`.
- `bash scripts/swift-quality.sh check`: pinned SwiftLint 0.65.1 and SwiftFormat 0.64.7 passed for the 66 production/test Swift files selected by the script. The experiment source was inspected; the implementation report records its separate prototype lint/format run.
- `git diff --check 9a924ab..2715b51`: passed. PR CI for reviewed head `2715b51` [passed](https://github.com/KlinovK/realtime-price-tracker/actions/runs/46372999796). Current `main` differed from the PR base only by the local simulator documentation policy; no production source, dependency, or CI change invalidated that PR CI evidence.

TCA 1.26.2 remains a feasibility candidate, not an approved production pin. TG-01, QG-01/02/05, and CP-01 remain OPEN. SP-02 and M02 were not executed.
