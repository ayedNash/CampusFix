# CampusFix deterministic mock triage service

Checkpoint 3.5 implements `MockTriageService`, an offline simulation of `TriageService.analyze(FaultReport, language: TriageLanguage)`. Repeated calls with equivalent reports, language, and configuration return equivalent results. The simulation uses fixed bilingual rules and templates. It performs no model inference, network calls, credential access, or storage.

## Implementation files

| File | Responsibility |
| --- | --- |
| `lib/services/mock_triage_service.dart` | Asynchronous service, failure fixtures, routing, serialization, and parsing |
| `lib/services/mock/mock_classification_rules.dart` | Bounded English and Bahasa Melayu phrases |
| `lib/services/mock/mock_fault_classifier.dart` | Normalization, category and urgency rules, and review |
| `lib/services/mock/mock_summary_builder.dart` | Bilingual summary templates |
| `lib/services/mock/mock_triage_scenario.dart` | Explicit scenario configuration |
| `test/unit/services/mock_triage_service_test.dart` | M01–M18, round trips, failures, and delay |
| `test/unit/services/mock/` | Classifier and summary builder tests |

## Categories and normalization

Classification uses only the description. A separate working copy is lowercased and runs of punctuation and whitespace become single spaces. Letters, combining marks, and numbers remain. Rules match bounded words or phrases, so `chair` and `repair` do not match `air`. The original location and description are kept for the summary.

| Category | Sample rule vocabulary |
| --- | --- |
| Electrical | Light, socket, wiring, ceiling fan, air conditioner, lampu, suis, wayar, kipas siling, penyaman udara |
| Plumbing | Pipe, tap, sink, toilet, blocked drain, paip, pili, sinki, tandas, longkang tersumbat |
| Facilities | Chair, window, floor, furniture, kerusi, tingkap, lantai, perabot |

Specific equipment phrases are handled before generic words. Ceiling lights, ceiling fans, lampu siling, and kipas siling count as electrical. Explicit fan mounting-bracket phrases count as facilities. Toilet light and lampu tandas count as electrical, and toilet door and pintu tandas count as facilities. Common prepositional toilet references such as “in the toilet” are treated as context, with exceptions for immediate plumbing indicators such as “blocked” or “bocor.” This checkpoint uses electrical for air-conditioning faults in the mock. The general classification guide records the earlier provisional discussion.

Explicit denials of water leakage in English or Malay are excluded from category evidence. One category with evidence becomes the result. Zero categories or unresolved categories from multiple sources produce `unknown`. Generic damage or repair words and `air` alone do not assign a category. The context rules handle limited phrase patterns and can miss more complex relationships.

## Priority and review

Priority is assessed independently of category in this order.

1. Affirmative hazard phrases give `high`. Examples include sparks, burning smell, exposed live wiring, active flooding, collapsing ceiling, percikan api, bau hangit, banjir, and siling runtuh.
2. Functional failure phrases give `medium`. Examples include not working, leaking continuously, blocked drain, tidak berfungsi, bocor berterusan, and tersumbat.
3. Cosmetic phrases give `low`. Examples include minor scratches, faded paint, calar kecil, and cat pudar.
4. Without a matching urgency phrase, priority is `unknown`.

Direct prefixes such as “no,” “not,” “tiada,” and “tidak berlaku” negate supported hazards. Simple alternatives joined by “or” or “atau” can carry the negation. “Not working” and “tidak berfungsi” remain functional failure indicators. An affirmative hazard elsewhere still takes priority. If the same matched hazard is both affirmed and negated, the result keeps high priority and requires review. The classifier also flags explicit uncertainty cues such as “maybe” and “tidak pasti.”

Either unknown classification or detected contextual uncertainty requires review. Routing uses `MaintenanceRoutingTable`. Unknown category has a null unit, and known category retains its canonical unit even with unknown priority. Official university department names remain subject to group confirmation. See the [classification contract](classification_contract.md).

## Summary and JSON boundary

The English template is `Fault reported at [location]: "[original report]"`. The Bahasa Melayu template is `Kerosakan dilaporkan di [location]: "[original report]"`. Only the wrapper language changes. The quoted source preserves punctuation, Unicode, and line breaks. Long input yields a long summary because the full description is retained.

The service constructs a typed result, encodes it with `TriageResultSerializer.encode` and parses the JSON with `TriageResponseParser.parse`. Both paths reuse `TriageContract`. The same five JSON fields are used. Typed parsing failures are mapped by `TriageFailureMapper`, and diagnostics carry only the service failure and optional parser failure identifiers.

## Scenarios and delay

| Scenario | Outcome |
| --- | --- |
| `normal` | Validated result, including outcomes requiring review |
| `notConfigured` | `notConfigured` |
| `connectionFailure` | `connection` |
| `timeout` | `timeout` |
| `authenticationFailure` | `authentication` |
| `malformedJson` | `invalidResponse` with `malformedJson` diagnostic from the shared parser |
| `invalidContract` | `invalidResponse` with `contractViolation` diagnostic from a valid JSON object with an invalid assignment |
| `serviceUnavailable` | `serviceUnavailable` |
| `unexpectedFailure` | `unexpected` |

Only construction selects the scenario. Normal is the default. The two invalid fixture responses go directly to the parser and are separate from normal serialization. Keep raw reports, summaries, fixture responses, and credentials out of diagnostic output.

`responseDelay` defaults to zero. Positive durations delay completion, and construction rejects negative durations. The timeout scenario is a typed simulated failure. The delay offers no transport timeout enforcement or cancellation. The future controller will own loading, duplicate submissions, user cancellation state, and stale results. The mock is available for injection when integration is authorized. The current debug preview uses its existing fixtures.

## Deterministic examples

Every case also verifies the canonical maintenance unit or null.

| ID | Description | Category | Priority | Review |
| --- | --- | --- | --- | --- |
| M01 | Ceiling lights are not working. | electrical | medium | false |
| M02 | Sparks are coming from the electrical socket. | electrical | high | false |
| M03 | Water is leaking continuously from the pipe. | plumbing | medium | false |
| M04 | A broken pipe is causing active flooding. | plumbing | high | false |
| M05 | Minor scratches on the classroom table. | facilities | low | false |
| M06 | The ceiling is collapsing. | facilities | high | false |
| M07 | Something is wrong. | unknown | unknown | true |
| M08 | Air paip pecah. | plumbing | unknown | true |
| M09 | Kipas siling tidak berfungsi. | electrical | medium | false |
| M10 | Terdapat bau hangit pada suis elektrik. | electrical | high | false |
| M11 | Tandas tersumbat. | plumbing | medium | false |
| M12 | Terdapat calar kecil pada meja. | facilities | low | false |
| M13 | Air conditioner tidak berfungsi. | electrical | medium | false |
| M14 | The light and water pipe are both broken. | unknown | unknown | true |
| M15 | Ada masalah di sini. | unknown | unknown | true |
| M16 | The light is not working, but there is no burning smell. | electrical | medium | false |
| M17 | There is a burning smell. | unknown | high | true |
| M18 | Minor scratches on a chair. | facilities | low | false |

Checkpoint 3.9 adds bilingual evaluation fixtures and reports coverage gaps for the original proposed wording separately. See the [Phase 3 results](testing/phase_3_test_results.md).

These tests cover development heuristics. Vocabulary and context detection are limited, the templates retain the original language of the quoted report, and the priority rules have not been validated for emergency assessment.
