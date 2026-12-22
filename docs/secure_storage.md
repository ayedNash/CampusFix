# CampusFix secure runtime configuration

Checkpoint 4.5 persists validated service configuration while the app continues to use mock triage. Startup reads language, appearance and saved service configuration before showing Home. Service reads have a three-second limit. Missing records yield **Not Configured**. Incomplete, invalid or inaccessible records yield localized recovery guidance in Settings. A complete pair yields **Configured — Not Tested**.

## Storage ownership

| Backend | CampusFix key | Contents |
| --- | --- | --- |
| SharedPreferencesAsync, Android DataStore | `campusfix.service.configuration` | One record with normalized base URL, model identifier and revision |
| Flutter Secure Storage, Android Keystore-backed encryption | `campusfix.service.api_token` | Token bound to the same URL, model and revision |
| SharedPreferencesAsync, Android DataStore | `campusfix.locale`, `campusfix.theme_mode` | Language and appearance |

The single preferences record groups both non-secret fields in one write. Secret data is written only through the secure storage service. The app retains the validated snapshot and editable draft in memory while running. Draft edits, reports, triage results and connection status are session state. Errors carry fixed identifiers. The app has no plaintext fallback or API calls.

The project resolves `flutter_secure_storage` **11.2.0**. The installed package's Android Gradle file and Flutter's default both set API 24 as the minimum. The secure storage service uses the package's standard Android ciphers, the dedicated `CampusFixCredentials` namespace, and disables automatic deletion on storage errors. Android legacy backup, cloud backup and device transfer rules exclude the namespace's data, wrapped-key and configuration preference files. Other backup rules remain at Android defaults. A restored non-secret record without its credential requires reconfiguration. [Package documentation](https://pub.dev/packages/flutter_secure_storage/versions/11.2.0) · [Android backup rules](https://developer.android.com/identity/data/autobackup)

## Save, recovery and reset

The existing validation handles absolute HTTP and HTTPS base URLs, host and port checks, deployment paths and trailing slash normalization. It rejects user information, queries, fragments and full completion endpoints. Tokens must be non-blank with no internal whitespace or control characters. A trimmed model identifier preserves case and tags. The same validator checks restored records.

The repository serializes whole operations. A save writes metadata and then the matching secure credential, and checks both records before reporting success. A revision identifies the exact pair. Restore requires matching revisions, URL and model, plus validation of the three settings. An interruption can leave a mismatched pair, which the app rejects on startup. The two backends provide no shared atomic transaction.

When an operation fails, the repository attempts to restore and verify the previous records. If that fails, it invalidates the session's saved configuration and attempts to clear the non-secret record. A storage outage can also prevent that cleanup. Retry Reset Settings or replace the configuration when storage is accessible. The Android plugin acknowledges SharedPreferences updates through its normal API, so read-back does not establish crash-proof disk durability.

Changing the normalized base URL while retaining the saved token requires explicit approval for the displayed destination. Cancel preserves the saved configuration and keeps the draft for editing. Entering another token or changing only the model avoids the reuse prompt. Save and reset close the token reveal state. A changed configuration has no connection verification state.

Confirmed reset clears the two owned service records and the language and theme preference keys. Reset clears draft and saved configuration in memory and restores English and System. The current report draft survives. Both backends are attempted, with localized retry guidance after a partial reset. The app deletes the owned credential record through the storage API. Physical erasure and protection on a compromised device are outside this guarantee.

## Verification

All 598 Flutter tests passed, including injected-store cases for storage failures, interrupted writes, rollback, serialization, startup restoration, credential reuse confirmation and reset. Static analysis and the Android debug build passed. These automated tests exercise application behavior. Android persistence and encryption rely on the installed platform implementation.

On the Android 16 API 36 emulator, a temporary profile saved dummy configuration, displayed **Configured — Not Tested**, and kept **Test Connection** disabled. The DataStore and secure preference files contained their expected records without the plaintext dummy token. A force-stop and relaunch opened Home and restored the saved address and model. The device-level reset and destination-change checks remain pending after intermittent emulator disconnects. Automated tests cover both paths. Device transfer and cloud backup restoration remain untested.

On an Android test device, use a reserved example address, a dummy token and a dummy model.

1. Save the configuration. Confirm the token is masked, status shows **Configured — Not Tested**, and **Test Connection** is disabled.
2. Force-stop the app and relaunch. Confirm Home opens first and Settings restores the address and model with the token masked.
3. Change the address while keeping the token. Cancel the confirmation and verify that a further restart restores the previous address.
4. Confirm **Reset Settings**. Verify that the current report remains in the same process. Force-stop and relaunch again. Confirm English/System, empty service fields and **Not Configured**.

The Checkpoint 4.6 adapter loads the repository per analysis and uses one validated snapshot throughout the operation. An unsaved form edit, later reset or later save does not redirect an already-running request. Further API authentication, Android service reachability, structured live classification and different-network checks remain deferred. [Live service architecture](live_service_architecture.md) · [Phase 4 handover](phase_4_handover.md)
