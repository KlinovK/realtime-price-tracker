# SP-05-01 — Actor isolation feasibility

**Verdict — FEASIBLE WITH CONDITIONS.** A single actor can capture a coherent Sendable input, allow calculation outside its isolation, and reject obsolete results at the same boundary that publishes valid ones. The conditions concern the production commit, input revision, and publication boundaries. **Status — REVIEWED WITH CONDITIONS, pending integration. Risk — high** because the hypothesis concerns financial data integrity and concurrency.

## Baseline and scope

- Repository `KlinovK/realtime-price-tracker`. `git ls-remote --exit-code origin refs/heads/main` returned the requested `4ccdc89deb5594ef3678d1d1440a16894d5e7a73`, the ED-03 integration merge. CI succeeded on that exact SHA. Job `163812604418` logged **77 passed, 0 failed, 0 skipped** on the canonical iOS destination. [Existing baseline CI run](https://github.com/KlinovK/realtime-price-tracker/actions/runs/52912350723)
- The candidate was prepared in a detached worktree at the verified SHA. Its initial status was clean. The original Desktop checkout and local changes were preserved.
- Reviewed the committed agent instructions, architecture, product, roadmap, workflow, and relevant SP-02–04 evidence. The brief matches [canonical SP-05](../roadmap.md#sp-05--actor-isolation). M00 is DONE, M01 is IN PROGRESS, SP-01–04 are integrated, and ED-03 applies. The experiment covers the early M01 hypothesis. M04 owns the production proof for TG-05.

## Design and changed files

| File | Purpose |
| --- | --- |
| [Package.swift](../../experiments/sp-05-actor-isolation/Package.swift) | Standalone, dependency-free SwiftPM package and XCTest target with the app’s Swift concurrency settings. |
| [CalculationStore.swift](../../experiments/sp-05-actor-isolation/Sources/CoinInsightSP05/CalculationStore.swift) | In-memory actor, immutable revisioned input, pure per-asset valuation, and publication guard. |
| [CalculationStoreTests.swift](../../experiments/sp-05-actor-isolation/Tests/CoinInsightSP05Tests/CalculationStoreTests.swift) | Controlled interleavings, including the deliberately split actor read. |
| [SP-05-01 report](SP-05-01-actor-isolation-feasibility.md) | Feasibility evidence and independent-review handoff. |

`CalculationStore` owns the current input and last accepted publication. Each simulated successful commit replaces the entire holdings/prices value and advances its revision once. The revisions belong to one store instance. A synchronous actor method returns the current value in one actor turn. Its fields are immutable dictionaries keyed by stable asset IDs, and both the snapshot and result have checked `Sendable` conformances. No DTO or model crosses the actor boundary.

The calculator derives its result solely from the captured input and carries that input’s revision forward. The sample uses small exact `Decimal` quantities and accepted positive USDT prices. A missing quote leaves that asset without a value and records its identity separately. Publication checks cancellation and revision equality, then assigns `lastPublished` in the same synchronous actor turn. The prototype’s publication event is that assignment. `lastPublished` is the record of the last accepted publication and can predate the current revision.

The tests use an XCTest arrival signal and an `AsyncStream` release. The reader or calculator signals its checkpoint, the test makes the intended actor calls, then release permits the task to continue. The five-second XCTest timeout bounds a missing arrival signal. It does not sequence the interleaving.

## Deterministic results

| XCTest scenario | Forced order and observed result |
| --- | --- |
| `testSplitReadCanMixRevisionsInsideOneActor` | Read quantity 2 at r0 → pause → commit quantity 3 and price 20 at r1 → resume and read the r1 price. The split read returned 40 USDT, a value absent from both complete snapshots. Stored r0 valued at 20 USDT and r1 at 60 USDT. |
| `testHoldingCommitRejectsOldSnapshotAndAllowsFreshRetry` | Publish r0 at 10 USDT. Capture r1 with quantity 2 → pause → commit r2 with quantity 3 → calculate from r1 and attempt publication. The 20 USDT result returned `.obsolete(calculated: 1, current: 2)`. The r0 publication survived. A fresh r2 calculation published 30 USDT. |
| `testQuoteCommitsRejectCompletedResultEvenWhenPriceReturnsToOriginal` | Calculate r0 at 20 USDT → pause → commit quote 10 → 20 → 10 at r1 and r2 → attempt publication. The value matched the current calculation. The actor returned `.obsolete(calculated: 0, current: 2)` and the publication stayed empty. |
| `testSameRevisionPublishesAcrossSuspensionWithMissingPriceExplicit` | Calculate r0 → pause → perform another read at r0 → release. The result published 12.5 USDT for Bitcoin and explicitly recorded Ethereum’s missing price. |
| `testCancelledCalculationDoesNotPublishEvenAtCurrentRevision` | Calculate r0 → pause → cancel → attempt publication. The actor returned `.cancelled` and the publication stayed empty. |

The split read is an intentional negative control confined to the test target. Its returned revision is r1, yet the quantities come from r0. A publication guard can validate provenance only if the capture was coherent in the first place.

The revision-guard mutation was a separate negative run. A Python driver copied the package to a disposable directory and removed exactly the three-line revision guard. Both focused tests built and ran. The holding case returned `.published` and replaced the valid r0 publication with r1. The quote case returned `.published` and filled the empty publication with r0. XCTest exited 1 with **2 tests, 4 expected assertion failures** across rejection decisions and stored publication state, and 0 unexpected failures. The driver checked the exit code and diagnostic markers, then removed the fixture. The review artifacts retain the [exact mutation patch](evidence/sp-05/revision-guard.patch) and [assertion log](evidence/sp-05/implementation-mutation-xctest.log).

## Verification commands and environment

Xcode **27.2 (27B52)**, Apple Swift **6.4.2**, macOS **27.2.1 (26B131)** on arm64, macOS 27.2 SDK. Swift tools 6.4 and Swift language mode 6 apply. The experiment compiles with MainActor default isolation, the Swift 6 portion of Approachable Concurrency, Member Import Visibility, and warnings as errors for package source and tests. Swift 6 enforces complete concurrency checking. The compiler trace confirms the language mode, isolation, upcoming feature flags, and warning policy. The XCTest subclass explicitly opts out of default MainActor isolation to match its inherited initializers. The manifest declares iOS 26.2 and macOS 14.

The historical test invocation used the selected Xcode 27.2 developer directory and a temporary scratch path. Run the equivalent command from the repository root.

```bash
spike_root="$(mktemp -d)"
xcrun swift test --package-path experiments/sp-05-actor-isolation \
  --scratch-path "$spike_root/build" --verbose -Xswiftc -strict-concurrency=complete \
  > "$spike_root/sp05-xctest.log" 2>&1
```

Final result **5 passed, 0 failed, 0 skipped**, exit 0. SwiftPM’s verbose log labels the manifest command trace with a warning prefix. The source and test targets built under warnings as errors. The sandboxed attempt could not write the toolchain's user module cache, so the suite used approved escalation. [Sanitized local XCTest excerpt](evidence/sp-05/implementation-xctest.log)

The negative driver invoked the following test command with `fixture` set to the temporary copy’s parent directory. From the repository root, apply the retained patch with `patch -d "$fixture/package" -p1 < docs/spikes/evidence/sp-05/revision-guard.patch` to reproduce from another fresh copy.

```bash
xcrun swift test --package-path "$fixture/package" --scratch-path "$fixture/build" \
  -Xswiftc -strict-concurrency=complete \
  --filter 'CalculationStoreTests/test(HoldingCommitRejectsOldSnapshotAndAllowsFreshRetry|QuoteCommitsRejectCompletedResultEvenWhenPriceReturnsToOriginal)'
```

Quality verification used the SHA-256- and version-verified SwiftLint 0.65.1 and SwiftFormat 0.64.7 archives pinned by the [repo quality script](../../scripts/swift-quality.sh). With the pinned tools unpacked under the scratch directory, the commands targeted all three added Swift files using the repo configs. Both passed with zero findings. [Quality log](evidence/sp-05/implementation-quality.log)

```bash
spike_package=experiments/sp-05-actor-isolation
"$spike_root/swiftlint/swiftlint" lint --config .swiftlint.yml --no-cache --strict \
  "$spike_package/Package.swift" "$spike_package/Sources" "$spike_package/Tests"
"$spike_root/swiftformat/swiftformat" \
  "$spike_package/Package.swift" "$spike_package/Sources" "$spike_package/Tests" \
  --config .swiftformat --cache ignore --lint
```

The experiment uses Foundation value types, Swift concurrency, and XCTest. The macOS host suite is sufficient for this hypothesis. The iOS simulator, app shared scheme, and physical-device tests were not run. The app target has no experiment dependency, and the 77 app tests are prior CI evidence. Tests exercise controlled interleavings rather than throughput or exhaustive scheduling.

### ED-03

**CI NOT REQUIRED** for this isolated, nonproduction spike. The local suite and guard-removal run address its acceptance criteria. The baseline CI run was inspected read-only. The independent review was accepted with conditions. M01 milestone acceptance and later applicable M04/TG-05 integrations and checkpoints retain their own CI obligations. [ED-03 policy](../ai-workflow.md#ed-03--local-first-verification-and-checkpoint-ci)

## Conditions and implications for M04 and TG-05

| Open decision or proof | Implication |
| --- | --- |
| Coherent committed input | Prove that the chosen SwiftData context and query boundary read holdings and accepted prices from one committed state. Verify this with production-shaped file-backed fixtures and deterministic writer interleavings. Preserve last committed state and suppress success on actual save failure, cancellation before commit, and recovery paths. See [SP-03](SP-03-atomic-persistence-feasibility.md). |
| Scope and lifetime of the revision | One store-local counter is a conservative prototype choice. Decide the authoritative owner, relevant input set, replacement and recovery semantics, and whether finer-grained tokens reduce unnecessary rejection without admitting mixed or obsolete inputs. Establish result provenance across store instances. Preserve independently meaningful mapping and quote-observation revisions in their provider acceptance path. |
| End-to-end publication | Place validation at the actual publication boundary or carry verifiable revision evidence through downstream effects. A split check followed by a suspended state write could reopen the race. Verify the M12/M13 reducer or UI-facing integration, freshness changes driven by time, and request supersession or cancellation at its chosen boundary. This spike checks cancellation at one synchronous point. |
| Financial contract and scale | Synthetic per-asset exact vectors and explicit missing prices cover only the tested inputs. M03/M04 retain bounds, rounding, overflow, freshness, eligibility, cost/P&L, and strict storage round-trip work. Validate memory and scheduling behavior under representative quote traffic. See [SP-04](SP-04-decimal-precision-feasibility.md). |

M04 can use the capture → calculate → validate pattern as a hypothesis for its persistence design. Final actor topology, storage schema, calculation scheduling, revision granularity, and publication ownership remain open. **TG-05 remains OPEN** with production concurrent read/write and obsolete-publication evidence due at M04/M12/M13. [TG-05 gate criteria](../roadmap.md#technical-gates-tg-0110)

## Definition of Done

| ID | Result | Evidence |
| --- | --- | --- |
| DOD-01 | PASS | Authorized detached-worktree prototype, host checks, and report. Original checkout preserved. |
| DOD-02 | PASS | Five deterministic cases cover the six experiment criteria. The fault run verifies detection, and the report records conditions and the review handoff. |
| DOD-03 | PASS | Four additions limited to the package and report. |
| DOD-04 | PASS for spike | Actor-owned mutable state, coherent immutable capture, pure calculation, and revision-guarded publication. Production proof remains assigned to M04. |
| DOD-05 | PASS | Swift 6 build under warnings as errors and checksum-verified lint and format checks. |
| DOD-06 | PASS for spike | Controlled interleavings, cancellation, stale rejections with publication state assertions, and guard-removal regression. |
| DOD-07 | PASS for spike | Five focused XCTest cases and the expected-failing mutant run. ED-03 classifies this task CI NOT REQUIRED. |
| DOD-08 | N/A | No active coverage threshold applies to this standalone probe. |
| DOD-09 | PASS for tested vectors | Exact 20/40/60, 10/20/30, and 12.5 USDT examples. Missing quote remains explicit. |
| DOD-10 | N/A | Synthetic in-memory values, with no user-data, storage, network, or release path in the experiment. |
| DOD-11 | N/A for app suite | No app caller or behavior changed. The relevant prototype regression is demonstrated by the guard-removal run. |
| DOD-12 | PASS | This report records prototype behavior and preserves the roadmap’s production and independent-review obligations. |
| DOD-13 | PASS | Detached HEAD and four new paths verified. Desktop HEAD, local main refs and porcelain status matched the preflight. |
| DOD-14 | PASS | Baseline run, source, commands, XCTest log, quality log, and mutation evidence are linked. |
| DOD-15 | PASS | Platform scope, test bounds, and open M04/TG-05 decisions documented above. |
| DOD-16 | ACCEPTED WITH CONDITIONS | SP-05-01-RV01 separately reproduced the prototype and recorded its conditions. |
| DOD-17 | PASS | Code-grounded learning review and exercise below. |

See the [independent review](SP-05-independent-review.md) for accepted findings and their disposition.

## Engineering Learning Review

**Actor reentrancy.** The negative control reads both fields through methods isolated to the same store. At the `await`, the actor can run a pending commit before the original method resumes. The method is memory-safe while the resulting pair belongs to two different committed versions.

```swift
let quantities = snapshot().quantities
await checkpoint.pause()
let later = snapshot()
return InputSnapshot(revision: later.revision, quantities: quantities, pricesInUSDT: later.pricesInUSDT)
```

**Immutable snapshots.** `snapshot()` contains no suspension. The returned structure carries the revision and both dictionaries as one value. A later commit replaces the actor’s current value, while the caller can still calculate against its earlier snapshot.

```swift
nonisolated struct InputSnapshot: Equatable, Sendable {
    let revision: UInt64
    let quantities: [AssetID: Decimal]
    let pricesInUSDT: [AssetID: Decimal]
}

func snapshot() -> InputSnapshot {
    current
}
```

**Revision validation.** The guard and state write belong to one actor turn. A quote can return to the same numeric value after two commits, as the quote test shows. The original calculation keeps its old revision.

```swift
func publish(_ result: Valuation) -> Publication {
    guard !Task.isCancelled else { return .cancelled }
    guard result.revision == current.revision else {
        return .obsolete(calculated: result.revision, current: current.revision)
    }
    lastPublished = result
    return .published
}
```

**Exercise.** In a disposable copy, model a publisher that validates the revision, awaits a delivery step, and then assigns the result. Add a checkpoint-driven XCTest that commits a quote during delivery and asserts that the obsolete result never becomes the last publication. Use the test to evaluate where the final validation belongs.
