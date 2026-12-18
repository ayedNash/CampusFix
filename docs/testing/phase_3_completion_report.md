# Phase 3 completion report

Checkpoint 3.10 verifies the offline CampusFix workflow for ITT632 Mobile Computing, Option 1. The repository began clean on `main` at `71e4c17`. Checkpoints 3.1–3.9 are present in Git history. Comprehensive Phase 2 manual QA remains independently tracked. The current checkpoint prepares the milestone for user acceptance.

## Architecture and functional audit

| Checkpoints | Verified implementation |
| --- | --- |
| 3.1–3.2 | Pure Dart report and result models, canonical enums, centralized maintenance routing and cross-field validation. Unknown category uses null and either unknown classification requires review. Known assignments remain intact when priority is unknown. |
| 3.3 | Exact five-field JSON schema, typed parser diagnostics, strict types and enums, structural validation and serialization round trips. FaultReport exports only location and report. The standard decoder collapses duplicate keys before schema checks. |
| 3.4–3.5 | Pure Dart service interface with explicit summary language and typed failures. The mock is deterministic, offline, and uses shared routing, serialization and parsing. Controlled failures are test configuration. |
| 3.6 | One constructor-injected controller with immutable state, duplicate suppression, explicit retry, invalidated stale operations, and disposal. Logical cancellation does not terminate the underlying work. |
| 3.7–3.8 | App-owned controller and one dedicated route for processing, results, manual review and errors. Tests cover Edit, confirmed Clear, Home, Settings recovery, cancellation, Android Back, and retained drafts. |
| 3.9 | Independent bilingual fixtures, template checks, equivalence groups, repeatability, edge cases and a separate audit of original proposal wording. |

English and Bahasa Melayu message keys match. Widget tests cover localized report validation, taxonomy and review labels, typed error recovery, System/Light/Dark appearance, narrow viewports, keyboard handling and long summaries with increased text scaling. These are bounded regression tests rather than accessibility certification. Existing tests confirm startup restores preferences on Home, Settings reset removes only the approved keys, and reports and configuration are session-scoped.

## Security, dependencies and hygiene

- Reviewed production Dart entry points, Android manifests, preference and configuration code, tracked branding assets and evidence, and relevant ignore rules. Targeted scans checked tracked files, reachable Git history, and historical paths for common credential indicators and sensitive artifact extensions. No matching high-signal credential indicators or tracked signing artifacts were found. The scan does not certify the absence of every possible secret.
- The preferences service uses only `campusfix.locale` and `campusfix.theme_mode`. Reports, results, runtime service configuration and tokens stay in memory. Token input is masked by default. Diagnostics use typed identifiers. Test Connection stays disabled and the production mock performs no application network requests. The built release APK omits the Android Internet permission. Debug and profile manifests grant it for Flutter tooling.
- The default app selects the normal mock scenario with zero artificial delay. Debug preview is gated by `kDebugMode`. Test-only services and the evaluator live under `test/`. The existing release configuration signs with the debug key for local verification. The APK signature was verified with the SDK's signing tool. See the [artifact audit](evidence/phase_3/final/artifact-audit.txt). Production signing and distribution remain pending.
- The lockfile and dependency manifests have no content changes. Flutter, Material UI, localization, and preference dependencies support current flows. No direct `CupertinoIcons` call was found, but the package is retained in this checkpoint. There were no SDK or Android configuration changes. The only app changes are localized Home and Settings About copy.
- Build output, APKs, coverage, generated local wrappers, caches and local properties are ignored at their current paths. The baseline has no configured remotes or tags. Git reported a permission warning for the user-level ignore file. Checkpoint evidence stays under `docs/testing/evidence/phase_3/final/`.

## Reproduced results

| Check | Status |
| --- | --- |
| 36 fixtures, 12 per input-language group, both summary preferences | Passed, 72 planned, 72 executed, 72 passed, 0 failed or Not Run |
| Category, priority, routing, review, structured validity | Passed, 72/72 each |
| Exact summary wrapper and original source preservation | Passed, 72/72, including 36 requests per summary language |
| Bilingual equivalence and repeatability | Passed, 11/11 equivalence groups and 30/30 repeated outputs |
| Original proposal audit | 0/16 matched every preliminary expectation. Recorded separately as known mock vocabulary and interpretation limitations. |
| M01–M18, A–F, all seven typed failures, controller and workflow regressions | Passed |
| Flutter test with coverage | Passed, 536 tests. LCOV recorded 2,235/2,278 lines hit (98.11%). |
| Flutter version and doctor | Flutter 3.50.3 stable and Dart 3.14.3. Android toolchain passed. Doctor reports Visual Studio missing for Windows desktop, which is outside the Android target. |
| Offline dependency resolution, localization generation, Dart format check, Flutter analyze | Passed. Analysis reported no issues. |
| Debug and release APK builds | Passed with the existing configuration. |

See the [evaluation rows](evidence/phase_3/final/classification_evaluation.json), [coverage methodology](evidence/phase_3/final/coverage.txt), [automated test output](evidence/phase_3/final/tests.txt), [debug build](evidence/phase_3/final/debug-build.txt) and [release build](evidence/phase_3/final/release-build.txt). The 3.9 evidence remains intact. The Home action description and Settings About copy described the current workflow as AI-assisted. The English and Bahasa Melayu wording now describes fault classification and a suggested maintenance unit. The separately labelled planned workflow and existing mock disclosures remain accurate.

## Runtime and acceptance

The final debug and release APKs both launched on the Android 16 API 36 emulator and passed cold Home launch and synthetic Case A, including all five result fields and the mock and no-ticket disclosures. Android Back returned to Report. The preview appeared in debug and was absent in release. This is an ADB-driven smoke run, so the remaining acceptance rows still require user verification. The debug APK was restored after the run. See the [F01–F20 acceptance matrix](phase_3_final_acceptance.md) and the [debug](evidence/phase_3/final/debug-runtime.txt) and [release](evidence/phase_3/final/release-runtime.txt) emulator transcripts. Independent semantic summary review remains Pending User Verification. Classification agreement on synthetic fixtures and LCOV line coverage are distinct measures. Official university maintenance unit names remain subject to group confirmation.

Phase 3 verification evidence and the [Phase 4 handover](../phase_4_handover.md) are ready for user review. Final acceptance and approval to start Phase 4 remain with the user. Suggested commit message is `Phase 3.10: Finalize mock triage implementation and Phase 3 verification`. The proposed annotated tag `v0.3.0-mock-complete` was available when checked. Nothing was staged, committed, tagged, or pushed.
