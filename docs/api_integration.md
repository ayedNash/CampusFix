# CampusFix API integration

CampusFix uses the live adapter for normal Report analysis. The deployed gateway is Open WebUI with Ollama over Tailscale. The project owner reported that an authenticated Apidog laptop smoke test used HTTP with model `gemma4:e2b` and returned HTTP 200 with assistant content `OK` in 17.69 seconds. The owner also reported emulator browser reachability. Authenticated Android requests, authentication rejection, structured live classification and different-network tests remain pending. [Live workflow integration](live_workflow_integration.md) · [Phase 4 handover](phase_4_handover.md)

## Request

The adapter appends `/api/chat/completions` to the validated saved base URL and sends one POST with `Authorization: Bearer <api-token>`, `Content-Type: application/json; charset=utf-8` and `Accept: application/json`. The builder accepts a runtime model ID, a `FaultReport` and a `TriageLanguage`. It produces `model`, `messages`, `stream: false` and a configurable `temperature` with provisional default `0`.

The first message has role `system` and contains the versioned prompt. The second has role `user` and its content is a JSON string containing `location`, `report` and `summary_language`. The language code is `en` for English or `ms` for Bahasa Melayu. The builder uses the validated model's edge-trimmed text. JSON serialization preserves internal whitespace, quotes and Unicode. [Prompt details](ai_classification_prompt.md)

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

The adapter loads a new validated saved snapshot for each analysis. It checks the destination before creating a client and rejects redirects. Test Connection is explicitly deferred. Profile and release access require an HTTPS endpoint. Checkpoint 4.9 live verification requires explicit approval. [Secure storage](secure_storage.md) · [Live service architecture](live_service_architecture.md)
