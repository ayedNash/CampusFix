# CampusFix API integration

Checkpoint 4.4 prepares pure Dart request and response handling. The app uses offline mock triage. The deployed gateway is Open WebUI with Ollama over Tailscale. The project owner reported that an authenticated laptop smoke test used HTTP with model `gemma4:e2b` and returned HTTP 200 OK in 17.69 seconds. This is one observed response time. Further authentication checks, Android connectivity, structured live classification and different-network tests remain deferred. [Phase 4 handover](phase_4_handover.md)

## Request

The planned transport sends `POST /api/chat/completions` with `Authorization: Bearer <api-token>` and `Content-Type: application/json`. The builder accepts a runtime model ID, a `FaultReport` and a `TriageLanguage`. It produces `model`, `messages`, `stream: false` and a configurable `temperature` with provisional default `0`.

The first message has role `system` and contains the versioned prompt. The second has role `user` and its content is a JSON string containing `location`, `report` and `summary_language`. The language code is `en` for English or `ms` for Bahasa Melayu. The builder uses the validated model's edge-trimmed text. JSON serialization preserves internal whitespace, quotes and Unicode. The runtime transport will supply credentials in the request header. [Prompt details](ai_classification_prompt.md)

## Response

```json
{
  "id": "synthetic-completion",
  "choices": [
    {
      "finish_reason": "stop",
      "message": {
        "role": "assistant",
        "content": "{\"category\":\"electrical\",\"priority\":\"medium\",\"assigned_unit\":\"Electrical Maintenance\",\"summary\":\"The light in Block A has stopped working.\",\"needs_review\":false}"
      }
    }
  ]
}
```

The envelope parser requires an object and a non-empty `choices` array. It reads the first choice's `message.content` as a non-blank string and accepts additional envelope metadata. A present `finish_reason` must be `stop`. Explicit truncation, null or any other finish reason yields `invalidResponse`.

The existing `TriageResponseParser` validates the content as received. It requires exactly five fields, canonical string enums for `category` and `priority`, the canonical string or JSON null for `assigned_unit`, a non-blank string for `summary`, and a JSON boolean for `needs_review`. It checks routing and mandatory review before returning `TriageResult`. Malformed JSON and Markdown-wrapped content are rejected. Expected failures expose predefined diagnostic identifiers only. Automated tests verify structure and cross-field rules. Summary grounding and language require live evaluation. [JSON contract](json_contract.md)

## Next checkpoint

Checkpoint 4.5 restores validated service settings at startup and binds the securely stored token to its saved destination. The future adapter should consume the validated saved snapshot. Never use an unsaved Settings draft as a credential source. Keep credentials and production host addresses out of source, shared examples, logs and screenshots. Checkpoint 4.6 requires explicit approval for the live service adapter and HTTP transport. Test Connection remains disabled until Checkpoint 4.7. [Secure storage](secure_storage.md)
