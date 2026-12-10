# SP-04 — Independent Decimal feasibility review

Separate AI technical review of PR #15 on 2026-12-10; **not human GitHub approval**. Risk: HIGH under ED-01-R1. Reviewed baseline `main` `4b644aec02ed9def69138d8694bfd75ad9d0d67e` and implementation commit `83de623d608f8c3c9292919f35f4061d4153af95`, followed by review-evidence head `54f24f14d585116d8d2d6b0282c7212b6a1b724e`. The complete implementation diff contains the standalone package, SP-04 report, and status references only. Production application code, dependencies, persistence configuration and CI are unchanged. Verdict: **FEASIBILITY PASSED WITH CONDITIONS**. PR #15 merged as `cd7a489e5ef5ff4fc65e111e1b368d3baf8c9435`; [post-merge CI](https://github.com/KlinovK/realtime-price-tracker/actions/runs/48527025335) passed. No final financial bound, rounding rule or schema is approved.

## Independent numeric oracle and persistence boundary

The implementation's `exact(_:)` helper uses Foundation `Decimal(string:locale:)` for both inputs and expected values. That is not independent by itself. I cross-checked hand-derived vectors with Python 3.13.3 `decimal` 1.70, context precision 100, default `ROUND_HALF_EVEN`: `1.25 × 12.34 = 15.4250`, `1.25 × 13.00 = 16.2500`, P&L `-0.8250`, and `1e30 + 1e-18 = 1000000000000000000000000000000.000000000000000001`. A disposable Swift test compared `NSDecimalString` of the two critical *initially constructed* values directly to their original ASCII lexemes, before SwiftData assignment, immediately after `save()`, in a fresh context and after reopening. This avoids treating a second parse of a possibly rounded value as the sole oracle. The tested lexemes were within the proposed input precision; no general guarantee for arbitrary Decimal strings follows.

| Original input | Constructed, assigned, immediately after save | Fresh context and reopened native Decimal | Fresh and reopened text |
| --- | --- | --- | --- |
| `-0.123456789012345678` | exact original | `-0.123456789012346` | exact original |
| `999999999999999.999999999999999999` | exact original | `1000000000000000` | exact original |

The independently created file-backed store was removed after the test. The loss is observed when a new context reads the saved native property, and survives reopening; it is a numeric change, not merely display formatting. The SwiftData internal encoding mechanism is **not established**. Native Decimal is a rejected persistence candidate for these values. The separately stored `canonicalText` is generated from the original in-memory Decimal in `DecimalRecord.init`, before the lossy read, and survived the implementation's three save/read cycles. Reconstructing it from reopened `native` would contaminate it. The exact string result is limited to tested values and this toolchain, not a production schema decision.

`NSDecimalString` with `en_US_POSIX` normalized tested `1.2300` to `1.23`, `0001.2300` to `1.23`, and `-0` to `0`; low-level scientific `1e-18` rendered as plain decimal. Textual scale is not a product requirement. The package has **no strict stored-text decoder**: Foundation accepted `1.2junk` as `1.2`, while unsupported `1e9999` and `NaN` returned nil in independent probes. The candidate quantity parser correctly rejects these malformed spellings through its separate ASCII lexical check. A disposable boundary test additionally accepted and preserved the near-maximum valid candidate `999999999999999.999999999999999999` without construction rounding. M04 must define a canonical grammar, full-consumption decoding, finite/range checks, corrupt-record behavior, migration and full approved-range round trips. Do not equate the current encoder or permissive Foundation parser with a complete codec.

## Arithmetic, range, presentation and serialization

Independent direct Foundation calls confirmed exact add/subtract/multiply and terminating `1 ÷ 8 = 0.125`; repeating `1 ÷ 3` produced a 38-digit approximation with `.noError`. Mixed `1e30 + 1e-18` dropped the tiny addend with `.lossOfPrecision`. The tested `1e127 × 10`, `1e-127 ÷ 100` and `1 ÷ 0` returned overflow, underflow and divide-by-zero statuses respectively. The implementation uses `NSDecimalAdd/Subtract/Multiply/Divide` with `.bankers` and explicit `NSDecimalRound`; no framework guarantee that `.noError` means exactness is inferred.

**New P2 precision case:** two values below the provisional quantity and acquisition-price maxima, each with 18 fractional places, are `999999999999999.999999999999999999` and `999999999999.999999999999999999`. Python Decimal at precision 100 gives their exact product as `999999999999999999999999999.998999000000000000000000000000000001`. Direct `NSDecimalMultiply` returned `999999999999999999999999999.998999` with **`.noError`**. This demonstrates silent intermediate rounding in multiplication as well as repeating division. It does not show that the candidate bounds are jointly safe; the SP-04 report already marks aggregate safety and final bounds conditional. M03 must define operation-specific precision, result range and acceptable explicit rounding using independent reference vectors, not only check `NSCalculationError`. Market-quote and portfolio-size/aggregate constraints remain unknown; no portfolio holding-count limit is approved here. The fixed 18-place `Int64` alternative cannot represent the proposed quantity maximum, and was not implemented.

The implementation's positive and negative midpoint assertions support the tested banker's-rounding behavior. Its two-place formatter turning nonzero `1e-18` into text `0` detects a presentation hazard; it is not an adaptive UI solution. The Double conversion remains in `chartOnlyDouble` and the deliberately defective regression fixture; no chart value flows back into financial arithmetic or persistence. Swift `JSONEncoder`/`JSONDecoder` round trips the tested Decimal values, and the canonical string JSON path is tested, but arbitrary JSON consumers and provider decoding may convert numbers through Double. M03/M04 and provider work must validate those boundaries.

## Independent verification

- Xcode 27.2 (27B52), Apple Swift 6.4.2, Swift tools 6.4, Swift 6 mode, package iOS minimum 26.2. `swift test --package-path experiments/sp-04-decimal-precision --scratch-path /private/tmp/sp04-r1-build-20261210`: **5 passed, 0 failed** on macOS, including file-backed tests.
- The unchanged exact implementation source, canonical toolchain and installed iPhone 18 Pro / iOS 27.2 destination justify reusing `/private/tmp/sp04-ios-final-20261209.xcresult`: re-read summary **5 passed, 0 failed/skipped/warnings**, UDID `FCBBE6AC-CE80-49B6-8141-4F7043477565`. No redundant simulator boot or new runtime/device was needed.
- `bash experiments/sp-04-decimal-precision/verify_quality.sh`: checksum-verified SwiftLint 0.65.1 and SwiftFormat 0.64.7, zero findings in two Swift files. `git diff origin/main..HEAD --check`: passed.
- The implementation's `verify_regression.py` contains explicit conditional exits rather than Python `assert`; normal, `python3 -O` and `PYTHONOPTIMIZE=1 python3` all rejected its disposable Double-encoded fixture and confirmed cleanup. A separately authored disposable mutation introduced `Decimal(NSDecimalNumber(decimal: native).doubleValue)` into string encoding; the focused test failed on exact string assertions, without a compilation error, then the fixture was removed. The original PR source remains unchanged.
- PR CI on implementation head `83de623` and review-evidence head `54f24f1` passed. It runs the production app workflow; it does not replace the independently run prototype tests. Post-merge main CI passed.

## Acceptance reassessment

| AC | Result | Independent assessment |
| --- | --- | --- |
| 01 isolated prototype | PASS | Separate package, synthetic values. |
| 02 canonical toolchain | PASS | Versions and macOS/iOS evidence above. |
| 03 Swift 6 strict concurrency | PASS | Swift 6 package compiled on both platforms. |
| 04 exact construction | CONDITIONAL | Critical candidate lexemes exact at construction; arbitrary precision and type-specific validation remain. |
| 05 invalid input detection | PASS | Candidate quantity grammar rejects partial, zero, negative, exponent, excessive scale/range inputs. |
| 06 candidate bounds | CONDITIONAL | High-mantissa product disproves joint exactness without a result policy. |
| 07 exact arithmetic | CONDITIONAL | Simple exact vectors pass, but candidate-range multiplication silently rounds. **Narrower than the initial implementation report's PASS.** |
| 08 arithmetic errors | CONDITIONAL | Status classes observed; `.noError` accompanies repeating-division and high-mantissa multiplication approximations. **Narrower than the initial implementation report's PASS.** |
| 09 intermediate precision | PASS | Mixed addition and independent high-mantissa loss identified. |
| 10 aggregate safety | CONDITIONAL | No market-quote, portfolio-size or result-precision contract. |
| 11 explicit rounding | PASS | Four signed midpoint cases. |
| 12 division/zero | PASS | Terminating, repeating and zero-denominator probes. |
| 13 native Decimal assessment | PASS | Rejected candidate at fresh/reopened boundary. |
| 14 exact tested persistence | PASS | Separate original-value string survived file-backed cycles; full-range production proof pending. |
| 15 fresh context/reopen | PASS | Both exercised independently. |
| 16 serialization | CONDITIONAL | Tested Swift round trips only; cross-consumer numeric JSON unverified. |
| 17 locale-aware input | CONDITIONAL | English/German probes, no production full-consumption localized parser. |
| 18 display separation | PASS | Nonzero truth preserved despite rounded display text. |
| 19 visualization boundary | PASS | Double remains chart-only in intact source. |
| 20 negative/regression | PASS | Independent mutation failed exact assertions; three Python modes clean. |
| 21 production unchanged | PASS | Diff has no app, dependency, persistence config or CI change. |
| 22 reproducible evidence | PASS | Commands, vectors, limitations and reviewed scripts available. |

## Findings and production decision register

No P0 or P1 **prototype defect** remains. The native SwiftData Decimal result is a **rejected candidate**, and would be blocking if chosen for production at the tested values. P2-01 is silent high-mantissa multiplication loss with `.noError` at `DecimalProbe.calculate` / `testBoundsRoundingSerializationAndPresentation`; resolve through M03 independent range and precision policy, exact reference tests and owner approval. P2-02 is an incomplete strict stored-text codec at `DecimalRecord.canonicalText` and the permissive test decode; resolve through M04 validated decoding, corrupt-record recovery and migration. P3-01 was the implementation report's overbroad AC-07/08 PASS wording; this review narrows both to CONDITIONAL and the report was corrected. These findings do not invalidate the tested string persistence feasibility or require substantive prototype changes before this conditional spike can integrate.

| Decision for owner | Evidence and recommendation | Uncertainty / owner decision | Milestone |
| --- | --- | --- | --- |
| Decimal financial truth | Exact tested Decimal input/operations; keep Double chart-only. | Approve domain representation and ingress contract. | M03 |
| Canonical string storage | Exact tested file-backed cycles; native Decimal rejected. | Approve schema only after full-range, migration and corruption proof. | M04 |
| Quantity constraints | `1e-18…1e15`, ≤18 places explored. | Approve or revise bounds after joint result tests. | M03 |
| Acquisition price constraints | Non-negative and `1e12` candidate; high-mantissa product lost digits. | Decide upper/scale limits separately. | M03 |
| Market price constraints | Product requires positive accepted quote; no upper bound. | Decide provider validation and upper/scale limits. | M03/M05 |
| Fractional/significant digits | Tested 18 places; input ranges differ from result capacity. | Set type-specific digits and significant-digit contract. | M03 |
| Arithmetic errors | Overflow/underflow/zero status observed; `.noError` can be inexact. | Decide how each operation detects/reports unacceptable loss. | M03 |
| Intermediate precision | High-mantissa product silently rounded. | Decide wider/result range or explicit rounding policy. | M03 |
| Percentage precision | Repeating quotient observed. | Set denominator handling, percentage scale and rounding. | M03 |
| Rounding policy | Banker's midpoint behavior tested. | Approve financial rounding points and mode. | M03 |
| Aggregate safety | Mixed addition lost tiny value; no quote/portfolio upper limits. | Approve aggregate constraints after property/reference tests. | M03/M04 |
| Strict decode/corruption | Foundation partial parse observed; no codec yet. | Approve validation, migration and recovery design. | M04 |

TG-04, TG-03 and QG-01 remain OPEN. M03 and M04 are unstarted. M04 retains SP-03's actual SwiftData save-failure, committed-data preservation, reopening and recovery obligations. No final numeric or storage decision is made by this review.
