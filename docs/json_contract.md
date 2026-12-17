# CampusFix JSON contract

Checkpoint 3.3 defines the format that future mock and live services will use to exchange report inputs and triage results. The Dart code uses `dart:convert` and works independently of the UI and transport.

## Report payload

`FaultReport.toJson()` in `lib/models/fault_report.dart` returns exactly two required strings. The constructor trims surrounding whitespace and rejects blank values. Internal spaces, line breaks, punctuation, and Unicode are preserved. Use `jsonEncode(report.toJson())` to encode this payload.

```json
{"location":"Blok B, aras 2","report":"Air bertakung di bawah singki."}
```

This object represents report data. The future transport will supply any HTTP envelope and runtime service configuration. Report deserialization and draft restoration are outside this checkpoint.

## Triage response

| Required key | JSON type | Accepted values |
| --- | --- | --- |
| `category` | String | `electrical`, `plumbing`, `facilities`, `unknown` |
| `priority` | String | `low`, `medium`, `high`, `unknown` |
| `assigned_unit` | String or null | Exact canonical unit for a known category, JSON `null` for an unknown category |
| `summary` | String | Non-blank text grounded in the source report |
| `needs_review` | Boolean | Either value for known category and priority. `true` if either is unknown. |

All five keys are required, including `assigned_unit` when its value is null. Electrical, plumbing, and facilities map to Electrical Maintenance, Plumbing Maintenance, and Facilities Maintenance, respectively. The [classification contract](classification_contract.md) defines the provisional routing and review rules. Official department names remain subject to group confirmation. Use the canonical lowercase identifiers and exact English unit strings internally. Localized unit labels are for display.

```json
{"category":"electrical","priority":"high","assigned_unit":"Electrical Maintenance","summary":"A burning smell was reported near an electrical switch.","needs_review":false}
```

```json
{"category":"unknown","priority":"unknown","assigned_unit":null,"summary":"Insufficient information to determine the fault type or urgency.","needs_review":true}
```

Removing `assigned_unit` from the second example produces `missingField`. Replacing null with the string `"null"` produces `contractViolation`. In the first example, using `"HIGH"` produces `unsupportedPriority`, using `"false"` produces `invalidFieldType`, and adding another field produces `unexpectedField`.

## Validation and failures

`TriageResponseParser.parse` in `lib/core/parsing/triage_response_parser.dart` accepts one raw JSON object with optional surrounding JSON whitespace. It rejects code fences, surrounding prose, concatenated objects, double-encoded strings, and malformed JSON without attempting repair.

Validation stops at the first failing stage. Property order in the input has no effect.

1. Reject a blank response, decode with `jsonDecode`, and require an object root.
2. Check required keys in schema order as listed above, then reject extra keys.
3. Check types in the same order, with no coercion.
4. Match enum names exactly, category before priority. `unknown` is valid. Unsupported, translated, case-changed, or padded values are rejected.
5. Construct the typed result with the original summary and run `TriageContract`. Carry all applicable contract violations in their existing order.

| Failure identifier | Meaning |
| --- | --- |
| `emptyResponse` | No text or whitespace only |
| `malformedJson` | JSON decoding failed |
| `invalidRootType` | JSON root was an array, string, number, Boolean, or null |
| `missingField` | Required canonical key was absent |
| `unexpectedField` | At least one additional key was present |
| `invalidFieldType` | A field used a type outside the schema |
| `unsupportedCategory` | Category string was outside the canonical enum |
| `unsupportedPriority` | Priority string was outside the canonical enum |
| `contractViolation` | Typed result failed structural domain checks |

`TriageParseException` stores a typed failure, an optional canonical field identifier, and an unmodifiable list of typed violations. Diagnostics contain only those identifiers. The exception discards the decoder's original `FormatException` and its source text. Keep report payloads, raw model responses, credentials, and authorization headers out of logs and persistence.

Standard Dart `jsonDecode` exposes a decoded object whose keys are already collapsed. The schema check therefore cannot reliably detect duplicate JSON members. Structural validation also cannot establish factual summary grounding or classification accuracy.

## Serialization and service boundary

`TriageResultSerializer.encode` in `lib/core/parsing/triage_result_serializer.dart` validates `TriageContract` before encoding the exact five fields. An invalid typed result throws the same typed `contractViolation` and emits no JSON. Round-tripping preserves all five fields, including actual JSON null and Boolean values and English, Bahasa Melayu, and mixed-language summaries with Unicode and line breaks.

A future mock service can encode validated typed results and pass that JSON through the same parser. The future live transport will extract the string at `choices[0].message.content` and pass it to `TriageResponseParser.parse`. The service boundary maps `TriageParseException` to `TriageServiceFailure.invalidResponse` using `lib/services/triage_failure_mapper.dart`. Only the typed parser failure identifier crosses that boundary. Envelope extraction, authentication, streaming, HTTP handling, and UI error mapping remain separate work. See the [service contract](service_contract.md).
