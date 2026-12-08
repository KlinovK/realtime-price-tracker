# SP-03 — Atomic persistence feasibility

Status: **LOCALLY VERIFIED WITH CONDITIONS; separate independent review pending**. Risk: **high** under ED-01-R1 because persistence atomicity and data integrity are high-risk behaviors, despite the task's initial medium label. Baseline: `origin/main` `f115f66523f2b125c83ff0ead42ac8275b3db042` on 2026-12-08. The [experiment](../../experiments/sp-03-atomic-persistence/Package.swift) is outside the production Xcode project. It uses no third-party dependency and does not change application storage.

## Hypothesis and boundary

A single SwiftData `ModelContext` can commit one synthetic `Holding` create, update or removal with its corresponding `PortfolioSnapshot` insertion, or leave both uncommitted after a controlled pre-save failure. The [boundary](../../experiments/sp-03-atomic-persistence/Sources/CoinInsightSP03/AtomicStore.swift) owns a context on `MainActor`, sets `autosaveEnabled = false`, and uses synchronous `ModelContext.transaction(block:)`, `save()`, and `rollback()`. It checks cancellation before entering the critical section. There is no `await` or network call within it. A failure throws, rolls back the context, and publishes no success. The immutable Sendable `CommittedState` is prepared before save, then returned only after transaction/save success; no fallible read occurs after commit. A test hook permits cancellation after commit without rewriting committed data.

The file-backed configuration uses a fresh UUID-named temporary directory, explicit SQLite URL, and CloudKit disabled. Each test deletes only its own temporary directory. Reopening the URL with a new `ModelContainer` verifies disk state; a new context verifies committed state separately from the writer's in-memory state. The synthetic integer units and snapshot fields demonstrate atomic structure only. Decimal representation, real snapshot quality, schema/versioning and migration remain SP-04/M04 decisions.

These are observed prototype results, not a general SwiftData guarantee for all failures or storage topologies. The tested failures are injected application failures after Holding mutation and after Snapshot insertion but before save. The experiment does **not** induce an actual SQLite/SwiftData save failure; that case is **NOT VERIFIED**. M04 must exercise a safe deterministic save-failure mechanism against a disposable file-backed store, verify reopen/recovery and committed-data preservation, and validate the chosen production transaction boundary.

## Verification

- Xcode 27.2 (27B52), Apple Swift 6.4.2; manifest uses Swift tools 6.4, Swift 6 language mode, iOS 26.2 minimum and macOS 14 minimum. Swift 6 actor and Sendable checking compiled without diagnostics.
- `swift test --scratch-path /private/tmp/sp03-build-20261208`: 3/3 XCTest tests passed on macOS. Tests assert actual Holding and Snapshot values for create/update/remove; fresh context and reopened-store equality; two distinct injected failure reasons, no publication, unchanged unrelated records, and successful retry without extra records; cancellation before entry and after commit.
- `xcodebuild test -scheme CoinInsightSP03 -destination 'platform=iOS Simulator,id=FCBBE6AC-CE80-49B6-8141-4F7043477565' -derivedDataPath /private/tmp/sp03-ios-derived-20261208 -resultBundlePath /private/tmp/sp03-ios-20261208.xcresult -parallel-testing-enabled NO -maximum-concurrent-test-simulator-destinations 1 CODE_SIGNING_ALLOWED=NO -quiet`: passed. Result bundle: 3 passed, 0 failed, 0 skipped, 0 runtime warnings on installed iPhone 18 Pro / iOS 27.2. No additional runtime or device was installed or created.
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
| AC-09 failure after Snapshot insertion | PASS | Injected pre-save error, rollback, fresh/reopened baseline unchanged. |
| AC-10 actual save failure | NOT VERIFIED | No safe deterministic framework save failure was induced; M04 must test it. This limits the verdict to conditional feasibility. |
| AC-11 cancellation before commit | PASS | Cancelled task rejected before transaction; reopened baseline unchanged. |
| AC-12 cancellation after commit | PASS | Cancellation hook after save; committed result and reopened data retained. |
| AC-13 reopened consistency | PASS | Independent container reads match committed/rolled-back values. |
| AC-14 retry and recovery | PASS | Retry after both controlled failures commits one update snapshot and no duplicate Holding. |
| AC-15 commit-before-publication | PASS | Failure hook never called; immutable result returned after save. |
| AC-16 deterministic failures | PASS | Explicit enum injection and expected error checks; no timing sleeps. |
| AC-17 production unchanged | PASS | Experiment and documentation only. |
| AC-18 reproducible evidence | PASS | Commands, temporary store path policy, result bundle and test assertions recorded. |

## Remaining production work and Engineering Learning Review

TG-03 remains OPEN and M04 remains unstarted. M04 must prove actual save-failure handling, file-backed legacy/schema transition and recovery, production Decimal round trips, cancellation and ownership in its chosen actor, and full Holding/Snapshot quality semantics. The prototype does not establish exactly-once persistence or general retry idempotency.

1. **Transaction and publication are distinct.** `AtomicStore.mutate` prepares a value before `save()` and returns it only after successful commit. A post-commit fallible fetch could report failure for already committed data. Exercise: trace each throwing statement after `context.save()` in `AtomicStore.swift`.
2. **Rollback needs a fresh observer.** `testRollbackAndRetry` checks a new context and reopens the SQLite URL after each injected failure; the writer's object graph alone would not prove disk rollback. Exercise: identify the two independent reads after each failure.
3. **Cancellation is not database rollback.** `testCancellationBoundary` rejects cancellation before entry, then cancels after save and confirms the record remains. Exercise: move the cancellation check into the transaction in a disposable copy and explain why it changes the boundary contract.
