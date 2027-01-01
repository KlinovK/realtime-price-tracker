# SP-05 — Independent actor-isolation review

**SP-05-01-RV01 — ACCEPTED WITH CONDITIONS.** This record preserves the accepted review findings and supporting artifacts from the independent technical review on January 1, 2027. The reviewed baseline was `4ccdc89deb5594ef3678d1d1440a16894d5e7a73`. The prototype is high risk because it tests financial consistency and concurrency. The experimental package remains byte-for-byte identical to the reviewed candidate. [Implementation report](SP-05-01-actor-isolation-feasibility.md)

## Independent results

- The independent macOS XCTest run on a copy of the reviewed package produced **5 passed, 0 failed, 0 skipped**. It covered a mixed read across actor suspension, obsolete holding and quote results, a valid publication, a missing quote, and cancellation at publication. The run used Xcode 27.2 (27B52) and Swift 6.4.2 in Swift 6 mode. [XCTest excerpt](evidence/sp-05/independent-xctest.log)
- Removing only the synchronous publication revision guard caused **2 tests to produce 4 expected assertion failures**. Both obsolete candidates returned `.published`. One overwrote the prior publication and the other filled an empty publication. [Mutation patch](evidence/sp-05/revision-guard.patch) · [Mutation XCTest excerpt](evidence/sp-05/independent-mutation-xctest.log)
- SwiftLint 0.65.1 and SwiftFormat 0.64.7 reported zero findings across the manifest, source, and tests. The archives matched the SHA-256 values pinned in the repository quality script. [Independent quality output](evidence/sp-05/independent-quality.log)

## Accepted findings and disposition

| Priority | Finding | Disposition |
| --- | --- | --- |
| P2 | Revision equality assumes common provenance. Two store instances can issue the same numeric revision. | Open for M04. Define revision ownership, lifetime, and provenance across store replacement and recovery. Prove that a result from a prior or different store cannot publish on a coincidentally equal revision. |
| P3 | The checkpoint bounds arrival waiting. A checkpoint failure or a child that fails to complete can still leave a later task join unbounded. | Accepted prototype limitation. Before reusing the helper for broader race testing, bound failure cleanup and child completion, ensure waiting work can terminate, and test the failure path. The reviewed tests and helper are retained as submitted. |
| P3 | Evidence initially depended on temporary files. | Resolved in SP-05-02. Both runs, both mutation results, both quality outputs, the shared exact mutation patch, and the reviewed candidate fingerprints have repository-relative references and SHA-256 checksums. |

## Remaining production evidence

- **M04:** Prove one coherent read of committed holdings and accepted prices with the selected SwiftData context, query, and actor boundary under deterministic concurrent writes. Define revision provenance as above and demonstrate invalidation across replacement and recovery. Retain the file-backed atomic holding/snapshot transaction, actual save-failure and recovery tests, committed-data preservation, cancellation boundaries, and exact Decimal round trips required by SP-03/SP-04 and M04.
- **M12/M13:** Demonstrate current-result acceptance and obsolete-result rejection at the actual reducer or UI publication boundary, including the downstream suspension between validation and delivery, holdings and quote changes, cancellation or supersession, and time-driven freshness. Preserve the SwiftData source-of-truth and commit-before-success invariants. Test relevant context, actor, and query changes under TG-05.

**TG-05 remains OPEN.** M01 remains IN PROGRESS. Revision granularity, production ownership, persistence topology, and publication architecture remain pending design and verification. [Roadmap](../roadmap.md#sp-05--actor-isolation)

## SP-05-02 evidence retention

The candidate matched the complete independent post-review fingerprint before preparation, and the independent pre- and post-review fingerprints matched. The Desktop checkout also matched its review fingerprint. The three reviewed Swift files were separately compared with the independent XCTest copy. The retained fingerprint record includes repository-relative paths, file modes, SHA-256 digests, and the baseline commit and tree. The implementation report digest in that record describes its pre-preparation form. Its current digest is in the manifest. [Reviewed fingerprint record](evidence/sp-05/reviewed-fingerprints.json)

The XCTest excerpts retain the case and assertion output. The mutation diagnostic paths were rewritten to repository-relative test paths. Build traces and local tool paths were omitted. The quality outputs retain the lint and formatting results. The mutation patch is byte-identical across the two runs. [Evidence and reviewed-source checksums](evidence/sp-05/SHA256SUMS)

From the repository root, run `shasum -a 256 -c docs/spikes/evidence/sp-05/SHA256SUMS` to verify the retained artifacts, reports, and reviewed Swift files. [Implementation XCTest](evidence/sp-05/implementation-xctest.log) · [Implementation mutation XCTest](evidence/sp-05/implementation-mutation-xctest.log) · [Implementation quality output](evidence/sp-05/implementation-quality.log)

**ED-03 — CI NOT REQUIRED.** This preparation covers an isolated, previously verified nonproduction experiment and documentation. No new builds or test runs were required. Applicable milestone and checkpoint CI remains due under ED-03. [ED-03 policy](../ai-workflow.md#ed-03--local-first-verification-and-checkpoint-ci)

### SP-05-02 Definition of Done

| Requirement | Preparation result |
| --- | --- |
| DOD-01–03 | PASS. Authorized preparation scope, complete evidence and status deliverables, and a diff limited to the experiment, roadmap, and spike reports and evidence. |
| DOD-04–07 | PASS for preparation. The reviewed Swift bytes and architecture boundary match. Focused lint, format, checksums, and patch checks pass. The independent Swift 6 XCTest and mutation results remain applicable. ED-03 classifies this scope CI NOT REQUIRED. |
| DOD-08 | N/A. No active coverage threshold applies to this standalone probe. |
| DOD-09 | PASS for the reviewed scope. The exact Decimal fixture assertions still apply to the byte-identical package. Production financial evidence remains due. |
| DOD-10 | PASS for evidence handling. Retained excerpts contain synthetic data and repository-relative paths. |
| DOD-11 | N/A for the app. No app behavior changed. The retained prototype mutation verifies regression detection. |
| DOD-12–15 | PASS. Roadmap, links, source and evidence integrity, and remaining obligations were checked. |
| DOD-16 | ACCEPTED WITH CONDITIONS for the spike. SP-05-01-RV01 findings are preserved above. |
| DOD-17 | Retained from SP-05-01. Preparation adds no implementation. [Engineering Learning Review](SP-05-01-actor-isolation-feasibility.md#engineering-learning-review) |
