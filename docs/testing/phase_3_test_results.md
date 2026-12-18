# Phase 3 test results

Checkpoint 3.9 evaluated the version 1 fixture without network access. The [machine-readable evidence](evidence/phase_3/classification_evaluation.json) lists independently specified expected fields and the observed fields for each fixture and requested language, plus a separate audit of original proposal wording.

## Finalized baseline

| Measure | Observed |
| --- | ---: |
| Fixtures | 36 total, 12 English, 12 Bahasa Melayu, 12 mixed-language |
| Planned / executed / passed / failed / not run | 72 / 72 / 72 / 0 / 0 |
| Category agreement | 72/72 (100%) |
| Priority agreement | 72/72 (100%) |
| Maintenance assignment agreement | 72/72 (100%) |
| Manual-review agreement | 72/72 (100%) |
| Structured response validity and round trip | 72/72 (100%) |
| Exact template and source preservation | 72/72 (36 English and 36 Malay wrappers) |
| Bilingual equivalence | 11/11 groups, 66 member-language checks |
| Deterministic repeatability | 30/30 outputs across 5 passes, 3 reports and 2 languages |
| Typed service failures | 7/7 identifiers, including both invalid-response scenarios |
| Full Flutter suite | 536 passed, including 105 added tests and 431 prior tests |
| LCOV line coverage | 2,235/2,278 (98.11%) |

Field agreement uses all 72 planned evaluations as denominators. A failed service call earns no field, schema, or summary credit. Mechanical summary checks verify the exact template and unchanged quoted text. Independent summary semantic review is **Not Run**. Coverage counts all line records emitted by Flutter in `coverage/lcov.info`, including any generated localization records. See the [coverage summary](evidence/phase_3/coverage.txt).

All edge checks passed, including invalid domain inputs, negated hazards and leaks, contradictory severity, ambiguous or unsupported faults, long input and instruction-like text. M01–M18 and A–F passed with their established expectations. The controller, concurrency, navigation, failure recovery, preference, localization and Phase 2 widget regressions passed in the full suite.

## Audit of the earlier proposed wording

All 16 revised inputs retain the original proposal in the fixture. Each original was executed once in English summary mode. All produced structurally valid responses, and **0/16** matched all the preliminary target fields. These rows are separate from the 72 baseline evaluations. Units in the audit matched the original proposals where category matched. The review flag follows the observed uncertainty in the table.

| Original proposals | Proposed category and priority | Observed category and priority |
| --- | --- | --- |
| BM04 | plumbing / high | plumbing / unknown |
| BM05, MX05 | plumbing / medium | plumbing / unknown |
| BM06, EN06, MX06 | plumbing / low | plumbing / unknown |
| BM07, EN07, MX07 | facilities / high | facilities / unknown |
| BM08, EN08, MX08 | facilities / medium | facilities / unknown |
| BM11, EN11, MX11 | unknown / high | unknown / unknown |
| EN10 | unknown / unknown | unknown / medium |

The audit distinguishes vocabulary gaps from prioritization ambiguity. The exact wording “not working” in EN10 supplies functional-failure evidence under the existing independent priority rule even when the equipment is unknown. Occasional drips, paraphrased hazard descriptions, and generic danger language need additional policy or vocabulary work before they can become gating mock cases. The finalized fixtures provide explicit evidence and the raw proposal audit remains visible for review.

Three narrow implementation defects were corrected. The electrical switch pattern missed the singular form. The cosmetic matcher missed “minor cosmetic scratches” and an explicit English switch cover. Explicitly denied plumbing phrases such as “no water leakage” and “tiada kebocoran air” incorrectly counted as category evidence. EN03, EN12, MX03, EC12a and EC12b cover the fixes. Existing priorities, routing, air-conditioning policy, and the JSON schema remain in force.

## Commands and evidence

- [Offline dependency resolution](evidence/phase_3/pub-get.txt), [localization generation](evidence/phase_3/gen-l10n.txt), and Dart formatting completed.
- [Flutter analyze](evidence/phase_3/analyze.txt) reported no issues.
- [Flutter test with coverage](evidence/phase_3/tests.txt) passed all 536 tests.
- [Android debug build](evidence/phase_3/build.txt) produced `build/app/outputs/flutter-apk/app-debug.apk`.
- `git diff --check` passed. The source dependency manifests and Android configuration have no content changes.

To regenerate the JSON evidence, run `dart test/support/run_triage_evaluation.dart` from the project root and save its stdout as UTF-8. Manual emulator acceptance, release runtime verification and independent semantic summary review are Not Run for this checkpoint. Comprehensive Phase 2 manual QA remains independently tracked.
