# CampusFix classification contract

Checkpoint 3.2 defines the provisional maintenance routing and the structural checks for a typed `TriageResult`. The pure Dart contract lives in [lib/models/contracts](../lib/models/contracts), with tests in [test/unit/models/contracts](../test/unit/models/contracts).

## Categories and routing

`MaintenanceRoutingTable.assignedUnitFor` uses an exhaustive switch over `FaultCategory`. `isValidAssignment` compares the supplied unit exactly, including case and whitespace. The canonical strings identify provisional logical maintenance units. Official university department names remain subject to group confirmation.

| Category | Canonical assigned unit | Future classification guidance |
| --- | --- | --- |
| `electrical` | `Electrical Maintenance` | Lighting, switches, sockets, wiring, electrical supply, and ceiling fan electrical or operational faults |
| `plumbing` | `Plumbing Maintenance` | Water pipes, leaks from plumbing installations, blocked drains, faulty taps, toilet flushing, and water supply |
| `facilities` | `Facilities Maintenance` | Furniture, doors, windows, building components, damaged flooring or ceiling panels, physical mounting and fitting defects, and provisionally air conditioning operational faults |
| `unknown` | `null` | Insufficient information, unclear or unsupported fault types, conflicting descriptions, and multiple unrelated faults without a clear primary category |

| Reported fault | Category |
| --- | --- |
| Ceiling fan fails to operate | `electrical` |
| Ceiling fan mounting bracket is damaged | `facilities` |
| Toilet light fails to operate | `electrical` |
| Toilet door is broken | `facilities` |
| Water pipe is broken | `plumbing` |
| Water leaks through the ceiling from an unclear source | `unknown` |
| Air conditioner fails to cool | `facilities` (provisional) |
| Air conditioner wiring is damaged | `electrical` |
| Wi-Fi connection is unavailable | `unknown` |

Checkpoint 3.5 uses electrical for air-conditioning faults in the deterministic mock, including operational faults. The table above records the earlier provisional classification guidance. See the [mock service](mock_service.md).

## Priorities and manual review

| Priority | Future classification guidance |
| --- | --- |
| `high` | Apparent immediate safety hazard, serious damage, or major disruption. Examples include exposed live wiring, a burning smell from electrical equipment, major uncontrolled water leakage, and building components at risk of falling. |
| `medium` | Meaningful functional disruption requiring maintenance, with no clearly reported immediate hazard. Examples include failed classroom lights, a continuously leaking tap, a blocked toilet, and a classroom door that fails to operate. |
| `low` | Minor defect with limited disruption and no apparent immediate hazard. Examples include cosmetic damage, minor furniture defects, and loose non-critical fittings. |
| `unknown` | Insufficient information to determine urgency, unclear severity or impact, or an ambiguous report. |

Assess urgency independently of category using facts in the report. Electrical faults can have low urgency, and facilities faults can have high urgency. Preserve uncertainty as `unknown` and avoid inferring unreported hazards.

Either unknown classification requires review. A known category retains its canonical unit when priority is unknown, and an unknown category uses `null` at every priority. With both classifications known, either review value is valid, including `false` at high priority. Potential future review triggers include multiple unrelated faults, conflicting information, uncertain classification, ambiguous severity, and insufficient evidence.

## Validation rules

| Rule | Requirement | Violation |
| --- | --- | --- |
| CR-01 | A known category requires its exact canonical assigned unit. | `incorrectAssignedUnit` |
| CR-02 | An unknown category requires a null assigned unit. | `unknownCategoryRequiresNullUnit` |
| CR-03 | An unknown category requires manual review. | `unknownCategoryRequiresReview` |
| CR-04 | An unknown priority requires manual review. | `unknownPriorityRequiresReview` |
| CR-05 | A known category and known priority permit either review value. | None |
| CR-06 | A summary must contain non-whitespace text. | `emptySummary` |
| CR-07 | A summary must reflect the original report and omit unreported details. | Semantic requirement |
| CR-08 | Invalid results retain their supplied values and expose every applicable violation. | Applicable rules above |

`TriageContract.validate` returns an unmodifiable list of `TriageContractViolation` enum values in assignment, category review, priority review, then summary order. One assignment rule applies per category. An empty list means `isValid` returns true. The enum values carry no report text or configuration. Input remains unchanged.

A typed `TriageResult` may violate the contract. The validator checks structural consistency and summary presence. Verifying factual grounding (CR-07) requires the source report and semantic judgment. The guidelines describe future classification and review behavior. The tests verify structural rules.

### Valid results

| Category | Priority | Assigned unit | Summary | Review |
| --- | --- | --- | --- | --- |
| `electrical` | `high` | Electrical Maintenance | Burning smell reported near an electrical switch. | false |
| `plumbing` | `unknown` | Plumbing Maintenance | A broken water pipe was reported. | true |
| `unknown` | `unknown` | `null` | The fault description is insufficient to determine its type or urgency. | true |
| `facilities` | `low` | Facilities Maintenance | Minor damage to chair upholstery was reported. | true |
| `unknown` | `high` | `null` | A serious safety hazard was reported, but its fault category is unclear. | true |

### Invalid results

Fields omitted in these examples are valid for the given classification.

| Invalid fields | Expected violations |
| --- | --- |
| Electrical assigned to Plumbing Maintenance | `incorrectAssignedUnit` |
| Unknown category assigned to Facilities Maintenance | `unknownCategoryRequiresNullUnit` |
| Unknown category with review false | `unknownCategoryRequiresReview` |
| Unknown priority with review false | `unknownPriorityRequiresReview` |
| Plumbing assigned to `null` | `incorrectAssignedUnit` |
| Empty or whitespace-only summary | `emptySummary` |
| Electrical assigned to `electrical maintenance` | `incorrectAssignedUnit` |
| Unknown category and priority assigned to Electrical Maintenance, with whitespace-only summary and review false | `unknownCategoryRequiresNullUnit`, `unknownCategoryRequiresReview`, `unknownPriorityRequiresReview`, `emptySummary` |

## Localization and preview

Keep category, priority, and assigned unit identifiers canonical. The presentation layer displays Penyelenggaraan Elektrik, Penyelenggaraan Sistem Paip, and Penyelenggaraan Kemudahan in Bahasa Melayu. It displays Not Assigned or Belum Ditugaskan for a null unit. Assignment validation rejects these display labels, empty strings, and the literal string `"null"`. A non-blank English, Malay, or mixed-language summary retains its supplied text.

All six existing debug results use compatible routing and review combinations and have non-blank summaries in both locales. The preview still uses fixed sample data independently of report drafts.

## Future integration

Checkpoint 3.3 decodes structured responses, rejects unsupported identifiers and incorrect field types, and applies this contract after constructing the typed result. Result serialization checks the same contract before encoding. See the [JSON contract](json_contract.md). Future mock services can use the same routing and validation for generated results and fixtures. Phase 4 live AI integration will apply the parser and contract before displaying a response. Automatic classification, semantic review detection, semantic grounding, and actual maintenance dispatch remain outside this checkpoint.
