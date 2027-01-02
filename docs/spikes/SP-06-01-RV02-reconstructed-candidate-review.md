# SP-06-01-RV02 — Reconstructed candidate review

**Independent review verdict — ACCEPTED WITH CONDITIONS.** RV01’s candidate-integrity blocker is resolved for the REC01 reconstruction. The six-file candidate is sufficient for authorized documentation-only spike integration. Preserve the evidence provenance and carry this review and its clarifications into the integration record. The original January 1 candidate remains unavailable and has no independently verified file fingerprints.

**SP-06 feasibility — FEASIBLE WITH CONDITIONS.** The documented provider split and offline-first design are viable at contract and sample level. The proposed direct keyless production route remains **BLOCKED**. This acceptance does not start M02, close M01, pass TG-05/TG-06/QG-04, or authorize release.

## Baseline and reproduction

`git ls-remote --exit-code origin refs/heads/main` returned `f0fa47612a0bce74651a4f69d51396dc764b9069`. The durable candidate was a detached worktree at that same commit, tree `18fd1596fabe894109a5906270868517cddcfbda`. Candidate and Desktop repositories passed `git fsck --full --no-dangling`. The Desktop branch `codex/offline-first-market-data`, HEAD `83cde3b98262042b30d54628cc6ef71ba24d7f69`, cached remote ref, tracked diff SHA-256 `8988e9194e0b9eedc0239d5116bacd095bb00d4e9536b1b710012e82461251f9` and all six untracked file hashes matched the REC01 record and the end-of-review check. The durable candidate was read only. [Verified main](https://github.com/KlinovK/realtime-price-tracker/commit/f0fa47612a0bce74651a4f69d51396dc764b9069)

In `/private/tmp/coininsight-sp06-rv02.5PWMDz/repro`, I created a separate clone with `git clone --no-local --no-checkout`, checked out the verified SHA detached, then ran `git apply --check --index --whitespace=error-all` and `git apply --index --whitespace=error-all` against the supplied patch. Both passed. `git diff --cached --check` and the unstaged diff check passed. The staged inventory reproduced the candidate’s sole modified file and all five additions with identical modes and SHA-256 digests. All current SP-06 and all 13 existing SP-05 manifest entries matched. Relative file links resolved. [Current SP-06 evidence manifest and retention record](SP-06-02-integration-preparation.md)

| Candidate path | Reproduced SHA-256 |
| --- | --- |
| `docs/roadmap.md` | `352076c6c3afb58eaa26076eedfbdc0546bdb98a0c8e67e3a7c4d906a58f6a50` |
| `docs/spikes/SP-06-01-REC01-candidate-recovery.md` | `b91e22ff8f3fc7bcff287d1b2123c460456ec33a8e22fa7cd8371b9fa726f86b` |
| `docs/spikes/SP-06-01-RV01-independent-provider-access-review.md` | `88de20b4a4dc58a3571b8078baebf866fe7683f185c37d2f136b4a4dd85bccc0` |
| `docs/spikes/SP-06-01-provider-access-feasibility.md` | `1b5a9e7199166b252265a71c72b00e9c59df46dc709d3d9777aac88caffc710d` |
| `docs/spikes/evidence/sp-06/SHA256SUMS` | `dad95a1150985a00b1db06ecf63b3817eadfb6a4457f90b80eddecad2bf1412c` |
| `docs/spikes/evidence/sp-06/rv01-observations.json` | `040717c3cac6c332fafbbfeedec9ce82b9ed3441140b8eb5fce4ecece642b9d9` |

Patch SHA-256 is `733203ed3f54f618b85e9737041ada0112bbf86e695d8c66c2ab0beb989cc2b1`.

## Findings by severity

| Severity | Finding and disposition |
| --- | --- |
| P1 — Production and release only | CoinGecko’s keyless limits and published guidance leave the proposed direct-client production route unsupported. A documented paid path requires approved credentials, an access boundary and applicable rights. Binance App Store display and offline retention rights and launch-territory entitlement remain unresolved. These findings block the proposed live production route and public release. The spike record can be integrated. |
| P2 — Integration clarification | The archived January 1 text lists an embedded key among approaches that would require decisions. AD-01 explicitly prohibits embedded production secrets. Preserve the archival provenance and carry this clarification into the integration record so the sentence cannot be used to approve the M05 design. |
| P3 — Historical wording | The January 1 statement that “no deliberate failures or live requests were needed” is inaccurate about live requests. The collision and forming-bar results came from the live public GETs already shown. No deliberate provider failures were induced. The same report’s two-file inventory describes the January 1 candidate. The authoritative REC01 inventory contains six paths. Carry these clarifications with the review. |

Carry RV02’s result into the integration record and reconcile the roadmap’s current review-pending wording when explicitly authorized to prepare integration. Preserve the historical RV01 and REC01 records. At the reviewed pre-integration state, the roadmap correctly records PR #18 merged, SP-05 DONE WITH CONDITIONS, 5/6 integrated, M01 IN PROGRESS and TG-05 OPEN. The SP-05 section differs only by its status sentence. The M04 revision provenance and M04/M12/M13 publication proof remain intact, as do the other SP-05 production obligations. The M02 and M05 sections and technical gate register match the baseline. [Reviewed roadmap](../roadmap.md) · [SP-05 obligations](SP-05-independent-review.md#remaining-production-evidence)

## Provenance and acceptance

The January 1 report was reconstructed from recorded writes and edits, with historical observations identifiable by date and a recovery note. Its exact full-catalog counts, results and clean socket close remain observations reported at the time. The original candidate, raw data, headers and historical fingerprints are unavailable. A live rerun would supply a different snapshot and cannot restore those artifacts.

`cmp` confirmed the repository-relative RV01 copy matches the surviving report byte-for-byte, with the expected SHA-256 above. I independently compared the six HTTPS projections against the surviving January 2 RV01 raw files and allowlisted response headers. Every retained field matched. The WSS fields match the RV01 report, which records an opened connection, one trade event and timeout waiting for the close event. The retained JSON does not purport to be a saved raw frame or evidence of graceful socket shutdown. No provider probes were repeated. [REC01 recovery record](SP-06-01-REC01-candidate-recovery.md) · [Retained RV01 report](SP-06-01-RV01-independent-provider-access-review.md) · [RV01 observations](evidence/sp-06/rv01-observations.json)

| Canonical criterion | RV02 result |
| --- | --- |
| Official contract record | PASS for spike scope. Retained first-party endpoint, quota, authentication, terms and territory references substantiate the conditional conclusions, including F-04 commercial, redistribution and operational concerns. |
| Controlled, noncredentialed evidence | PASS at sample level. Six verified HTTPS projections and a recorded WSS event provide independent evidence for the required data shapes. The missing January 1 raw payloads are a documented limitation with no effect on spike integration. |
| V1 hypothesis | Conditional at architecture level. The proposed production path is blocked. The qualified result, dependent decision and failure handling are recorded with no production gate pass. |

Six RV01 rows demonstrated why the adapter must sort explicitly by `market_cap_rank`. Five distinct IDs returned with ticker `btc`, so mapping requires reviewed provider IDs and instrument evidence. `XMRUSDT` being Spot-allowed while in `BREAK` demonstrates the need for a separate current trading-status check. These claims are supported by the retained observations, with full mapping coverage, proof of delisting, production rate behavior, long history coverage and socket lifecycle reserved for their applicable milestones.

## Owner decisions and milestone boundaries

- **Architecture and M02.** The offline-first contract remains feasible with conditions. M02’s walking skeleton has no SP-06 entry prerequisite and can use fixtures if independently authorized under its existing criteria.
- **M05 live integration.** The Owner must choose whether to evaluate a supported CoinGecko tier and approve its credential boundary and any resulting scope change. M05 currently excludes credentials and AD-01 prohibits embedded production secrets. Approved access, provider rights, verified territory, deterministic identity fixtures and quota/cooldown evidence remain necessary for live integration and TG-06. [AD-01](../../ARCHITECTURE.md#supplementary-ad-0106-decisions) · [CoinGecko keyless guide](https://docs.coingecko.com/docs/keyless-public-api)
- **App Store.** The Owner must choose launch territories and confirm the intended display, storage and retention model to verify. Obtain documented provider entitlement covering the chosen model, including Binance display, derived output and local offline retention, and verify lawful access for the selected territories. The reviewed Binance text leaves the specific proposed app use unresolved. [Binance API Market Data Terms](https://www.binance.com/en/about-legal/terms-market-data) · [App Review Guideline 5.2.2](https://developer.apple.com/app-store/review/guidelines/#intellectual-property)

## DoD and ED-03

| DoD | RV02 result |
| --- | --- |
| 01–03 | PASS. Authorized read-only review of the complete six-file scope, with a separate reproduction checkout. |
| 04 | PASS for spike-level analysis, conditional on preserving AD-01 in the integration record. |
| 05–09 | N/A. No Swift, concurrency, executable behavior, coverage, financial implementation or required CI event. |
| 10 | PASS for evidence handling. Production licensing and privacy review remain open. |
| 11 | N/A. No application behavior changed. |
| 12 | PASS with the recorded archival wording and integration-status clarifications. |
| 13–15 | PASS. Reproduction, Desktop integrity, source tracing and limitations verified. |
| 16 | COMPLETE with conditions recorded in this review. |
| 17 | RV01 exercise retained. No new implementation in RV02. |

**ED-03 — CI NOT REQUIRED.** This is a documentation and evidence review. No provider probes, builds, XCTest, simulator, Docker, remote CI, commit, push, PR creation or merge occurred. Independent review and technical readiness for documentation-only integration confer no integration authorization. [ED-03 policy](../ai-workflow.md#ed-03--local-first-verification-and-checkpoint-ci)
