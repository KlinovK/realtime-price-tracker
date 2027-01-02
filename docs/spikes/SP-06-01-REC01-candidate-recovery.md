# SP-06-01-REC01 — Candidate and evidence recovery

**Recovery classification — RECONSTRUCTED CANDIDATE. Verdict — READY FOR INDEPENDENT REVIEW.** The original worktree is unavailable. The original file-writing commands and edits survive in the session record, but no original candidate file digest or complete durable patch could be located. This candidate includes the reconstructed report, an updated roadmap and retained review evidence. It requires a fresh review of its files and diff. RV01’s original candidate-integrity verdict remains historically accurate.

## Baseline and scope

Remote `refs/heads/main` returned `f0fa47612a0bce74651a4f69d51396dc764b9069` on January 2, 2027. The durable detached worktree starts at that SHA and tree `18fd1596fabe894109a5906270868517cddcfbda`, using a separate clone copied from RV01’s verified baseline. Both the reference clone and the Desktop repository passed `git fsck --full --no-dangling`. The candidate lives under the durable `sp06-rec01-worktree` directory in the task’s artifact root, with Git metadata in the sibling `sp06-rec01-baseline` clone. [PR #18 merge](https://github.com/KlinovK/realtime-price-tracker/commit/f0fa47612a0bce74651a4f69d51396dc764b9069)

The Desktop checkout stayed on `codex/offline-first-market-data` at `83cde3b98262042b30d54628cc6ef71ba24d7f69`, with cached `origin/main` `ab8eb4d0994d4b19ac2fbc7cb20a618dab8edc33`. Its status, tracked diff SHA-256 `8988e9194e0b9eedc0239d5116bacd095bb00d4e9536b1b710012e82461251f9` and all six untracked file hashes matched before and after. The isolated candidate contains documentation and evidence only.

## Evidence provenance and limits

| Item | Recovery result |
| --- | --- |
| Original spike report and roadmap edits | Reconstructed by extracting the initial report write and applying its recorded text substitutions, and by applying the recorded SP-05 roadmap substitutions to verified main. The reconstruction was parsed as data from the exact session’s recorded tool calls. The earlier success output and rendered diff corroborate the edits, without an original digest to confirm the final bytes. The recovered report carries a provenance note. |
| Original probe evidence | The recovered report retains the six request commands, UTC observations, selected response facts, WebSocket script and result, and official sources recorded on January 1. The original response files, header files, independent original-file fingerprints and complete patch are missing. No historical raw data or fingerprints were recreated. |
| Independent report | Copied byte-for-byte from the retained RV01 artifact. Both copies have SHA-256 `88de20b4a4dc58a3571b8078baebf866fe7683f185c37d2f136b4a4dd85bccc0`. Its recorded limitations apply to that earlier review. |
| Independent public observations | Projected selected fields from the surviving January 2 HTTPS payloads and allowlisted response headers. The WebSocket event and timeout were transcribed from the retained RV01 report. The resulting evidence contains no complete raw provider responses. It is reproducible from the cited original RV01 commands, with results expected to change over time. |

[Reconstructed SP-06 report](SP-06-01-provider-access-feasibility.md) · [Retained RV01 report and official references](SP-06-01-RV01-independent-provider-access-review.md) · [Sanitized RV01 observations](evidence/sp-06/rv01-observations.json)

## Recorded independent dispositions

- **Market ranking.** Sort explicitly by `market_cap_rank`. RV01 received ranks 1–100 with six rows out of position. Cover array order and missing, duplicate or out-of-range rank in deterministic M05 fixtures.
- **Identity.** Duplicate `btc` display symbols mapped to distinct CoinGecko IDs in the observed lookup. Use a reviewed, versioned ID-to-instrument mapping and independently verify the exact Binance Spot USDT instrument and trading state. An inactive state or failed verification gives no new-holding eligibility. Existing committed holdings remain protected.
- **Feasibility and sequencing.** Technical architecture is **FEASIBLE WITH CONDITIONS**. Committed M02 entry criteria name TG-01 feasibility and SP-02. SP-06 is not an M02 prerequisite, and this work did not start M02. M05 live access requires an approved production design, applicable rights and territory verification. The current direct keyless production route is blocked. No public App Store release is cleared pending provider licensing, offline storage and display rights, and an Owner-approved territory assessment.
- **Roadmap.** PR #18 is merged. SP-05 is **DONE WITH CONDITIONS**, five of six spikes are integrated, M01 remains **IN PROGRESS**, and TG-05 remains **OPEN**. M04 revision provenance and M04/M12/M13 publication evidence remain due with the other existing SP-05 obligations. SP-06 evidence is recorded as **IN PROGRESS**, pending review of this candidate. Canonical hypothesis, acceptance and failure handling are preserved. [Roadmap](../roadmap.md#sp-06--provider-access) · [SP-05 obligations](SP-05-independent-review.md#remaining-production-evidence)

## Candidate inventory and verification

| File | Change |
| --- | --- |
| `docs/roadmap.md` | Modified. Reconciliation for SP-05 and review status for SP-06. |
| `docs/spikes/SP-06-01-provider-access-feasibility.md` | Added. Original report content reconstructed from recorded writes, with provenance note. |
| `docs/spikes/SP-06-01-RV01-independent-provider-access-review.md` | Added. Exact retained independent report. |
| `docs/spikes/SP-06-01-REC01-candidate-recovery.md` | Added. Recovery record and review handoff. |
| `docs/spikes/evidence/sp-06/rv01-observations.json` | Added. Sanitized durable review evidence. |
| `docs/spikes/evidence/sp-06/SHA256SUMS` | Added. Repository-relative checksums of the five other candidate files. The complete external patch also contains the manifest itself. |

The complete patch is `SP-06-01-REC01-candidate.patch` in the durable artifact root next to the worktree. `git apply --check --cached` against a temporary index seeded with verified main checked applicability. Applying to that scratch index and comparing each candidate blob checked that the patch accounts for the complete candidate. The normal index stayed unchanged. Run `shasum -a 256 -c docs/spikes/evidence/sp-06/SHA256SUMS` and `shasum -a 256 -c docs/spikes/evidence/sp-05/SHA256SUMS` from the worktree. The review should verify the patch and all evidence, confirm original versus independent observation labels, and assess the revised roadmap disposition. TG-06 and QG-04 retain their own production checks. [Candidate checksum manifest](evidence/sp-06/SHA256SUMS)

| DoD | Recovery result |
| --- | --- |
| DOD-01–03 | PASS for this recovery. Authorized reconstruction, traced evidence, and six scoped file changes. |
| DOD-04 | PASS for documentation scope. Existing identity, persistence, offline and commit contracts are preserved. |
| DOD-05–09 | N/A. No Swift, concurrency, executable behavior, coverage, financial implementation or required CI event changed. |
| DOD-10 | PASS for evidence handling. Only selected public fields are retained. Production licensing and privacy obligations are OPEN. |
| DOD-11 | N/A. No application behavior changed. |
| DOD-12–15 | PASS. Reconciled roadmap, patch and checksums verified, and unavailable historical artifacts disclosed. |
| DOD-16 | PENDING on this reconstructed candidate. RV01 evidence does not confer approval of the new files. |
| DOD-17 | Review exercise retained in RV01. No significant implementation in REC01. |

**ED-03 — CI NOT REQUIRED.** This is documentation and evidence recovery. No provider probes, builds, tests, simulators, Docker, remote CI or Git integration were performed. M01 stays in progress. [Committed ED-03 policy](../ai-workflow.md#ed-03--local-first-verification-and-checkpoint-ci)
