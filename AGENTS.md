# Agent instructions for CoinInsight

## Identity and context

CoinInsight is the approved target for `KlinovK/realtime-price-tracker`. P0 is a useful production-quality native iOS financial app; P1 goals are senior iOS engineering and professional AI-assisted software engineering. Foundational documentation is established; M00 is done under owner-approved ED-02, M01 is done at architecture feasibility scope under [M01-ACC01](docs/milestones/M01-ACC01.md), with all six spikes reviewed and integrated, and M02–M27 are not started. QG-01, QG-02 and QG-05 remain open. Owner-approved ED-03 governs local-first verification and checkpoint-based CI. The current app is a legacy Favorites/Top 100 tracker.

Before substantive implementation, read the relevant parts of [README](README.md), [product requirements](docs/product.md), [architecture](ARCHITECTURE.md), [roadmap](docs/roadmap.md) and [engineering workflow](docs/ai-workflow.md). Product owns behavior; architecture technical invariants; roadmap sequencing/gates; workflow process/DoD; README current setup. Report material contradictions instead of inventing a decision. Provisional numbers and mechanisms are not approved production limits.

## Mandatory engineering rules

- Work only within authorized scope. Inspect branch, status, baseline and user changes before editing; preserve the original checkout and use a worktree when needed to protect changes or isolate risky work.
- Use Decimal for financial truth, distinguish USD from USDT, never fabricate prices or treat missing values as zero. Preserve stable asset identity and explicit online eligibility for new non-USDT holdings; existing holdings remain editable offline.
- Keep SwiftData as UI-facing truth. Financial holding mutation and snapshot are atomic; publish success only after matching commit. Never automatically reset the new financial store.
- Respect Swift 6 actor ownership and cancellation. Verify concurrency and ordering deterministically, including independent mapping and quote revisions. Do not claim unrun tests passed.
- V1 AI Analysis is static offline Demo Mode; no real LLM, portfolio analysis, personalized advice or AI Chat. Keep excluded features out of scope.
- Follow applicable acceptance, architecture and [DoD](docs/ai-workflow.md#definition-of-done--dod-0117) rules. Record actual evidence, limitations, required independent review and correct workflow status.

## Local Xcode and simulator resource management

For all AI-assisted local development, testing, debugging, technical spikes and reviews, reuse the existing Xcode installation and installed simulator runtimes. Prefer the currently booted compatible simulator and use only one existing simulator destination per task, selected by explicit UDID. Run local simulator tests serially; for applicable `xcodebuild test` commands use `-parallel-testing-enabled NO` and `-maximum-concurrent-test-simulator-destinations 1`.

Without explicit owner authorization, do not download simulator runtimes, install Xcode platforms, create or clone simulator devices, update or reinstall Xcode, use multiple simulator destinations or parallel simulator testing, delete, erase or reset existing simulators, or automatically provision a missing runtime or device.

Inspect installed devices with `xcrun simctl list devices booted` and `xcrun simctl list devices available`. If none is booted, reuse one compatible installed simulator. If the canonical simulator is unavailable, report the limitation; results from another compatible installed simulator are limited verification, not canonical runtime evidence. If none is compatible, stop the affected verification and report the blocker. Avoid unnecessary boots, redundant builds and repeated tests; report the actual simulator model and runtime used.

This policy applies only to local work. Preserve the approved GitHub Actions environment and canonical CI destination, minimum iOS deployment target, compiler settings, quality gates and release verification. Additional simulator environments for future compatibility testing require explicit owner authorization. Follow [the workflow](docs/ai-workflow.md#local-xcode-verification) for operational guidance.

## Git and stop conditions

ED-01-R1 supersedes the former mandatory protection and separate routine Git-approval policy. ED-03 supersedes its automatic PR/main CI expectation and ED-02's implicit automatic CI timing; apply the [CI applicability and checkpoint policy](docs/ai-workflow.md#ed-03--local-first-verification-and-checkpoint-ci). Within an approved task, commit and push after applicable verification; low-risk work may go directly to `main`, medium-risk work uses a branch/PR when justified, and high-risk work requires independent review, a PR and successful required CI before merge or checkpoint acceptance. A compliant PR may be merged within the approved task without another routine approval. Branch protection is optional. Never force push, rewrite history, bypass failed checks or lose user changes. Destructive data work, security-policy changes, repository administration and App Store publication need explicit authorization. AI review is not human GitHub approval. Stop and report a missing authorization, baseline mismatch, material contradiction, unexpected user change, unresolved high-risk correctness defect or missing required feasibility evidence.
