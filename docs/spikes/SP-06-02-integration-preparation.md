# SP-06-02 — Integration preparation

**SP-06 is REVIEWED WITH CONDITIONS, pending integration.** RV02 accepted the reconstructed candidate with conditions. Architecture feasibility is **FEASIBLE WITH CONDITIONS**. The current direct keyless production route remains **BLOCKED**. The verified baseline is `f0fa47612a0bce74651a4f69d51396dc764b9069`.

## Evidence and provenance

| File | Role |
| --- | --- |
| [SP-06 report](SP-06-01-provider-access-feasibility.md) | Reconstructed from the January 1 session’s file writes and edits. The dated observations describe that experiment. Original raw responses, headers, worktree and candidate hashes remain unavailable. This integration adds an RV02 clarification note. |
| [RV01](SP-06-01-RV01-independent-provider-access-review.md) | Exact retained independent report. Its SHA-256 is `88de20b4a4dc58a3571b8078baebf866fe7683f185c37d2f136b4a4dd85bccc0`. |
| [REC01](SP-06-01-REC01-candidate-recovery.md) | Historical recovery report for the six-file reconstruction. Its inventory and pending-review wording describe that handoff. |
| [RV02](SP-06-01-RV02-reconstructed-candidate-review.md) | Independent acceptance with conditions. The archived report’s prose and fingerprints are retained. Relative links were adapted for its repository location. The reviewed REC01 patch has SHA-256 `733203ed3f54f618b85e9737041ada0112bbf86e695d8c66c2ab0beb989cc2b1`. |
| [RV01 observations](evidence/sp-06/rv01-observations.json) | Unchanged sanitized January 2 evidence. RV02 matched the six HTTPS projections to surviving files. The WSS fields were transcribed from RV01, including the timeout waiting for close. |
| [SHA-256 manifest](evidence/sp-06/SHA256SUMS) | Fingerprints the retained evidence and this record. The reviewed REC01 roadmap fingerprint is historical. The mutable roadmap sits outside the evidence manifest. |
| `docs/spikes/SP-06-02-integration-preparation.md` | This integration record and RV02 finding dispositions. |
| [Roadmap](../roadmap.md#sp-06--provider-access) | Records SP-06 review status and SP-05 reconciliation. The future backend direction is a separate Owner roadmap change. |

AD-01 prohibits embedded production secrets. The original symbol collision and forming bar were observed through live public GETs, with no deliberate provider failures. The January 1 two-file and REC01 six-file inventories are historical. The current candidate comprises the eight paths above. The SP-05 manifest and obligations are preserved. [AD-01](../../ARCHITECTURE.md#supplementary-ad-0106-decisions) · [SP-05 review](SP-05-independent-review.md#remaining-production-evidence)

## Verified scope and remaining decisions

Sort by `market_cap_rank`. Use a reviewed, versioned asset-ID mapping independent of ticker symbols, and verify current Spot USDT instrument eligibility separately. The one-vantage probes establish sample wire behavior. Provider documentation records tier capabilities and limits. Neither establishes worldwide availability, production permission, complete identity mapping or WebSocket lifecycle proof.

CoinGecko keyless access is unsuitable for production polling. M05 live integration depends on an Owner-approved supported access design and credential boundary. App Store release remains blocked pending documented provider display and offline retention rights and verified Owner-selected launch territories. The optional future backend direction adds no verified evidence to SP-06 and chooses no access design.

PR #18 already integrated SP-05 **DONE WITH CONDITIONS**. The count stays **5/6 integrated** before SP-06 merges. M01 stays **IN PROGRESS**, M02 stays **NOT STARTED**, and TG-05 stays **OPEN**.

**ED-03 — CI NOT REQUIRED.** This draft covers documentation and evidence only. DOD-01–04 and DOD-12–15 apply to scope, architecture consistency, provenance and integrity. DOD-05–09 and DOD-11 are N/A because no executable behavior changed. DOD-10 is satisfied for evidence handling, with production licensing and privacy open. DOD-16 is satisfied for the reviewed technical findings by RV02 and its recorded clarifications. The Owner’s future roadmap direction has no technical validation claim. DOD-17 retains the independent review exercise. [Workflow and DoD](../ai-workflow.md#definition-of-done--dod-0117)
