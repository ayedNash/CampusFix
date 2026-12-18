# Phase 3 final acceptance matrix

Use the Pixel 7 Android API 36 baseline where available and synthetic reports from the approved fixtures. Record the app build mode and actual observations. A zero-delay mock can complete before Processing renders. Use the existing controlled test service for timing and failure checks. The standard app has no failure selector.

| ID | Manual check | Expected observation |
| --- | --- | --- |
| F01 | Force-stop and open CampusFix | Home is the cold-launch destination |
| F02 | Submit with blank fields | Both required errors appear and Report stays active |
| F03 | Submit case A or EN01 | Electrical, high, Electrical Maintenance, review false |
| F04 | Submit case B or EN05 | Plumbing, medium, Plumbing Maintenance, review false |
| F05 | Submit case C or EN09 | Facilities, low, Facilities Maintenance, review false |
| F06 | Submit case E or EN10 | Unknown category and priority, unassigned, review true |
| F07 | Submit case D or BM12 in Bahasa Melayu | Plumbing, unknown priority, canonical unit displayed in Malay, review true |
| F08 | Submit case F or MX12 | Electrical, medium, Electrical Maintenance, review false |
| F09 | Rapidly activate Analyze with a controlled delay | Only one active operation and one route |
| F10 | Cancel a controlled pending request or use Android Back | Return to Report, preserve draft, ignore late outcome |
| F11 | Edit Report from a result | Draft preserved and old result cleared |
| F12 | Dismiss then confirm Report Another Fault | Dismissal keeps result and draft. Confirmation clears both fields and the counter. |
| F13 | Use Back to Home, then reopen Report | Existing Home shows, and draft remains on Report |
| F14 | Switch between English and Bahasa Melayu | Interface updates and report text stays intact |
| F15 | Select System, Light and Dark | App applies each appearance |
| F16 | Force-stop after saving locale and theme | Both restore on Home |
| F17 | Save dummy service values, then restart | Configuration is session-only and Test Connection stays disabled |
| F18 | Run a controlled failure and retry | Typed localized message, safe recovery, same report and language |
| F19 | Confirm Reset Settings | English and System restored. Report draft remains within the session. |
| F20 | Launch the release APK and submit case A | Offline mock result appears. Debug preview entry is absent on Report. |

The [completion report](phase_3_completion_report.md) records actual runtime observations for this checkpoint. F01 and F03 passed in the debug and release emulator smoke. F20 passed in the release emulator smoke. F02 and F04–F19 remain **Pending User Verification** for final runtime acceptance. The automated regression suite covers representative cases independently. Comprehensive Phase 2 manual QA remains independently tracked.
