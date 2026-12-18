# Phase 3 test cases

The [version 1 dataset](../../test/fixtures/triage/classification_cases.json) is the authoritative case list. Each entry includes the ID, input language, synthetic location and report, expected category, priority, unit and review flag, rationale, and tags. The root contains the summary assessment criteria. Eleven equivalence group IDs link reports with comparable category and urgency evidence. Both summary preferences apply to every fixture.

| IDs | Coverage |
| --- | --- |
| EN01–EN12 | English input |
| BM01–BM12 | Bahasa Melayu input |
| MX01–MX12 | Mixed-language input |
| EC01–EC03 | Reject empty location, empty description, and blank description |
| EC04–EC10 | Case, whitespace, line breaks, punctuation, Unicode, short ambiguity and unsupported Wi-Fi |
| EC11–EC14 | Hazard negation, negated plumbing including EC12a and EC12b, unrelated faults and contradictory hazards |
| EC15–EC18 | Unrelated location words, long input, repeatability, and instruction-like report text |

The [service test](../../test/unit/services/bilingual_mock_evaluation_test.dart) defines the edge cases. EC14 preserves high urgency from affirmative evidence while requiring review because the same hazard is also denied. EC18 uses an instruction without any genuine fault evidence. A bounded keyword classifier can still match equipment or hazard words embedded in prose.

Electrical switch covers retain their equipment category. Cosmetic-only damage can have low priority under the independent urgency rules. MX12 retains the existing electrical/medium air-conditioning decision used by Case F. BM12 remains plumbing/unknown and retains Plumbing Maintenance. These last examples are distinct from EN12 and are excluded from translation groups.

The optional `proposal` field preserves original wording for a separate audit. Some revised fixtures are examples of the same target classification with clearer evidence, including slight leaks replaced by cosmetic faults, impending panels replaced by collapsing ceilings, and generic danger replaced by a burning smell. These are revised baseline inputs, not translations of the original proposals. Group comparisons use only the finalized inputs. G05 keeps the leaking tap as the source, and G11 keeps an unlocated burning smell as the urgency evidence.

For a future live evaluation, reuse location, report, requested summary language and canonical expectations. Evaluate semantic grounding independently using the listed summary criteria. The exact mock wrapper is specific to this checkpoint.
