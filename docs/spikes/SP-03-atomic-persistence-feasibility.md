# SP-03 — Atomic persistence feasibility

Status: **DONE WITH CONDITIONS after separate review, PR #14 integration and successful post-merge CI**. Risk: **high** under ED-01-R1 because persistence atomicity and data integrity are high-risk behaviors, despite the task's initial medium label. Baseline: `origin/main` `f115f66523f2b125c83ff0ead42ac8275b3db042` on 2026-12-08. The [experiment](../../experiments/sp-03-atomic-persistence/Package.swift) is outside the production Xcode project. It uses no third-party dependency and does not change application storage.

## Hypothesis and boundary

A single SwiftData `ModelContext` can commit one synthetic `Holding` create, update or removal with its corresponding `PortfolioSnapshot` insertion, or leave both uncommitted after a controlled pre-commit failure. The [boundary](../../experiments/sp-03-atomic-persistence/Sources/CoinInsightSP03/AtomicStore.swift) owns a context on `MainActor`, disables autosave, rejects unexpected pending changes at entry, and uses synchronous `ModelContext.transaction(block:)` as its sole save mechanism. It checks cancellation before entry and immediately before the closure returns. There is no `await` or network call within it. A pre-commit failure rolls back pending changes and publishes no success. The immutable Sendable `CommittedState` is prepared within the closure, then returned only after the transaction completes successfully; no fallible operation follows commit. Test hooks permit deterministic cancellation at either checkpoint.

The file-backed configuration uses a fresh UUID-named temporary directory, explicit SQLite URL, and CloudKit disabled. Each test deletes only its own temporary directory. Reopening the URL with a new `ModelContainer` verifies disk state; a new context verifies committed state separately from the writer's in-memory state. The synthetic integer units and snapshot fields demonstrate atomic structure only. Decimal representation, real snapshot quality, schema/versioning and migration remain SP-04/M04 decisions.

These are observed prototype results, not a general SwiftData guarantee for all failures or storage topologies. The tested failures are injected application failures after Holding mutation and after all mutations immediately before transaction completion. The experiment does **not** induce an actual SQLite/SwiftData save failure; that case is **NOT VERIFIED**. M04 must exercise a safe deterministic save-failure mechanism against a disposable file-backed store, verify reopen/recovery and committed-data preservation, and validate the chosen production transaction boundary.

### F1 correction and commit point

The independent review found that the first implementation called `context.save()` inside `context.transaction`. Apple's [transaction documentation](https://developer.apple.com/documentation/swiftdata/modelcontext/transaction(block:)) says pending changes are written when the closure finishes. The nested explicit save committed earlier: a disposable file-backed reproduction saved Holding and Snapshot records, then threw inside the closure; `rollback()` ran and the operation reported failure, but both records remained after reopening. [Apple documents rollback](https://developer.apple.com/documentation/swiftdata/modelcontext/rollback()) as discarding pending changes and restoring changed models to their most recent committed state; it cannot undo that earlier save.

The correction removes the inner save. The observable commit boundary is successful completion of `ModelContext.transaction`; SwiftData's internal storage steps are not asserted. A clean `ModelContext` is required at entry so the transaction cannot commit or discard unrelated pending changes. The test injects an unrelated pending Holding and verifies a typed `pendingChanges` rejection, preservation in the writer context, and absence from the reopened store. The late `afterSnapshot` injection now occurs after result preparation and cancellation check, immediately before closure return. A disposable copied-package regression reintroduced the premature save at that point: `testRollbackAndRetry` exited 1 with three committed-state assertion failures, including the reopened store and an extra snapshot; the fixture was removed. This demonstrates that the corrected test detects the reviewed defect.

## Verification

- Xcode 27.2 (27B52), Apple Swift 6.4.2; manifest uses Swift tools 6.4, Swift 6 language mode, iOS 26.2 minimum and macOS 14 minimum. Swift 6 actor and Sendable checking compiled without diagnostics.
- `swift test --scratch-path /private/tmp/sp03-f1-build-20261208`: 4/4 XCTest tests passed on macOS. Tests assert actual Holding and Snapshot values for create/update/remove; fresh context and reopened-store equality; two distinct injected failure reasons, no publication, unchanged unrelated records, and retry without extra records; cancellation before entry, at the pre-commit checkpoint, and after transaction completion; clean-context entry rejection.
- `xcodebuild test -scheme CoinInsightSP03 -destination 'platform=iOS Simulator,id=FCBBE6AC-CE80-49B6-8141-4F7043477565' -derivedDataPath /private/tmp/sp03-f1-ios-derived-20261208 -resultBundlePath /private/tmp/sp03-f1-ios-final-20261208.xcresult -parallel-testing-enabled NO -maximum-concurrent-test-simulator-destinations 1 CODE_SIGNING_ALLOWED=NO -quiet`: passed on final source. Result bundle: 4 passed, 0 failed, 0 skipped, 0 runtime warnings on installed iPhone 18 Pro / iOS 27.2. No additional runtime or device was installed or created.
- `bash verify_quality.sh`: checksum/version verified SwiftLint 0.65.1 and SwiftFormat 0.64.7; 0/2 lint violations and 0/2 formatting changes.
- `git diff --check`: required before commit. No production app source, dependency or CI configuration was changed.

## Acceptance assessment

| Criterion | Result | Evidence or limit |
| --- | --- | --- |
| AC-01 isolated prototype | PASS | Separate package outside app project. |
| AC-02 canonical toolchain | PASS | Xcode 27.2 / Swift 6.4.2; macOS and iOS compilation. |
| AC-03 Swift 6 strict concurrency | PASS | Swift 6 mode, MainActor context ownership, Sendable value result. |
| AC-04 file-backed SwiftData | PASS | Temporary SQLite URL and reopened container assertions. |
| AC-05 create + snapshot | PASS | Both values committed and reopened. |
| AC-06 update + snapshot | PASS | Updated units and matching snapshot committed. |
| AC-07 remove + snapshot | PASS | Holding absent and removal snapshot present after reopen. |
| AC-08 failure after Holding mutation | PASS | Injected error, rollback, fresh/reopened baseline unchanged. |
| AC-09 failure after Snapshot insertion | PASS | Injected error immediately before transaction completion, rollback, fresh/reopened baseline unchanged; premature-save regression fails. |
| AC-10 actual save failure | NOT VERIFIED | No safe deterministic framework save failure was induced; M04 must test it. This limits the verdict to conditional feasibility. |
| AC-11 cancellation before commit | PASS | Cancelled task rejected before transaction and at pre-commit checkpoint; reopened baseline unchanged. |
| AC-12 cancellation after commit | PASS | Cancellation hook after transaction completion; committed result and reopened data retained. |
| AC-13 reopened consistency | PASS | Independent container reads match committed/rolled-back values. |
| AC-14 retry and recovery | PASS | Retry after both controlled failures commits one update snapshot and no duplicate Holding. |
| AC-15 commit-before-publication | PASS | Failure hook never called; immutable result returned after transaction completion. |
| AC-16 deterministic failures | PASS | Explicit enum injection and expected error checks; no timing sleeps. |
| AC-17 production unchanged | PASS | Experiment and documentation only. |
| AC-18 reproducible evidence | PASS | Commands, temporary store path policy, result bundle and test assertions recorded. |

## F1 correction acceptance

| Criterion | Result | Evidence |
| --- | --- | --- |
| FIX-01 single commit mechanism | PASS | Only transaction completion saves; no nested `save()`. |
| FIX-02 context entry invariant | PASS | Exclusive context field and `hasChanges` rejection; pending-change test. |
| FIX-03 atomic CRUD | PASS | Create/update/remove values and snapshots reopened together. |
| FIX-04 failure after Holding | PASS | Typed error; fresh and reopened baseline unchanged. |
| FIX-05 failure after all mutations | PASS | Late pre-commit injection; premature-save fixture proves detection. |
| FIX-06 fresh context | PASS | New `AtomicStore` context assertions after failures. |
| FIX-07 reopened store | PASS | New container at same temporary URL after failures and success. |
| FIX-08 pre-commit cancellation | PASS | Actual task cancellation at entry and final checkpoint; no commit. |
| FIX-09 post-commit cancellation | PASS | Cancelled task returns committed result; reopened data remains. |
| FIX-10 no post-commit failure | PASS | No throwing or cancellation check after transaction returns. |
| FIX-11 retry | PASS | One update snapshot after verified non-commit; no duplicate Holding. |
| FIX-12 corrected evidence | PASS | Historical defect and corrected Apple-documented boundary recorded. |
| FIX-13 macOS/iOS | PASS | 4/4 tests on both platforms with canonical toolchain. |
| FIX-14 production unchanged | PASS | Isolated prototype and evidence only. |

## Remaining production work and Engineering Learning Review

TG-03 remains OPEN and M04 remains unstarted. M04 must prove actual save-failure handling, file-backed legacy/schema transition and recovery, production Decimal round trips, cancellation and ownership in its chosen actor, and full Holding/Snapshot quality semantics. The prototype does not establish exactly-once persistence or general retry idempotency.

1. **Transaction and publication are distinct.** `AtomicStore.mutate` prepares a value inside the closure and returns it only after `transaction` completes. An inner `save()` would create a premature commit. Exercise: trace every statement between result preparation and transaction return in `AtomicStore.swift`.
2. **Rollback needs a fresh observer.** `testRollbackAndRetry` checks a new context and reopens the SQLite URL after each injected failure; the writer's object graph alone would not prove disk rollback. Exercise: identify the two independent reads after each failure.
3. **Cancellation is not database rollback.** `testCancellationBoundary` rejects cancellation before entry and at the pre-commit checkpoint, then cancels after commit and confirms the record remains. Exercise: identify which cancellation timings the synchronous test cannot force.
