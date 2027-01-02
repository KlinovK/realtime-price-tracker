# SP-06-01 — Provider access feasibility

> **REC01 recovery note.** This report was reconstructed from the original session’s recorded file write and follow-up edits. Its dates, scope and verdict below describe the January 1 experiment. The original files and raw response bodies are unavailable. The new candidate requires independent review. The later review supports technical feasibility with conditions and a production blocker for the current direct keyless strategy. [Recovery and evidence inventory](SP-06-01-REC01-candidate-recovery.md) · [Independent technical review](SP-06-01-RV01-independent-provider-access-review.md)

> **RV02 clarifications.** AD-01 prohibits embedded production secrets. The symbol collision and forming bar came from live public GETs, with no deliberate provider failures. The two-file inventory describes the January 1 candidate. The integration record lists the current scope. [RV02 review](SP-06-01-RV02-reconstructed-candidate-review.md) · [Integration record](SP-06-02-integration-preparation.md)

**Verdict — BLOCKED for the approved production access strategy.** The keyless endpoints supplied the required kinds of data in a controlled probe. CoinGecko explicitly describes keyless access as unsuitable for production workloads and scheduled polling. Binance's API Market Data terms limit the covered datasets to noncommercial uses and identify computational, educational and research purposes. The current record does not establish a provider-approved route for distributing CoinInsight with the required data, offline retention and launch territories. Reopen AD-01 under roadmap F-04. Evidence is ready for independent review. Risk is **high** because the decision affects asset identity, financial inputs and release rights.

## Baseline and acceptance

Remote `refs/heads/main` returned `f0fa47612a0bce74651a4f69d51396dc764b9069` at preparation and handoff. The temporary clone held the same SHA and passed `git fsck --full --no-dangling`. The commit is the merge of PR #18 and has parents `4ccdc89deb5594ef3678d1d1440a16894d5e7a73` and `222f90b604873c1a0115cff26a9f3403d5627cb0`. The first parent is the PR #17 merge for ED-03. M00 is DONE, M01 is IN PROGRESS, SP-01–05 are integrated, SP-05 is DONE WITH CONDITIONS, ED-03 is DONE and TG-05 is OPEN. [PR #18](https://github.com/KlinovK/realtime-price-tracker/pull/18) · [PR #17](https://github.com/KlinovK/realtime-price-tracker/pull/17)

The committed roadmap still said 4/6 integrated and SP-05 pending after its merge. The committed README and AGENTS overview also stop at SP-04. The SP-05 implementation report preserves its pre-integration state and is included in the SP-05 evidence checksum manifest. This candidate reconciles the owning roadmap in a separate diff and leaves those other records outside scope. The Desktop checkout was on a different branch with an older cached `origin/main` and existing edits. The experiment ran from a clean detached worktree attached to the temporary clone.

The committed SP-06 text is authoritative and quoted here verbatim.

> **Hypothesis and scope:** Keyless/approved provider contracts, rate limits, terms and territory behavior can support the V1 scope.
>
> **Measurable acceptance and required evidence:** Official contract record and controlled, noncredentialed evidence where authorized. Before M05/TG-06.
>
> **Dependent decision:** provider access and M05/TG-06/QG-04. **Status:** PLANNED; no result. **Failure handling:** mark blocked, preserve the approved scope and return the failed assumption for explicit review.

F-04 explicitly covers technical, commercial, territorial, redistribution and operational feasibility. Reviewed the relevant committed product requirements, architecture, roadmap, workflow, AGENTS, README and SP-01–05 reports and independent reviews. PD-04–08, FD-05, MKT-01–05, AST-01/02, POR-02/08/09, CHT-01, DAT-01–05 and OFF-01/02 drive this assessment. SA-07–12 and AD-01/03/04 govern provider and mapping design. SP-02 supplies the DTO boundary, SP-03/05 the commit and revision boundaries, and SP-04 the Decimal boundary. [SP-06 and F-04](../roadmap.md#sp-06--provider-access) · [Product](../product.md) · [Architecture](../../ARCHITECTURE.md#providers-and-eligibility) · [Workflow](../ai-workflow.md) · [SP-05 obligations](SP-05-independent-review.md#remaining-production-evidence)

| Acceptance | Result | Evidence |
| --- | --- | --- |
| Official contract record | PASS for feasibility investigation | Current first-party endpoint, auth, quota, legal and territorial references below. Provider permission for the specific app remains open. |
| Controlled, noncredentialed evidence | PASS for the tested capabilities | Six public HTTPS GETs and one successful public WSS handshake with one event. The initial sandboxed socket attempt closed before opening and was repeated on the same host with network approval. No quota, territory or outage was deliberately triggered. |
| Technical fit for V1 | PASS at contract/sample level | Rank and stable IDs, usable Binance Spot USDT fields, quote/stats/history and WSS payloads. Versioned mapping and full production contracts remain M05 work. |
| V1 production access hypothesis, including operations, terms and territory | BLOCKED | No approved sustainable access policy or distribution rights for the proposed direct-client path. No supported-territory matrix exists, and CoinGecko cache requirements need an approved design that protects financial records. |
| M05/TG-06/QG-04 decision | OPEN | The spike records the failed assumption and hands it off for explicit review. M01 remains IN PROGRESS. |

## Documented provider contracts

The technical references were inspected on **2027-01-01 UTC**, beginning at approximately **13:58:54Z**. The browser review of pricing, legal and territorial documents ran approximately **14:02–14:09Z**. The CoinGecko keyless guide was fetched during the same session after locating it on the pricing page.

| Capability | Official contract and implication |
| --- | --- |
| CoinGecko ranking and identity | `/coins/markets` supports `vs_currency=usd`, `order=market_cap_desc`, `per_page`, `page`, unique CoinGecko `id`, rank, market cap, image URL and `last_updated`. Native rank is authoritative when non-null. `/coins/list` can include platform contract addresses. Per-ID coin metadata and tickers can help corroborate mapping provenance, with ambiguous identifiers left unresolved. [Markets](https://docs.coingecko.com/demo/reference/coins-markets) · [ID map](https://docs.coingecko.com/demo/reference/coins-list) · [Coin metadata](https://docs.coingecko.com/demo/reference/coins-id) · [Coin tickers](https://docs.coingecko.com/demo/reference/coins-id-tickers) |
| CoinGecko access | Keyless `/api/v3` requires neither account nor key and documents `/coins/markets`. Keyless traffic shares a dynamic pool of approximately **5 calls/min/IP**. Demo uses a signed-up key, documents **100 calls/min** and pricing lists **10,000 credits/month**. Paid plans have distinct limits and terms. Successful keyed requests consume credits, and HTTP errors still count against minute limits. The Demo guide recommends server-side key handling. [Keyless guide](https://docs.coingecko.com/docs/keyless-public-api) · [Demo authentication](https://docs.coingecko.com/demo/reference/authentication) · [Rate limits and errors](https://docs.coingecko.com/docs/errors-and-rate-limits) · [Pricing](https://www.coingecko.com/en/api/pricing) |
| Binance Spot access and eligibility | Documented market-only hosts are `https://data-api.binance.vision` and `wss://data-stream.binance.vision`. The selected public routes need no API key or exchange account. `exchangeInfo` gives exchange symbol, base/quote asset codes, trading status, Spot eligibility and rate-limit metadata. A specific missing member can make a requested `symbols` batch fail. Verify the exact mapped symbol and base asset with `quoteAsset == USDT`, `status == TRADING` and `isSpotTradingAllowed == true`. Pair status is exchange-wide metadata within the response's scope. [Public market-data URLs](https://github.com/binance/binance-spot-api-docs/blob/master/faqs/market_data_only.md) · [Exchange information](https://github.com/binance/binance-spot-api-docs/blob/master/rest-api.md#exchange-information) · [Request security](https://github.com/binance/binance-spot-api-docs/blob/master/rest-api.md#request-security) |
| Binance prices, statistics and history | `ticker/price` sends symbol and price string, with no per-quote exchange timestamp in that payload. `ticker/24hr` is a rolling 24-hour window and includes time bounds, price/change and base/quote volume. `klines` returns bars keyed by open time, with string prices, close time and a maximum 1,000 bars/request. The candidate `5m`, `1h`, `4h` and `1d` intervals are supported. A forming bar can be present in the latest results. [Price](https://github.com/binance/binance-spot-api-docs/blob/master/rest-api.md#symbol-price-ticker) · [Statistics](https://github.com/binance/binance-spot-api-docs/blob/master/rest-api.md#24hr-ticker-price-change-statistics) · [History](https://github.com/binance/binance-spot-api-docs/blob/master/rest-api.md#klinecandlestick-data) |
| Binance REST rate controls | `exchangeInfo` weight 20, `ticker/price` weight 2 for one or 4 for a `symbols` batch, `ticker/24hr` weight 2 for 1–20 symbols, 40 for 21–100 and 80 for 101+ or unfiltered, and `klines` weight 2. Binance documents IP-scoped limits, `X-MBX-USED-WEIGHT-*`, HTTP 429, repeated-offender HTTP 418 and `Retry-After` seconds on 429/418. Treat the observed limits as provider data subject to change. [Binance limits](https://github.com/binance/binance-spot-api-docs/blob/master/rest-api.md#limits) |
| Binance WSS constraints | Lowercase stream names, raw and combined streams, trade payloads and market-only WSS. Documented constraints include a 24-hour connection lifetime, server ping every 20 seconds with a matching pong within one minute, five incoming control messages/second including ping/pong, 1,024 streams per connection and 300 connection attempts per five minutes/IP. These are provider constraints to design within. M07 owns the stream choice and lifecycle proof. [WebSocket market streams](https://github.com/binance/binance-spot-api-docs/blob/master/web-socket-streams.md#general-wss-information) |

## Observed evidence

All observations came from one environment on **2027-01-01**. HTTP times below are response `Date` headers, and socket times are local UTC. All six GETs returned HTTP 200 without application credentials. Terms-page status codes are documented separately from API observations. Counts describe the returned snapshots only.

| UTC | Probe | Sanitized result |
| --- | --- | --- |
| 13:59:37 | CoinGecko ranking | 100 rows, 100 distinct IDs, ranks 1–100 in order, and no duplicate symbols in this page. `bitcoin` #1, `ethereum` #2, `tether` #3, `solana` #7 and `monero` #14. First/last rows both reported `last_updated=2027-01-01T13:57:59.000Z`. CDN `HIT`, `max-age=30`, `s-maxage=60`. An online response carries separate provider observation time. |
| 13:59:38 | Binance Spot catalog | 3,736 returned records, of which 541 were `TRADING` and Spot-enabled with USDT quote. `BTCUSDT`, `ETHUSDT`, `SOLUSDT` satisfy those fields. `XMRUSDT` was present with `BREAK` while `monero` remained in the Top 100. `USDTUSDT` was absent from the returned catalog. Response advertised `REQUEST_WEIGHT=6000/MINUTE` and `RAW_REQUESTS=300000/5 MINUTE`. `X-MBX-USED-WEIGHT-1M: 20`. Body was 7,066,959 bytes even with permission sets suppressed, supporting targeted queries for user-driven revalidation. |
| 14:00:18 | Binance batch price | `BTCUSDT` `49557.78000000`, `ETHUSDT` `1622.48000000`, `SOLUSDT` `61.02000000`, all decimal strings. Weight header 4. |
| 14:00:18 | Binance 24h stats | BTCUSDT last `49557.79000000`, change `-2.768` percent, base volume `18138.71261000`, quote volume `899097377.45110660`, time bounds `1798725618001`–`1798812018001`. Weight header 6. The separately requested stats and price can differ. |
| 14:00:18 | Binance 1h history | Two 12-field rows. Open/close ms `1798808400000`/`1798811999999` and `1798812000000`/`1798815599999`. Close strings `49535.00000000` and `49557.78000000`. The second bar's close time was 14:59:59.999Z, after observation, so its reported close was still forming. Weight header 8. |
| 14:00:23 | CoinGecko `btc` symbol lookup | Ten distinct returned IDs shared `btc`, including `bitcoin`, `mezo-wrapped-btc`, `near-intents-bridged-btc` and `buy-the-cat`. Three had null rank. CDN `MISS`. A symbol join to `BTCUSDT` would falsely authorize unrelated assets. |
| 14:01:03.123–14:01:12.032 | Binance WSS | Opened on `btcusdt@trade`, received one event at 14:01:03.874Z, then closed with code 1000. Event `{"e":"trade","s":"BTCUSDT","p":"49571.43000000","E":1798812063752,"T":1798812063752}`. This verifies a handshake and wire shape. Heartbeats, reconnect, burst behavior and iOS lifecycle were outside this probe. |

The catalog is evidence of pair presence and state. A `BREAK` status excludes a pair from current eligibility, and an absent pair needs reverification before any delisting classification. The three active samples follow the explicit legacy mappings read on the baseline. This did not audit the cross-provider identity of the entire Top 100, so 541 is an exchange instrument count, with no claim about how many CoinInsight rows qualify. No deliberate failures or live requests were needed to show the symbol collision or forming bar. [Legacy pair registry](../../RealTimePriceTracker/RealTimePriceTracker/DomainLayer/BinancePairRegistry.swift) · [AD-03/04](../../ARCHITECTURE.md#supplementary-ad-0106-decisions)

## Production access, distribution and territory

- **CoinGecko operations.** Its Keyless Public API guide explicitly says the tier is unsuitable for production workloads, scheduled polling and high-frequency updates. Pricing positions it for prototyping and separately lists commercial licenses on paid tiers. Because Demo uses a key, moving there would still require an approved access and credential design. An observed CDN hit or a seemingly small request rate cannot establish reliable service or a right to production use. [Keyless guide](https://docs.coingecko.com/docs/keyless-public-api) · [Pricing](https://www.coingecko.com/en/api/pricing)
- **CoinGecko data handling.** API Terms dated **5 September 2025**, sections 3–4, 6–7, 10–11 tie rights to the plan, require prominent “Powered by Coingecko” attribution, constrain redistribution of API access, and set requirements for a user agreement and privacy policy when offered externally. Section 6 discourages storage and calls for refresh at least every 24 hours and strong protection when caching is necessary. Sections 6 and 10 require permanent deletion of covered data upon termination, with stated exceptions. Confirm treatment of offline ranks, metadata, icon bytes, derived fields and backups before locking the storage design. User-owned holdings and snapshots need their own protected ownership and a design that can comply with any applicable provider-data disposal requirement. Section 11 links an excluded-countries and sanctions policy about residence/domicile. [API Terms](https://www.coingecko.com/en/api_terms) · [Attribution guide](https://brand.coingecko.com/resources/attribution-guide) · [Excluded countries](https://support.coingecko.com/articles/1193865412-excluded-countries-list)
- **Binance data rights.** The **4 December 2026** API Market Data Terms v1.0, sections 2–6, refer to Spot REST market-data and associated endpoints, generally apply CC BY-NC-SA 4.0 to covered datasets and describe computational, educational and research purposes. They require a separate written licence for commercial use and attribution/share-alike for redistributed derivative works. CoinInsight V1 excludes monetization, but these terms do not establish that an App Store portfolio app, its live stream and its derived or cached market data are all cleared. Confirm scope for quotes, history, WSS, display, retention, derived charts and any redistribution with the applicable provider. [Binance API Market Data Terms](https://www.binance.com/en/about-legal/terms-market-data) · [Binance Terms of Use, effective 27 October 2026](https://www.binance.com/en/terms)
- **Territory and platform.** Binance's general terms recognize supplementary local terms. Binance.US is a distinct service and publishes its own service exclusions, including New York and Texas at review time. Those account/service lists and CoinGecko's exclusions are evidence of territorial constraints. They do not establish which countries allow these two Binance market-only hosts or CoinGecko keyless access. No region was changed, and there is no lawful multi-territory runtime evidence in this report. Establish an owner-approved list of launch territories and document each provider's entitlement and reachability for those territories. Apple Guideline 5.2.2 requires permission to use or display third-party service content and may ask for authorization. [Binance.US supported/unsupported regions](https://support.binance.us/en/articles/9842798-list-of-supported-and-unsupported-states-and-regions) · [App Review Guideline 5.2.2](https://developer.apple.com/app-store/review/guidelines/#intellectual-property)

**Unblocking decision.** Obtain provider-confirmed rights and operational limits for this distribution and offline model, including launch territories, or reopen AD-01 with the Owner. Paid plans, an embedded key, a backend, jurisdictional routing, a substitute provider and reduced product scope each require their own decision where applicable. This spike exercises none of those paths. Product constraints on accountless use and the scope of V1 remain in force. [AD-01](../../ARCHITECTURE.md#supplementary-ad-0106-decisions) · [F-04](../roadmap.md#approved-roadmap-corrections)

## Architecture implications and open decisions

- **Identity and verification.** Keep the CoinGecko ID as the external identity key. Use explicitly reviewed, versioned mappings to Binance Spot instruments and retain evidence of identity, venue, base, quote and mapping revision. Candidate corroboration includes network plus contract address for tokens or issuer/exchange listing evidence for native assets and symbol changes. Verify all Top 100 candidates at M05 for maximum confident coverage, with unresolved ones omitted. Use current online rank and pair verification for new non-USDT holdings. Define how provider cache age is accepted and how narrowly to refresh pair metadata. A returned `last_updated` timestamp and a successful HTTP request represent separate facts.
- **Offline behavior.** SwiftData remains the UI-facing source of truth. Preserve committed records on access failure or an invalid/incomplete refresh. Use stale cached prices with observation time when permitted, explicitly unavailable misses, historical status for confirmed delisting and independent valuation completeness. Keep an existing holding after rank exit and track it while its verified pair remains active. A restricted, missing or failed response leaves eligibility unresolved until credible evidence arrives. Preserve native USDT as a local nominal holding and preserve offline edits and deletion of existing holdings. Separate USD rank/market cap from Binance USDT observations and base-asset volume from USDT quote volume.
- **Commit and lifecycle.** Keep provider DTOs inside adapters and validate string prices directly as Decimal. Persist provenance and preserve prior trustworthy quotes when validation or commit fails. Verify eligible mapping and generations before commits, including independent mapping/quote revisions and post-suspension checking. Keep network outside holding/snapshot transactions. Markets remains REST-driven. One foreground demand coordinator can union Portfolio and visible Details streams. A live label requires a relevant active stream and a matching committed, fresh quote. Determine reconnect, heartbeat and time/freshness policies in M06/M07 with deterministic tests. Quote ticker response time is a receipt-time observation, and trade `T` is exchange trade time. Keep that distinction explicit.
- **History.** At the candidate intervals, 1D uses about 288 bars, 7D about 168, 1M about 168–186 and 1Y about 365–366, before boundary points. A single 1,000-bar request can represent each nominal range. Listing date, gaps, limit boundaries and forming bars still affect coverage. Decide completed-close and boundary policy at M08. Deduplicate by instrument and open time, fetch missing ranges when allowed, indicate insufficient coverage and retain actual cached points for offline use under the approved retention policy.
- **Illustrative budget.** One shared CoinGecko Top 100 call per ten minutes is 0.1/min per active client before startup, forced verification, manual refresh and retries, or 144/day for continuous use. Many clients or concurrent launches can share the same approximately 5/min keyless IP pool. Avoid per-asset polling and reuse in-flight work where the current-online requirement permits. A Binance scenario with one 30-second batched quote request, one per-minute stats batch for up to 20 instruments and one 15-minute metadata refresh averages `2×4 + 2 + 20/15 ≈ 11.3` weight/min/client before charts, adds or retries. With one 21–100-instrument stats batch that rises to about `49.3`. These are workload illustrations using roadmap candidates, with no production SLA or budget approval. M05/M06 still need scoped batching, bounded retries, shared cooldown, `Retry-After`, typed failure, visibility demand, egress contention and request-budget tests. [Provisional parameters](../roadmap.md#provisional-parameters)
- **Release dependencies.** M05/TG-06 needs approved access and territories, full reviewed mapping, deterministic fixtures for ambiguous, missing, paused and confirmed delisting cases, response decoding and rate-limit integration. QG-04 needs licensing and privacy review, including network metadata and per-asset demand visible to providers despite holdings and quantities staying local. M06/M07/TG-07/08 and M08 retain order/lifecycle/history proof. No provider failure authorizes a fallback, synthetic value or financial-store reset. [Gate register](../roadmap.md#technical-gates-tg-0110)

## Reproduction commands and evidence handling

Baseline and integrity commands, run from the Desktop checkout unless the command specifies a different repository. `git ls-remote` was read-only. The initial clone and final remote recheck needed network escalation after sandbox DNS failures. The clone was used so all Git writes stayed outside the Desktop repository.

```bash
git status --porcelain=v1 -b --untracked-files=all
git worktree list --porcelain
git remote get-url origin
git rev-parse HEAD refs/remotes/origin/main
git ls-remote --exit-code origin refs/heads/main
git fsck --full --no-dangling
git diff --binary --no-ext-diff HEAD | shasum -a 256
git ls-files --others --exclude-standard -z | xargs -0 shasum -a 256
mktemp -d /private/tmp/coininsight-sp06-01.XXXXXX
git clone --no-checkout --single-branch --branch main https://github.com/KlinovK/realtime-price-tracker.git /private/tmp/coininsight-sp06-01.dGmvbe/repository
git -C /private/tmp/coininsight-sp06-01.dGmvbe/repository rev-parse refs/remotes/origin/main
git -C /private/tmp/coininsight-sp06-01.dGmvbe/repository fsck --full --no-dangling
git -C /private/tmp/coininsight-sp06-01.dGmvbe/repository worktree add --detach /private/tmp/coininsight-sp06-01.dGmvbe/worktree f0fa47612a0bce74651a4f69d51396dc764b9069
```

HTTP GET invocations are shown using an equivalent shell variable for the actual output path. `curl` exited 0 on each. Requests were bounded to 20 seconds, with no redirects or retries. The CoinGecko ranking and Binance catalog were the first pair and had `-q` after `-sS`, which is too late to suppress curl's defaults. The usual curl configuration paths contained no config file. No credential parameters or headers were used. This evidence contains only selected public fields and excludes raw headers, location and checkout file contents.

```bash
sp06_research=/private/tmp/coininsight-sp06-01.dGmvbe/research
curl -sS -q --proto '=https' --connect-timeout 8 --max-time 20 -D "$sp06_research/cg_rank.headers" -o "$sp06_research/cg_rank.json" -w '%{http_code} %{content_type} %{size_download} %{time_total}\n' 'https://api.coingecko.com/api/v3/coins/markets?vs_currency=usd&order=market_cap_desc&per_page=100&page=1&sparkline=false'
curl -sS -q --proto '=https' --connect-timeout 8 --max-time 20 -D "$sp06_research/bn_exchange.headers" -o "$sp06_research/bn_exchange.json" -w '%{http_code} %{content_type} %{size_download} %{time_total}\n' 'https://data-api.binance.vision/api/v3/exchangeInfo?permissions=SPOT&showPermissionSets=false'
curl -sS --proto '=https' --connect-timeout 8 --max-time 20 -D "$sp06_research/bn_prices.headers" -o "$sp06_research/bn_prices.json" -w '%{http_code} %{content_type} %{size_download} %{time_total}\n' 'https://data-api.binance.vision/api/v3/ticker/price?symbols=%5B%22BTCUSDT%22%2C%22ETHUSDT%22%2C%22SOLUSDT%22%5D'
curl -sS --proto '=https' --connect-timeout 8 --max-time 20 -D "$sp06_research/bn_stats.headers" -o "$sp06_research/bn_stats.json" -w '%{http_code} %{content_type} %{size_download} %{time_total}\n' 'https://data-api.binance.vision/api/v3/ticker/24hr?symbol=BTCUSDT'
curl -sS --proto '=https' --connect-timeout 8 --max-time 20 -D "$sp06_research/bn_klines.headers" -o "$sp06_research/bn_klines.json" -w '%{http_code} %{content_type} %{size_download} %{time_total}\n' 'https://data-api.binance.vision/api/v3/klines?symbol=BTCUSDT&interval=1h&limit=2'
curl -sS --proto '=https' --connect-timeout 8 --max-time 20 -D "$sp06_research/cg_btc_symbols.headers" -o "$sp06_research/cg_btc_symbols.json" -w '%{http_code} %{content_type} %{size_download} %{time_total}\n' 'https://api.coingecko.com/api/v3/coins/markets?vs_currency=usd&symbols=btc&include_tokens=all&per_page=10&page=1&sparkline=false'
```

The WSS command was `node ws-probe.cjs` from the temporary research directory with Node v26.13.1. The sandboxed attempt at 14:00:31.731Z closed with 1006 before opening, exit 1. The same command with network approval opened at the documented market-data hostname, read one event and closed with exit 0. This is the exact probe script. It sends a normal WebSocket close after the first event and has a twelve-second deadline. No application subscribe message, test framework or dependency was needed.

```javascript
const url = 'wss://data-stream.binance.vision:443/ws/btcusdt@trade';
const socket = new WebSocket(url);
console.log(JSON.stringify({ start: new Date().toISOString(), url }));
const deadline = setTimeout(() => {
  console.log(JSON.stringify({ timeout: new Date().toISOString() }));
  process.exit(2);
}, 12000);
socket.addEventListener('open', () => {
  console.log(JSON.stringify({ open: new Date().toISOString() }));
});
socket.addEventListener('message', ({ data }) => {
  const { e, s, p, E, T } = JSON.parse(data);
  console.log(JSON.stringify({ received: new Date().toISOString(), e, s, p, E, T }));
  if (e !== 'trade' || s !== 'BTCUSDT' || typeof p !== 'string') process.exitCode = 3;
  socket.close(1000);
}, { once: true });
socket.addEventListener('error', (event) => {
  console.log(JSON.stringify({ error: new Date().toISOString(), message: event.message || event.error?.message }));
  clearTimeout(deadline);
  process.exitCode = 1;
});
socket.addEventListener('close', ({ code }) => {
  console.log(JSON.stringify({ close: new Date().toISOString(), code }));
  clearTimeout(deadline);
});
```

The primary documents were fetched with `curl -sS -L --proto '=https' --max-time 25 -o <local-file> -w '%{http_code} %{url_effective}\n' '<official-URL>'`. The CoinGecko technical Markdown, official Binance GitHub Markdown and Apple guidelines returned 200. Some marketing or legal pages gave 403 or challenge responses on CLI. Their public browser pages rendered the CoinGecko terms and pricing and the Binance legal index, Terms of Use and API Market Data terms. The Binance developer HTML redirects returned 202 in CLI, so the first-party Binance GitHub documentation supplies the endpoint contract. Selected public payload fields were projected with `jq`; the decisive checks are reproducible from the six saved GETs.

```bash
cd "$sp06_research"
jq '{rows:length,uniqueIDs:(map(.id)|unique|length),byRank:((map(.market_cap_rank)) == [range(1;101)]),duplicateSymbols:(group_by(.symbol)|map(select(length>1))),firstTime:.[0].last_updated,lastTime:.[-1].last_updated}' cg_rank.json
jq '[.[]|{id,symbol,market_cap_rank}]' cg_btc_symbols.json
jq '{total:(.symbols|length),spotUSDT:([.symbols[]|select(.status=="TRADING" and .isSpotTradingAllowed and .quoteAsset=="USDT")]|length),limits:(.rateLimits|map(select(.rateLimitType!="ORDERS"))),samples:[.symbols[]|select(.symbol=="BTCUSDT" or .symbol=="ETHUSDT" or .symbol=="SOLUSDT" or .symbol=="XMRUSDT" or .symbol=="USDTUSDT")|{symbol,status,baseAsset,quoteAsset,isSpotTradingAllowed}]}' bn_exchange.json
jq -c '.' bn_prices.json
jq '{symbol,priceChangePercent,lastPrice,highPrice,lowPrice,volume,quoteVolume,openTime,closeTime}' bn_stats.json
jq '[.[]|{arity:length,openMs:.[0],close:.[4],closeMs:.[6]}]' bn_klines.json
rg -i '^(HTTP|date:|x-mbx-used-weight|cf-cache-status:|cache-control:)' cg_rank.headers cg_btc_symbols.headers bn_exchange.headers bn_prices.headers bn_stats.headers bn_klines.headers
```

The observed price strings are point-in-time evidence. Future runs should yield their own timestamps and prices. No adapter prototype, fixture suite, deliberate provider error or network load test was necessary for this contract investigation. M05–M08 should use deterministic fixtures for reproduction of failure, incomplete data and ordering cases.

## Candidate changes, integrity and DoD

| File | Change |
| --- | --- |
| `docs/spikes/SP-06-01-provider-access-feasibility.md` | New report with bounded evidence and the failed production assumption for independent review. |
| `docs/roadmap.md` | Separate four-line reconciliation records PR #18, SP-05 DONE WITH CONDITIONS, 5/6 integrated, M01 IN PROGRESS and TG-05 OPEN. The independent review, M04 revision provenance and M04/M12/M13 publication proof, plus all other SP-05 production obligations, remain in force. Include this diff in a future SP-06 integration candidate. The reconciliation alone leaves the SP-06 roadmap entry as it was at baseline, pending review and integration disposition. |

The Desktop checkout retained branch `codex/offline-first-market-data`, HEAD `83cde3b98262042b30d54628cc6ef71ba24d7f69`, cached `origin/main` `ab8eb4d0994d4b19ac2fbc7cb20a618dab8edc33`, and the same tracked deletion and six untracked files. Before and after, the tracked diff SHA-256 was `8988e9194e0b9eedc0239d5116bacd095bb00d4e9536b1b710012e82461251f9` and every untracked SHA-256 matched. The Desktop clone and temporary reference clone passed `git fsck --full --no-dangling`. Candidate verification used `git status --porcelain=v1 -b --untracked-files=all`, `git diff --name-status`, `git diff --check`, `git diff --no-index --check /dev/null docs/spikes/SP-06-01-provider-access-feasibility.md` and `shasum -a 256 -c docs/spikes/evidence/sp-05/SHA256SUMS` from the worktree. The tracked diff check produced no findings. The no-index check returned its expected difference status `1` with empty output. All 13 SP-05 manifest entries matched. Only the two Markdown paths are in the candidate.

**ED-03 — CI NOT REQUIRED.** This is a local, nonproduction feasibility investigation and documentation diff. Public probes, Git checks and document verification are the applicable evidence here. The checked-in workflow is `workflow_dispatch` only. No CI dispatch, Xcode build, XCTest, simulator, Docker, commit, push, PR creation or merge was performed. The README shared-scheme test and Swift quality commands were outside the applicable verification because no Swift or executable behavior changed, and simulator use was excluded. Required milestone and checkpoint CI remains governed by ED-03. [ED-03 policy](../ai-workflow.md#ed-03--local-first-verification-and-checkpoint-ci)

| DoD | Result | Basis |
| --- | --- | --- |
| 01 | PASS | Bounded public research, isolated worktree and two authorized Markdown paths. |
| 02 | PASS for report, BLOCKED production hypothesis | Canonical evidence collected, acceptance and failed assumption recorded. |
| 03 | PASS | Separate minimal roadmap diff and spike report only. |
| 04 | PASS for analysis | Provider responsibility, explicit identity, Decimal, SwiftData and commit boundaries preserved in the design assessment. |
| 05 | N/A | No Swift changes. |
| 06 | N/A | No concurrency behavior changes. Production races remain assigned to their gates. |
| 07 | N/A | No executable behavior change or required CI event. Bounded probe results and ED-03 classification recorded. |
| 08 | N/A | No executable module or new active coverage threshold. |
| 09 | N/A | No financial implementation changed. USD/USDT and unavailable/zero constraints traced. |
| 10 | PASS for probe handling, OPEN for production | No credentials, account activity or user financial data transmitted. Licensing, territorial authorization and storage/privacy review remain required. |
| 11 | N/A | No affected application behavior. |
| 12 | PASS for candidate scope | Roadmap corrected against PR #18 with prior obligations preserved. SP-06 outcome is recorded for independent review. |
| 13 | PASS | Verified SHA, clean baseline worktree, checked diff and unchanged Desktop fingerprint. |
| 14 | PASS | Timestamped public read evidence, commands and first-party sources recorded. |
| 15 | PASS | Production access, licensing, geography, quota, mapping and verification limitations recorded. |
| 16 | PENDING | Independent review is the next authorized stage. |
| 17 | COMPLETE | Practical identity and eligibility review below, included as requested. |

## Engineering Learning Review

Keep stable identity and current eligibility as independent facts. The live sample showed two assets sharing the same display ticker and a ranked asset whose Binance instrument was paused. In an M05 fixture, supply `bitcoin` and `mezo-wrapped-btc` with display symbol `btc` and synthetic ranks inside the Top 100 so rank cannot hide a mapping bug. Map only `bitcoin` to `BTCUSDT`. Both rows see the same exchange snapshot, but only the reviewed mapping plus `TRADING`, Spot allowed and USDT quote can authorize the Bitcoin candidate. Change the pair status to `BREAK` and expect zero eligible new holdings while an existing holding and its prior committed quote remain accessible. This case prevents a common conversion of an exchange symbol into a cross-provider identity assertion. The example is a future fixture design grounded in the observed payloads.
