# SP-06-01-RV01 — Independent provider access review

**Review verdict — BLOCKED on candidate integrity.** The supplied `/private/tmp/coininsight-sp06-01.dGmvbe/worktree` and adjacent research directory are absent. The prior turn contains rendered excerpts and command results, but this review could not inspect the original files, calculate candidate fingerprints or compare the complete diff. The independent technical and contract review is complete. A retained copy of the exact candidate is required before accepting those files.

**Independent SP-06 feasibility verdict — FEASIBLE WITH CONDITIONS.** The provider split and offline-first design are technically feasible at contract and sample level. CoinGecko offers an officially supported authenticated production path. The current direct keyless production strategy is **BLOCKED** pending an approved access design, documented data-use rights and approved launch territories. The release restrictions do not block the provider-independent M02 walking skeleton under the committed entry criteria. M01 remains IN PROGRESS.

## Findings by severity

| Severity | Finding | Disposition |
| --- | --- | --- |
| P1 — Review | The original artifact and evidence directory cannot be found. Rendered SP-06 material corroborates what was handed off in chat. It cannot certify candidate bytes, file modes, the full diff or the original probe payloads. | Recover the exact two files or a complete patch with their baseline, paths, modes and SHA-256 digests. Recheck the full candidate before signing off. If only a reconstruction is available, review it as a new candidate. |
| P1 — Production access | CoinGecko documents keyless access for testing and describes it as unsuitable for production workloads and scheduled polling. Its paid tiers supply a production option, with a publisher credential and additional product and operations decisions. The implementation conclusion is supported for the proposed direct keyless route. | Record the tier and credential boundary as an Owner decision under AD-01. A shared production key embedded in the app conflicts with the approved architecture. |
| P1 — Distribution | Binance's terms explicitly restrict commercial use of covered datasets and describe a narrower purpose for access. They do not clearly resolve the free App Store use case, all live endpoints or the required offline rights. CoinGecko also has plan-specific rights and cache conditions. | Treat lack of adequate permission evidence as a production and release gate. The evidence supports neither blanket permission nor a categorical ban on every free App Store app. |
| P2 — Rank ordering | The independent CoinGecko response had all ranks 1–100 but six rows differed from their array position. This does not invalidate the earlier snapshot, which reportedly arrived in rank order. | Add a deterministic rank-ordering case. Use `market_cap_rank` for ordering, and handle absent, duplicate or out-of-range rank explicitly in M05 fixtures. |
| P2 — Probe scope | One keyless network vantage reproduced the technical shapes. Full identity coverage, paid-tier quota and SLA, verified territories, long history coverage and socket lifecycle remain unverified. The review socket obtained one trade then reached its deadline waiting for close. | Treat the sample as handshake and event evidence. Keep lifecycle and operational verification at the assigned milestones. |

## Baseline and acceptance

A read-only `git ls-remote --exit-code origin refs/heads/main` returned `f0fa47612a0bce74651a4f69d51396dc764b9069` on January 2, 2027 at preparation and handoff. A separate `git clone --no-checkout --single-branch --branch main` verified the same commit, tree `18fd1596fabe894109a5906270868517cddcfbda` and a successful `git fsck --full --no-dangling`. The commit is the PR #18 merge, following the PR #17 ED-03 merge on its first-parent history. Recomputed all 13 SP-05 evidence-manifest hashes from committed blobs. All matched. [Verified commit](https://github.com/KlinovK/realtime-price-tracker/commit/f0fa47612a0bce74651a4f69d51396dc764b9069) · [PR #18](https://github.com/KlinovK/realtime-price-tracker/pull/18) · [SP-05 independent review](https://github.com/KlinovK/realtime-price-tracker/blob/f0fa47612a0bce74651a4f69d51396dc764b9069/docs/spikes/SP-05-independent-review.md)

`ls -ld` found the supplied candidate root, worktree and research paths missing. A targeted filename search across temporary files, the Desktop repository, known Codex worktrees and the review output folder found no retained candidate or raw payloads. The Desktop checkout remained on `codex/offline-first-market-data` at `83cde3b98262042b30d54628cc6ef71ba24d7f69`, with cached `origin/main` `ab8eb4d0994d4b19ac2fbc7cb20a618dab8edc33`. Its status, tracked diff SHA-256 `8988e9194e0b9eedc0239d5116bacd095bb00d4e9536b1b710012e82461251f9` and all six untracked file hashes matched the implementation handoff and matched again at review end. The Desktop repository passed `git fsck --full --no-dangling`.

Committed SP-06 wording, verified from `git show origin/main:docs/roadmap.md`.

> **Hypothesis and scope:** Keyless/approved provider contracts, rate limits, terms and territory behavior can support the V1 scope.
>
> **Measurable acceptance and required evidence:** Official contract record and controlled, noncredentialed evidence where authorized. Before M05/TG-06.
>
> **Dependent decision:** provider access and M05/TG-06/QG-04. **Status:** PLANNED; no result. **Failure handling:** mark blocked, preserve the approved scope and return the failed assumption for explicit review.

| Acceptance area | Independent result |
| --- | --- |
| Official contract record | PASS for review. Current technical contracts, plan documentation and controlling terms were independently examined. F-04 also calls for commercial, territorial, redistribution and operational checks. |
| Controlled, noncredentialed evidence | PASS at sample level. Six fresh public GETs and one WSS handshake/event support the main technical claims. The prior date's exact bytes, all-catalog counts and original close status are historical claims with no surviving artifact available here. |
| Hypothesis for approved production V1 | OPEN. Current keyless production access is blocked. A technically supported authenticated CoinGecko tier is a conditional route. Final rights, territories and an approved operational access model are still needed. |
| M05/TG-06/QG-04 | OPEN. Production proof includes verified identity fixtures, access and territory authorization, rate/cooldown and release compliance. The spike can record the failure and its implications while dependent gates remain open. |

[Committed roadmap and F-04](https://github.com/KlinovK/realtime-price-tracker/blob/f0fa47612a0bce74651a4f69d51396dc764b9069/docs/roadmap.md#sp-06--provider-access) · [Architecture and AD-01–06](https://github.com/KlinovK/realtime-price-tracker/blob/f0fa47612a0bce74651a4f69d51396dc764b9069/ARCHITECTURE.md#supplementary-ad-0106-decisions) · [Product requirements](https://github.com/KlinovK/realtime-price-tracker/blob/f0fa47612a0bce74651a4f69d51396dc764b9069/docs/product.md)

## Independent technical evidence

All HTTPS probes returned HTTP 200 on **2027-01-02**. Times for GETs are from the response `Date` header. The WSS timestamps are local UTC. The review used one vantage and public endpoints, and no credentials were supplied.

| UTC | Observation | Interpretation |
| --- | --- | --- |
| 09:16:55 | CoinGecko returned 100 rows, 100 distinct IDs, 100 distinct non-null ranks covering 1–100, and no repeat symbols in this page. Six positions diverged from rank. Positions 62/63 contained `aster-2` rank 63 and `memecore` rank 62. `bitcoin` was #1, `ethereum` #2, `tether` #3, `solana` #7 and `monero` #14. HTTP cache `HIT`, sample `last_updated` 09:15:51Z. | Sort and validate provider rank explicitly. Online request success and observation freshness are different facts. A provider ID is the stable mapping input. |
| 09:16:56 | A five-row CoinGecko `btc` lookup returned `bitcoin`, `mezo-wrapped-btc`, `near-intents-bridged-btc`, `osmosis-allbtc` and `buy-the-cat`, all with symbol `btc`. Three ranks were null. | Confirms why ticker matching is insufficient. Platform/contract, listing and other identity evidence can support explicit reviewed mappings. |
| 09:16:57 | Binance `exchangeInfo` returned `BTCUSDT`, `ETHUSDT` and `SOLUSDT` as `TRADING`, Spot allowed and quote `USDT`. `XMRUSDT` had Spot allowed and quote `USDT` but status `BREAK`. Advertised `REQUEST_WEIGHT` 6,000/min and `RAW_REQUESTS` 300,000/5 min. Header weight 20. Targeted body was 7,979 bytes. | Baseline registry covers the three positive identity mappings. The exchange response verifies instrument facts. It contains no CoinGecko ID and gives no delisting conclusion from `BREAK` alone. No complete mapping audit. |
| 09:16:58 | Binance batch price returned `BTCUSDT` `47015.50000000`, `ETHUSDT` `1526.25000000`, `SOLUSDT` `57.61000000` as strings. No per-quote exchange timestamp. | Keep positive Decimal and instrument/currency provenance. Capture receipt time separately from provider trade time. |
| 09:16:59 | BTCUSDT rolling 24-hour stats returned `lastPrice` `47015.49000000`, `priceChangePercent` `-4.990`, base volume `20379.35082000`, quote volume `974409446.16948630` and open/close ms `1798795019008`/`1798881419008`. | Stats can differ from a price request and base/quote volume units differ. |
| 09:17:00 | BTCUSDT 1h history returned two 12-field rows. Open/close ms `1798876800000`/`1798880399999`, close `46950.50000000`, and `1798880400000`/`1798883999999`, close `47015.49000000`. The second bar was still forming. | Actual historical samples can support an offline chart if licensed. Use coverage and close-time checks. The provider documents a limit of 1,000 bars/request and `5m`, `1h`, `4h`, `1d` intervals. Full range and symbol-specific availability remain to be verified. |
| 09:17:14.604–09:17:24.640 | WSS opened at 09:17:14.604 and yielded `{"e":"trade","s":"BTCUSDT","p":"47006.35000000","E":1798881435759,"T":1798881435759}` at 09:17:15.893. The one-event probe requested close, saw no close event before its 12-second deadline and exited 2. | Independent handshake and trade-frame access verified. Clean shutdown was not observed on this run. No cause, heartbeat or iOS lifecycle conclusion follows. |

The first-party Binance market-only docs explicitly say no key is needed for these routes. The REST docs specify `exchangeInfo` weight 20, batch price weight 4, 24-hour stats weight 2 for 1–20 symbols or 40 for 21–100, and klines weight 2. IP limits and 429/418 cooldown apply. Honor `Retry-After` when supplied and test shared cooldown with fixtures. The 24-hour WebSocket disconnect, ping/pong, 5 incoming messages/second, 1,024 stream cap and 300 attempts/5 min/IP are documented limits. None was load-tested. All four Binance probe responses advertised `Cache-Control: no-cache, no-store, must-revalidate`. Ordinary HTTP caching and intentional application persistence have distinct semantics. The headers give no affirmative entitlement to persist or redistribute the data. [CoinGecko markets](https://docs.coingecko.com/demo/reference/coins-markets) · [CoinGecko platform identifiers](https://docs.coingecko.com/demo/reference/coins-list) · [Binance public hosts](https://github.com/binance/binance-spot-api-docs/blob/master/faqs/market_data_only.md) · [Binance REST contracts](https://github.com/binance/binance-spot-api-docs/blob/master/rest-api.md) · [Binance WSS contracts](https://github.com/binance/binance-spot-api-docs/blob/master/web-socket-streams.md)

## Contract and access assessment

Official technical documents were refreshed on **2027-01-02 UTC** around **09:15–09:16Z**. The official legal and pricing pages were read in the browser around **09:18–09:19Z**. The assessment reads the documents at the scope stated in their text. Endpoint security and permission to publish are separate questions.

### CoinGecko

- **Keyless.** Officially documented for trying supported API endpoints without a key or account, subject to API terms and attribution. Approximately five calls/min/IP is dynamic and shared. The guide says “not suitable for production workloads, scheduled polling, or high-frequency updates.” That is operational guidance and a concrete basis for declining to rely on the current V1 keyless strategy. It is not evidence that every keyless call in a public project is legally prohibited. One 10-minute ranking call averages 0.1/min/client before bursts and shared IPs. The average proves neither capacity nor entitlement. [Keyless guide](https://docs.coingecko.com/docs/keyless-public-api) · [Limits and errors](https://docs.coingecko.com/docs/errors-and-rate-limits)
- **Demo.** Registration and `x-cg-demo-api-key` on `api.coingecko.com` are documented. Pricing showed 100/min, 10,000 credits/month, attribution and no commercial licence in the comparison. More requests than keyless improves testing capacity. The Demo plan has not been established as the V1 production plan. [Demo authentication](https://docs.coingecko.com/demo/reference/authentication) · [Pricing](https://www.coingecko.com/en/api/pricing)
- **Official production path.** The keyless guide points production users to paid plans. The comparison showed Basic, Analyst, Lite and Pro with commercial licences. Basic showed 300/min and 100,000 credits/month. Enterprise explicitly advertised a commercial redistribution licence and custom quotas. The selected tier must cover endpoint access, display, storage and actual data flows. Production API docs use `pro-api.coingecko.com`, recommend `x-cg-pro-api-key` as a header and advise storing the key behind a proxy. No tier was activated. The price grid and rate numbers are current published examples and no tier or rate budget is approved. A small credential-holding service is an architecture and operating commitment because V1 currently excludes a mandatory backend. [Pro authentication](https://docs.coingecko.com/reference/authentication) · [Pricing](https://www.coingecko.com/en/api/pricing)
- **Use rights and offline data.** The **5 September 2025** API terms tie scope to plan in §4.1.1 and limit distributing access in §4. Section 4 also specifies prominent “Powered by Coingecko” attribution. Section 6 says “You should refresh the cache at least every 24 hours” and calls for strong protection for stored data. Sections 6 and 10 address disposal upon termination and their exceptions. Section 7 sets user agreement and privacy policy conditions for external products. Confirm the plan's coverage of client display, images, prolonged offline retention and any redistribution via an access service. Keep the provider data classes and financial records separately identifiable and verify what counts as provider-derived material before setting deletion or backup policy. Section 11's residence, domicile and sanctions representations and the excluded-countries page establish contractual restrictions. They do not give a per-country API reachability list. [API terms](https://www.coingecko.com/en/api_terms) · [Attribution guide](https://brand.coingecko.com/resources/attribution-guide) · [Excluded countries](https://support.coingecko.com/articles/1193865412-excluded-countries-list)

### Binance

The published **API Market Data Terms v1.0, last updated 4 December 2026**, supplement the general Terms of Use. They refer to Spot REST market data and “associated endpoints” and address historical market data and derivative charts. The general Terms of Use, effective 27 October 2026, recognize applicable local terms. The scope of these provisions for each intended live market-only feed and data derivative requires confirmation. [API Market Data Terms](https://www.binance.com/en/about-legal/terms-market-data) · [Terms of Use](https://www.binance.com/en/terms)

| Use or clause | What the published text supports |
| --- | --- |
| §§2.1–2.4 and 3.1–3.2, technical access and data scope | Free access to covered datasets is subject to terms. The licence is generally CC BY-NC-SA 4.0 “except where specifically designated otherwise.” Section 2.4 includes charts and other derived data. Section 3.2 expressly mentions “downloading, caching, querying” as covered use. This brings caching within the terms without specifying a permitted retention duration for CoinInsight. |
| §§3.4, 4.1 and 6.1, purpose and public distribution | Section 4.1 names examples such as academic research and non-monetized open educational projects. Section 6.1 says “exclusively for computational, educational, and research purposes.” Section 3.4 requires a “separate, written enterprise data licence agreement” for commercial utilization. Canonical V1 is unmonetized, but that alone does not establish that the specific App Store portfolio app or its purpose qualifies. |
| §§4.3–4.5, display, platform distribution and derivatives | Section 4.3 restricts licensing, hosting or commercially exploiting datasets or derivative real-time or historical feeds. Section 4.5 requires “appropriate attribution to Binance” and identical CC BY-NC-SA 4.0 terms for redistributed derivative works based on the datasets. Clarify applicability to app display, cached or bundled data, derived charts and any redistributed artifacts. The text is about covered data and derivatives. It does not by itself establish the app source-code licence. |
| §§5.2–5.3, resilience | Underlying third-party data may carry additional rights and Binance can discontinue pairs, datasets or endpoints. A successful response supports technical access. It cannot guarantee long-term coverage or a particular App Store entitlement. |

The narrow issue is whether CoinInsight's public display, REST and WSS input, on-device persistence of historical and last-trustworthy prices, and derived valuation or charts are authorized as designed. Seek a documented applicable interpretation or grant through an authorized follow-up. Terms provide no affirmative right here to promise indefinite offline history. They also do not clearly establish that all offline retention or public display is forbidden. Verify the covered data classes, permitted retention and attribution/share-alike requirements before relying on the production design. Keep user-owned holdings protectable and provider-derived records identifiable pending that decision. [Binance API Market Data Terms](https://www.binance.com/en/about-legal/terms-market-data)

### Territory and platform

The Owner must select the proposed App Store storefronts and intended service/user territories. Verify legal entitlement and route availability independently for those territories, including the approved credential egress where applicable. A storefront choice does not establish where a user is physically located and a successful local read cannot prove permission or reachability elsewhere. Binance.US is a distinct service with its own supported-state list, including New York and Texas among its exclusions at review. That list cannot establish Global Spot market-only entitlement or substitute provider approval. Country or local restrictions require an honest unavailable/degraded path with previously committed data handled under its rights. Apple Guideline 5.2.2 says to ensure that the use or display is “specifically permitted” by the third party's terms and provide authorization if requested. [Binance.US supported/unsupported states](https://support.binance.us/en/articles/9842798-list-of-supported-and-unsupported-states-and-regions) · [App Review Guideline 5.2.2](https://developer.apple.com/app-store/review/guidelines/#intellectual-property)

## Blocker matrix and smallest resolutions

| Stage | Disposition | What it depends on |
| --- | --- | --- |
| Architecture feasibility / M01 spike | Conditional | The API shapes and offline SwiftData boundary can be evaluated now. Record the failed keyless assumption and pending approval. This review does not certify M01 completion. |
| Starting M02 | No SP-06 blocker identified | Committed M02 names M01 TG-01 feasibility and SP-02, with its own applicable verification. Its walking skeleton can exercise the application/repository boundary with fixtures. M02 still needs its own authorization and gate evidence. |
| M05 contract work | Fixtures can be scoped separately | Provider-dependent delivery depends on M02 contracts and M01 provider feasibility. Any authorized offline contract work can validate identity and failure shapes while avoiding entitlement assumptions. It would not satisfy M05 production acceptance. |
| M05 live provider integration and TG-06 / CP-02 | Blocked for the current route | Owner-approved provider access and territory, legitimate credential boundary if needed, applicable rights, reviewed mappings, controlled fixtures, quotas/cooldown and integration evidence. M05 currently excludes credentials, so adding a credential service requires an explicit scope decision. |
| Public App Store release / QG-04 | Blocked on provider evidence | Established rights across both providers and intended storefronts, attribution, privacy and contractual cache/retention obligations documented, plus applicable project release and device/CI verification. |

Two Owner decisions are sufficient to frame the next provider verification.

1. **Approve what access design may be evaluated.** Keeping the current keyless prototype and using fixtures for provider-independent work has no publisher-key operation or subscription cost. It leaves sustained access and release unresolved. Evaluating a paid CoinGecko tier behind a narrowly scoped credential-holding service offers documented production limits and a commercial licensing route. It adds scope, expense and service/security obligations and still needs an appropriate display and retention grant. A provider-approved access arrangement consistent with the no-mandatory-backend constraint could also be evaluated if identified. This review did not identify one for the full V1 workload. If the Owner keeps that constraint and no compliant path is documented, leave live integration and release blocked.
2. **Choose the initial launch territories and confirm the V1 data use to verify.** A smaller approved launch set reduces territory evidence required without changing the technical architecture. The rights check must cover the planned unmonetized App Store display, REST/WSS, historical and last-trustworthy cache, prolonged offline operation, retention/disposal and derived outputs. A separate written Binance grant is an option if applicable rights cannot be established from published terms. It may add cost or conditions. Only revise the product's offline commitments if the Owner authorizes a scope change. [AD-01 and AD-05](https://github.com/KlinovK/realtime-price-tracker/blob/f0fa47612a0bce74651a4f69d51396dc764b9069/ARCHITECTURE.md#supplementary-ad-0106-decisions)

After an authorized candidate path and territories are chosen, one provider matrix can record the approved rights, routes, quotas, credential handling and permitted egress evidence. Use lawful representative reads and deterministic failure/rank/mapping/retention fixtures. Verify the approved plan and terms without assuming that a fee, credit limit or successful response establishes display rights. Separately recover or resubmit the exact review candidate for fingerprint and diff verification. No provider contact was made in this review.

## SP-05 reconciliation and DoD

| Requested reconciliation | Independent result |
| --- | --- |
| PR #18 merged | Verified from remote HEAD and merge history. |
| SP-05 DONE WITH CONDITIONS and 5/6 integrated | Substantively supported by the merge, the accepted-with-conditions review and prior integration of SP-01–04. Baseline roadmap still shows pending integration and 4/6. The diff shown in the previous turn proposes the correct correction. |
| M01 IN PROGRESS, TG-05 OPEN | Verified from the committed roadmap and SP-05 independent review. The previous-turn diff preserves both. |
| Existing production obligations | All 13 committed manifest entries matched. Baseline requires M04 coherent SwiftData capture and store/revision provenance, and M04/M12/M13 current-result and obsolete-publication proof, including suspension, cancellation and time-driven freshness. It retains actual file-backed atomic failure, recovery and exact Decimal evidence from earlier spikes. The displayed four-line status diff leaves those obligations and links intact. Exact candidate-file preservation is unverified. |

| DoD | Review result |
| --- | --- |
| DOD-01 | PASS. Public reads, independent scratch clone and this review report were within scope. |
| DOD-02 | PARTIAL. The independent assessment and canonical evidence are complete. Candidate bytes and complete diff were unavailable. |
| DOD-03 | PASS for review scope. A single report outside the repository is the deliverable. Candidate diff remains unverified. |
| DOD-04 | PASS for architecture analysis. Identity, SwiftData truth, Decimal and commit boundaries are feasible at the reviewed level. Provider rights and the access boundary still need approval. |
| DOD-05 | N/A. No Swift changes. |
| DOD-06 | N/A. No concurrency implementation changed. WSS receipt is sample evidence only. |
| DOD-07 | N/A for build/test and remote CI. Public probes and Git checks ran; no application behavior changed or required CI event occurred. |
| DOD-08 | N/A. No executable module change or coverage event. |
| DOD-09 | N/A. Financial calculations and persistence code were outside scope. |
| DOD-10 | PASS for review handling. No private inputs, credentials, accounts or user portfolio data were used. Production entitlements, privacy and storage policy remain OPEN. |
| DOD-11 | N/A. No application behavior changed. |
| DOD-12 | PARTIAL. The proposed reconciliation is correct in the rendered diff. Exact-file review remains open. |
| DOD-13 | PARTIAL. Remote baseline and unchanged Desktop match were verified. The missing candidate precludes fingerprints and complete diff review. |
| DOD-14 | PASS for new evidence. Routes, times, sanitized observations and source references are retained here. Prior raw evidence remains unavailable. |
| DOD-15 | PASS. Candidate, market coverage, operations, legal and territory limitations are explicit. |
| DOD-16 | Independent assessment performed. Candidate sign-off remains BLOCKED pending artifact verification. |
| DOD-17 | COMPLETE for this requested review. See the fixture exercise below. |

**ED-03 — CI NOT REQUIRED.** This is an independent review of a nonproduction feasibility spike, with no changed executable behavior, milestone acceptance or CI workflow change. No XCTest, Xcode, simulator, Docker or remote CI was run. No commit, push, PR, merge, M02 start or M01 closure took place. [Committed ED-03 and DoD](https://github.com/KlinovK/realtime-price-tracker/blob/f0fa47612a0bce74651a4f69d51396dc764b9069/docs/ai-workflow.md#ed-03--local-first-verification-and-checkpoint-ci)

## Engineering Learning Review

Build one fixture where the CoinGecko array arrives as `[rank 63, rank 62]` and both entries have valid, verified Binance pairs. The resulting market state should place rank 62 first and retain both CoinGecko IDs. Add a ticker collision and an inactive Spot USDT instrument as separate mutations. The collision should require an explicit identity match, and the inactive pair should fail eligibility while any previously committed holding remains retrievable. This exercise keeps rank, identity, instrument state and committed portfolio data independent.

## Probe commands

The review used curl 8.7.1, jq 1.7.1 and Node 26.13.1. Each row below was one invocation with file-specific headers and body. The targeted exchange request did not request the full catalog. HTTP status, selected rate headers and only the relevant public payload fields were projected locally. No deliberate quota or territory failure was induced.

```bash
curl -q -sS --proto '=https' --connect-timeout 8 --max-time 15 \
  -D "$name.headers" -o "$name.json" \
  -w "$name %{http_code} %{content_type} %{size_download}\n" "$url"
```

```text
rank      https://api.coingecko.com/api/v3/coins/markets?vs_currency=usd&order=market_cap_desc&per_page=100&page=1&sparkline=false
collision https://api.coingecko.com/api/v3/coins/markets?vs_currency=usd&symbols=btc&include_tokens=all&per_page=5&page=1&sparkline=false
exchange  https://data-api.binance.vision/api/v3/exchangeInfo?symbols=%5B%22BTCUSDT%22%2C%22ETHUSDT%22%2C%22SOLUSDT%22%2C%22XMRUSDT%22%5D&showPermissionSets=false
price     https://data-api.binance.vision/api/v3/ticker/price?symbols=%5B%22BTCUSDT%22%2C%22ETHUSDT%22%2C%22SOLUSDT%22%5D
stats     https://data-api.binance.vision/api/v3/ticker/24hr?symbol=BTCUSDT
history   https://data-api.binance.vision/api/v3/klines?symbol=BTCUSDT&interval=1h&limit=2
```

The rank check used `jq -c 'to_entries | map(select(.key+1 != .value.market_cap_rank)|{position:(.key+1),id:.value.id,rank:.value.market_cap_rank})' rank.json`. The WSS command was `node ws-probe.cjs` with the native WebSocket client. It connected to `wss://data-stream.binance.vision:443/ws/btcusdt@trade`, selected `e`, `s`, `p`, `E` and `T` from the first frame, requested close code 1000, and had a 12-second overall deadline. The actual exit was 2 as recorded above. The original implementation evidence could not be rehashed. The new review observations stand on their own.
