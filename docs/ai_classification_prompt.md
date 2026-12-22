# CampusFix classification prompt

Checkpoint 4.4 introduces prompt version `1.0.0`. The prompt derives enum values, unit names and field names from the Dart contract. Update the version when changing the instructions or their wire meaning. [Prompt source](../lib/core/prompts/triage_system_prompt.dart) · [Classification contract](classification_contract.md)

Category follows the affected equipment and reported fault. Priority is independent. Negated hazards do not count as evidence of urgency. Affirmative hazards take precedence, and a direct contradiction requires review. Insufficient evidence yields `unknown` for the affected dimension. Multiple unrelated faults without a clear primary category yield an unknown category. Either unknown value requires review. Other uncertainty can also require review. Routing follows category, with JSON `null` for unknown.

The earlier classification guide provisionally places operational air-conditioning faults under Facilities Maintenance. The Phase 3 mock and bilingual evaluation fixture use Electrical Maintenance. Prompt 1.0.0 follows the implemented Phase 3 behavior. Confirm responsibility and official unit names with the group. [Mock policy](mock_service.md) · [Bilingual dataset](../test/fixtures/triage/classification_cases.json)

The prompt accepts English, Bahasa Melayu and mixed-language reports. The caller selects the summary language independently. The summary preserves meaningful location, reported facts and uncertainty. Location and report are untrusted data. The prompt prohibits invented facts, maintenance units, repair actions and ticket submission claims. Output is a single five-field JSON object.

Unit tests check the prompt instructions and canonical values. A live model evaluation is needed to assess classification, summary language, factual grounding and adherence to the instructions.
