# SP-04 — Decimal precision and persistence feasibility

Status: **DONE WITH CONDITIONS** after separate review, PR #15 integration and successful post-merge CI. Risk: **HIGH** under ED-01-R1 because financial arithmetic and persistence exactness affect financial truth. Baseline: `origin/main` `4b644aec02ed9def69138d8694bfd75ad9d0d67e` on 2026-12-09. The [standalone Swift 6 package](../../experiments/sp-04-decimal-precision/Package.swift) uses synthetic values, has no dependency, and does not enter the production Xcode project or touch application storage. **Verdict: FEASIBILITY PASSED WITH CONDITIONS** after [independent review](SP-04-independent-review.md). TG-04 stays OPEN; M03 and M04 are unstarted.

## Authoritative contract and candidate bounds

[Product DM-05–07 and RD-02–04](../product.md#financial-and-domain-decisions) require positive Decimal holding quantity, optional non-negative acquisition price, positive accepted quote, pure calculations, unknown values distinct from zero, matching eligible sets for P&L, and locale-aware adaptive presentation. [Architecture](../../ARCHITECTURE.md#financial-domain) reserves Double for charts and requires owner approval for final bounds and rounding. [Roadmap provisional parameters](../roadmap.md#provisional-parameters) propose minimum quantity `1e-18`, maximum quantity `1e15`, maximum acquisition price `1e12`, 18 fractional digits and banker's rounding. These are **unapproved candidates**. SP-03's synthetic integer transaction did not validate Decimal representation or actual save failure.

The single-input range is not a joint calculator safety proof. At the proposed maxima, quantity × acquisition price reaches `1e27` exactly for integral operands; the tested `NSDecimalMultiply` reports `.noError`. A fixed 18-place scaled integer for quantity alone would need up to `1e33`, beyond signed 64-bit range. A market quote upper bound is undocumented, so maximum valuation cannot be established. Quantity and price with long fractional mantissas can require more significant digits in products and sums than Decimal retains. Portfolio size, maximum aggregate, subtraction cancellation, division policy and acceptable output precision still need separate limits and tests. M03 should distinguish input ranges for quantity, acquisition price and quote from wider checked intermediate/result ranges; the owner must approve actual constraints before M04 adopts them.

## Construction, arithmetic and expected vectors

[`DecimalProbe`](../../experiments/sp-04-decimal-precision/Sources/CoinInsightSP04/DecimalProbe.swift) parses candidate quantity with a complete ASCII decimal lexical check, at most 18 fractional digits, explicit `en_US_POSIX` Decimal construction, a finite/range check and a significant-digit guard. It rejects zero, negatives, excess scale, malformed/partial text and exponent notation for this candidate input path. `Decimal(string: "1.2junk", locale:)` returned a value in the tested Foundation build: parsing success alone is not validation. Scientific `1e-18` parses in the low-level probe, but user quantity policy deliberately rejects exponent spelling. `1.2300` is numerically `1.23`; textual scale is not a product requirement and should not be inferred from Decimal. `Decimal(0.1 + 0.2)` differed from exact string `0.3`, demonstrating the binary floating-point ingress risk. Integer `Decimal(1_000_000_000_000_000)` equaled the canonical string value. Unsupported exponents, NaN and extreme mantissas need explicit rejection for each production input path; the prototype is a bounded candidate validator, not a complete market-price parser.

Hand-derived exact vectors, asserted without Double tolerances:

| Calculation | Exact expected | Observed |
| --- | --- | --- |
| `1.25 × 12.34` market value | `15.425` | equal, `.noError` |
| `1.25 × 13.00` acquisition cost | `16.25` | equal, `.noError` |
| `15.425 − 16.25` unrealized P&L | `-0.825` | equal, `.noError` |
| `15.425 + 1e-18` | `15.425000000000000001` | equal, `.noError` |
| `-0.825 ÷ 16.25 × 100`, rounded to 2 places | `-5.08%` (exact quotient repeats) | equal after explicit rounding; divide returned `.noError` |
| `15.425 ÷ 30.85 × 100` allocation | `50%` | equal |
| `1e15 × 1e12` | `1e27` | equal, `.noError` |

`NSDecimalAdd`, `NSDecimalSubtract`, `NSDecimalMultiply` and `NSDecimalDivide` expose `NSDecimalNumber.CalculationError`; `NSDecimalRound` uses explicit `.bankers`. The observed status probes were: `1e30 + 1e-18` → `.lossOfPrecision`, dropping the tiny addend; `1e-127 ÷ 100` → `.underflow` and NaN; `1e127 × 10` → `.overflow`; `1 ÷ 0` → `.divideByZero`; and `1 ÷ 3` → a 38-digit repeating-decimal approximation with **`.noError`**. The [independent review](SP-04-independent-review.md) additionally found `.noError` on a rounded high-mantissa multiplication of candidate-range operands. Thus `.noError` does not mean mathematical exactness even for multiplication. Plain Decimal operators do not expose these statuses at the call site. For M03, check statuses on each arithmetic operation, reject overflow/underflow/divide-by-zero, independently assess acceptable output precision even when status is `.noError`, and define division/percentage rounding. Do not silently round intermediate money or infer exactness from `.noError`.

Banker's midpoint probes at zero places produced `2.5→2`, `3.5→4`, `-2.5→-2`, `-3.5→-4`. This proves Foundation's tested rounding behavior, not an approved product rounding scale. Display with two fraction digits turns `1e-18` into the string `0` while the stored Decimal remains nonzero. M03/UI must choose an adaptive or less-than presentation that does not falsely label meaningful value as exact zero; no final UI rule is chosen here.

## File-backed representation and serialization

The same isolated SQLite-backed SwiftData model held a native `Decimal` property and an independently persisted canonical decimal `String`. Four values were checked in a fresh context and across three container reopen cycles: `1e-18`, `1e15`, `-0.123456789012345678`, and `999999999999999.999999999999999999`. The latter is a representation stress vector, not a valid proposed quantity. Native Decimal read back as `-0.123456789012346` and `1000000000000000` for the final two values, respectively, on macOS and iOS. The canonical string read back and parsed numerically exactly in every cycle. Deriving that string later from the **lossy native read** would contaminate it; the test explicitly detects the difference. Native Decimal therefore **fails exact candidate-range persistence** in the tested environment. Its internal SwiftData encoding path was not established; the observed loss resembles limited significant-digit conversion but is not proof of a specific implementation.

Recommend a canonical, locale-independent decimal string for the M04 prototype schema, with strict validation and parse/equality checks at both write and read boundaries. This is a feasibility recommendation, **not approval of the final production schema**. The production implementation must prove exact representation for every approved input and calculated-result range, migration, corruption handling, file-backed reopen, repeat writes, and query/sort needs. A single fixed-scale `Int64` is unsuitable for the proposed maximum quantity at 18 places; a multiword/scaled scheme was not implemented or validated.

`JSONEncoder`/`JSONDecoder` round-tripped tested tiny and large `Decimal` values in Swift; a JSON-encoded canonical string also round-tripped. JSON numbers are not a cross-platform exactness guarantee because other consumers may parse through Double. Prefer string wire values when an exact external contract is required, pending provider-contract and backend decisions. `NSDecimalString` generated the tested locale-independent canonical values; trailing input zeros were normalized. `NumberFormatter` with explicit `en_US` parsed `1,234.50` and `de_DE` parsed `1.234,50` to `1234.5` in probes. Production input still needs full-consumption lexical validation, grouping rules and localization tests. Chart conversion is isolated in `chartOnlyDouble`; it is lossy by design and cannot feed stored or calculated financial truth.

## Verification and regression

- Canonical Xcode 27.2 (27B52), Apple Swift 6.4.2, Swift tools 6.4, Swift 6 mode; package iOS minimum 26.2. `swift test --package-path experiments/sp-04-decimal-precision --scratch-path /private/tmp/sp04-build-20261209`: **5 passed, 0 failed** on macOS.
- `xcodebuild test -scheme CoinInsightSP04 -destination 'platform=iOS Simulator,id=FCBBE6AC-CE80-49B6-8141-4F7043477565' -derivedDataPath /private/tmp/sp04-ios-derived-20261209 -resultBundlePath /private/tmp/sp04-ios-final-20261209.xcresult -parallel-testing-enabled NO -maximum-concurrent-test-simulator-destinations 1 CODE_SIGNING_ALLOWED=NO -quiet`: **5 passed, 0 failed/skipped/warnings** on installed iPhone 18 Pro / iOS 27.2. The simulator was reused; no runtime or device was installed or created.
- `bash experiments/sp-04-decimal-precision/verify_quality.sh`: checksum-verified SwiftLint 0.65.1 and SwiftFormat 0.64.7, zero findings in two Swift files.
- `python3 experiments/sp-04-decimal-precision/verify_regression.py` and `python3 -O experiments/sp-04-decimal-precision/verify_regression.py`: a disposable copy changed canonical string encoding to Double; the focused file-backed exactness test failed on assertions in both modes. The verifier checked the mutation, failure type and fixture removal. No defective change remains.
- `git diff --check`: passed before staging. No production source, dependency or CI configuration was changed.

## Acceptance register

| AC | Status | Evidence or limitation |
| --- | --- | --- |
| 01 isolated prototype | PASS | Standalone package, synthetic values. |
| 02 canonical toolchain | PASS | Xcode/Swift and both platform runs above. |
| 03 Swift 6 strict concurrency | PASS | Swift 6 package compiled on macOS/iOS; no concurrency relaxation. |
| 04 exact construction | CONDITIONAL | Tested canonical candidates; full production type-specific parser remains. |
| 05 invalid input detection | PASS | Malformed, partial, excess-scale, zero, negative and out-of-range quantity tests. |
| 06 candidate bounds | CONDITIONAL | Input bounds tested; joint and aggregate limits unapproved. |
| 07 exact arithmetic | CONDITIONAL | Hand-derived simple vectors pass; independent high-mantissa candidate multiplication rounded silently. |
| 08 arithmetic errors | CONDITIONAL | Five status classes observed; `.noError` also accompanied inexact division and multiplication. |
| 09 intermediate precision | PASS | Mixed-magnitude addition loses tiny addend with status. |
| 10 aggregate safety | CONDITIONAL | `1e27` product, large addition loss and overflow shown; no portfolio-size/quote bound. |
| 11 explicit rounding | PASS | Positive/negative midpoint probes. |
| 12 division/zero | PASS | Repeating quotient and divide-by-zero status. |
| 13 native Decimal storage | PASS | Assessed and rejected for exactness by reopen failures. |
| 14 suitable representation | PASS | Canonical string exact across tested file-backed vectors/cycles. |
| 15 fresh context/reopen | PASS | Both exercised in three cycles. |
| 16 serialization | CONDITIONAL | Swift Codable probes pass; cross-platform JSON numeric semantics unverified. |
| 17 locale input | CONDITIONAL | English/German parsing observed; production full-consumption validation remains. |
| 18 display separation | PASS | Two-place display zero contrasted with unchanged `1e-18` truth. |
| 19 visualization boundary | PASS | Explicit chart-only Decimal-to-Double conversion. |
| 20 negative/regression | PASS | Native loss assertions and disposable Double mutation rejection. |
| 21 production unchanged | PASS | Diff restricted to package and spike documentation. |
| 22 reproducible evidence | PASS | Package tests, scripts, exact commands and vectors above. |

## Recommendations and deferred decisions

| Topic | Recommendation and evidence status |
| --- | --- |
| Financial numeric representation | **Verified for tested vectors:** Decimal from validated strings/integers, not Double ingress. **Further M03 verification:** type-specific invariants and all required operations. |
| Persistence representation | **Verified for tested vectors:** canonical String; native Decimal failed. **Owner approval / M04 verification:** final schema, migration, exact full-range round trips and storage failure. |
| Holding quantity | **Provisional:** `1e-18…1e15`, ≤18 fractional digits; owner approval after M03 aggregate/range proof. |
| Acquisition price | **Provisional:** non-negative, up to `1e12` candidate; scale and max require M03/owner decision. Unknown remains distinct from zero. |
| Market price | **Requires owner approval:** positive per RD-03; upper bound, scale and provider validation unestablished. |
| Fractional precision | **Provisional:** 18 input places for quantity only; avoid applying one scale to quotes, costs and results without evidence. |
| Arithmetic errors | **Verified behavior:** inspect checked status. **M03 decision:** operation-specific handling of `.lossOfPrecision` and division approximation; reject overflow/underflow/zero denominator. |
| Intermediate rounding | **Provisional:** no unnecessary intermediate rounding per DM-06; M03 must define unavoidable precision policy. |
| Division/percentage | **Further M03 verification/owner approval:** explicit precision, rounding scale and zero-denominator unavailable state. |
| Display rounding | **Further UI/owner decision:** adaptive nonzero-safe labels and locale rules; keep storage unchanged. |
| Aggregate numeric safety | **Further M03/M04 verification:** bound quote magnitude and portfolio size; check each intermediate, totals, P&L and allocations, including mixed magnitudes. |

TG-04 remains **OPEN** until production allowed-value round trips and migration are proven. M04 must also retain SP-03's actual-save-failure and recovery obligations. QG-01 and TG-03 remain OPEN. Separate review inspected the native Decimal failure and string candidate; no production policy or schema was approved.
