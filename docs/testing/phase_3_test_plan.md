# Phase 3 test plan

Verify deterministic offline triage at the report model, service contract, mock, controller, and Flutter presentation boundaries. Use synthetic reports in English, Bahasa Melayu and mixed language. Run in the existing Windows Flutter and Android SDK environment from the repository root.

- Evaluate the 36 versioned fixtures in both requested summary languages against independently specified category, priority, unit, and review expectations. Require exact five-field serialization, strict parser round trips, and exact source preservation in the current templates.
- Compare 11 groups with the same actionable evidence across input languages. Evaluate five repetitions for three representative reports in both summary languages, alternating order against the same service instance.
- Reject blank domain inputs before service use. Exercise normalization, uncertainty, unsupported categories, scoped negation, conflicting severity and unrelated location keywords at the service boundary.
- Run M01–M18, A–F, all typed failures, parser and controller tests, and the existing UI regression suite. Use controlled futures for cancellation, stale responses and retry. Keep exhaustive dataset evaluation at the service level.
- Run analysis, the full test suite with line coverage, and the Android debug build. Compare English and Malay ARB keys mechanically.
- Keep baseline comparisons, exploratory proposal results, line coverage, and manual acceptance separate. Transport security, live evaluation, actual emergency classification, independent human semantic summary review, and release-runtime verification are outside this automated run.

Acceptance requires all finalized cases and regression tests to pass, with discrepancies to preliminary proposals recorded. Broader wording support and routing-policy changes require separate authorization.
