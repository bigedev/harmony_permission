# harmony_permission

A generic runtime-permission channel for HarmonyOS / OpenHarmony (`harmony_permission`), with HarmonyOS / OpenHarmony platform support. Check and request permissions by name, with permissions typed as an enum instead of a string; the plugin binds no specific permission, so adding one only touches the call site and the host declaration.

> Main README: [README.md](README.md). This file is the HarmonyOS adaptation guide; Chinese version: [README.OpenHarmony_CN.md](README.OpenHarmony_CN.md).

## 1. Installation & Usage

### 1.1 Installation

This package is not published to pub.dev (`publish_to: none`); pull it in via Git or a local path.

**Option 1: Git dependency (recommended)**

```yaml
dependencies:
  harmony_permission:
    git:
      url: https://atomgit.com/oh-flutter/harmony_permission.git
      ref: main
```

**Option 2: Local path dependency**

```yaml
dependencies:
  harmony_permission:
    path: ../harmony_permission
```

Then run:

```bash
flutter pub get
```

### 1.2 Usage Example

`example` is a runnable HarmonyOS demo app — a control panel where a permission is picked and `check` / `request` / `ensure` fired, with results and permission metadata printed live. The layout adapts to width: side by side on wide screens; on phones the controls stay pinned at the top and the result pane takes the rest of the height and scrolls on its own (clearable, selectable):

```bash
cd example
flutter pub get
flutter run -d <ohos-device>        # or flutter build hap --debug
```

The demo host declares `CAMERA` / `MICROPHONE` / `APPROXIMATELY_LOCATION` in `ohos/entry/src/main/module.json5` (all `normal` level `user_grant`, **no ACL needed**, so the dialog shows up on a device right away). ACLs only apply to ACL-restricted permissions, i.e. those in the `受限开放权限` category (`OhosPermission.needsAcl` answers that per entry).

There is also a **negative demo** (in the left column on wide screens, behind the "ACL 演示与说明" dialog from the AppBar on phones): `READ_PASTEBOARD` (`system_basic`, ACL-restricted) is deliberately left undeclared and without an ACL, so the denial path is visible — `check` → `false`, `request` shows no dialog, and reading the clipboard returns empty. The other failure mode — declaring it without the acls in the signing profile — fails at install time (`install failed due to grant request permissions failed`); see `example/README.md` for how to reproduce.

Where the code lives:

- `example/lib/main.dart`: the control panel (one button per API, with an independently scrolling result pane that can be cleared and selected);
- `example/lib/api_walkthrough.dart`: `check` / `request` / `ensure` walkthrough plus metadata reading;
- `example/lib/permissions_browser.dart`: the permission list (filter by category / level / grant mode / since, plus keyword search; tapping a row fills the panel);
- `example/lib/permission_badges.dart`: badge colours and wording shared by the panel and the list;
- `example/lib/pasteboard_permission.dart`: the recommended wrapper for app policy ("which permission this app needs, how to degrade when the channel is absent");
- `example/lib/ensure_quietly.dart`: the three thin wrappers that degrade to `false` / an empty map when the channel is absent (Android / iOS);
- `example/test/widget_test.dart`: widget tests for the panel (channel contract, the wording of the three detail outcomes, clearing the result pane, wide/narrow layout switch, exception fallback), no device needed;
- `example/integration_test/permission_test.dart`: on-device channel smoke test (only the non-prompting `check`).

```dart
import 'package:harmony_permission/harmony_permission.dart';
import 'package:flutter/services.dart';

/// Returns false where the channel is absent (Android / iOS), so call sites stay
/// free of platform branches.
Future<bool> ensureQuietly(OhosPermission permission) async {
  try {
    return await HarmonyPermission.ensure(permission); // granted → true, else ask once
  } on MissingPluginException {
    return false;
  } on PlatformException {
    return false;
  }
}

// Request only on an explicit user action, and only when the data is really missing
final bool granted = await ensureQuietly(OhosPermission.readPasteboard);
```

Three things the plugin cannot do on the host side (missing any one means no grant):

1. Declare the permission in `ohos/entry/src/main/module.json5` under `requestPermissions`; `user_grant` permissions also need `reason` (a string resource) and `usedScene`:

   ```json5
   "requestPermissions": [
     {
       "name": "ohos.permission.READ_PASTEBOARD",
       "reason": "$string:pasteboard_reason",
       "usedScene": { "abilities": ["EntryAbility"], "when": "inuse" }
     }
   ]
   ```

2. ACL-restricted permissions (`availableLevel = system_basic`) require the matching `acls` entry in the signing profile; otherwise installation fails with `install failed due to grant request permissions failed`. Before a public release, also apply for that ACL for the app in AppGallery Connect and declare the data as linked to the user in the privacy label — see [3.3 Permissions](#33-permissions).

No code needed for the dialog: it must attach to an UIAbilityContext, while `FlutterPluginBinding` only hands out the ApplicationContext — the plugin implements `AbilityAware`, so the engine passes the context in when it attaches the UIAbility (works whether the plugin is registered before or after the attach). `EntryAbility` stays untouched.

### 1.3 Demo app

`example/` is a runnable HarmonyOS demo: pick a permission on the left, run `check` / `request` / `ensure`, read the outcome and the official metadata (level / grant mode / category / since / changes) on the right. The 「权限列表」 button next to the picker lays out all 300 permissions with category, level, grant-mode and `since` filters, and hands the pick back to the panel.

| Control panel | Permission list |
| --- | --- |
| <img src="doc/images/example-home.jpeg" width="100%" /> | <img src="doc/images/example-permissions.jpeg" width="100%" /> |

## 2. Features

| Feature | Description | ohos Support |
| --- | --- | --- |
| Check grant status | `HarmonyPermission.check`, backed by `checkAccessTokenSync`, **no dialog** | yes |
| Request grant | `HarmonyPermission.request`, several permissions at once, one aggregated system dialog | yes |
| Check-then-request | `HarmonyPermission.ensure`, no prompt when already granted | yes |
| Tell "denied just now" from "no dialog anymore" | `request` returns `dialogShown` (was a dialog actually shown) and `errorReason` (why the request failed) next to the outcome | yes |
| Permission enum | `OhosPermission`, 300 entries with `level` / `grantMode` / `category` / `since` / official description | yes |
| Lookup by string | `OhosPermission.fromValue('ohos.permission.X')` | yes |
| Dialog needed? | `OhosPermission.needsUserGrant` (`grantMode == PermissionGrantMode.userGrant`) | yes |
| ACL needed? | `OhosPermission.needsAcl` (same as `restricted`: the signing profile must carry `acls`) | yes |
| Android / iOS implementation | None; calls throw `MissingPluginException`, caller degrades | no |

> **Note**: the UIAbilityContext for `request` is supplied by the engine when it attaches the UIAbility; `no_ability_context` only appears when the engine is not attached yet (it fails loudly instead of silently). `system_grant` permissions are granted at install time, so `request` shows no dialog for them.
>
> `request` returns two extra optional details next to the outcome (`dialogShownResults` since API 12, `errorReasons` since API 18, `null` on older systems). They matter because a bare `false` cannot tell three cases apart: the user just denied the dialog, the system no longer shows a dialog at all (the user has to enable it in Settings), or the request itself was invalid (not declared in `module.json5`). Call sites that only need the outcome read `result.granted`.

## 3. Constraints & Limitations

### 3.1 Compatibility

Tested with the following versions:

| Item | Version |
| --- | --- |
| Flutter | 3.41.9+ohos-1.0.2 |
| Dart | 3.11.5 |
| HarmonyOS SDK | 5.0.5(17) (target 26.0.0) |
| IDE | DevEco Studio 26.0.0 |
| Device ROM | 7.0.0.111(SP16C00E111R4P2) |

> The host uses `compatibleSdkVersion` `5.0.5(17)`; how far back a single permission works depends on its `since` field (for example `ohos.permission.READ_PASTEBOARD` is available since API 11).
>
> Device types: `ohos/src/main/module.json5` declares `phone` / `tablet` / `2in1` (phone / tablet / PC).

### 3.2 Dependencies

| Dependency | Version | Description |
| --- | --- | --- |
| `flutter` | bundled with the SDK | used only for `MethodChannel` and `MissingPluginException` |
| `@kit.AbilityKit` | bundled with the SDK | source of `abilityAccessCtrl` on OHOS |
| `@ohos/flutter_ohos` | `file:libs/flutter.har` | declared in `ohos/oh-package.json5`, provides `FlutterPlugin` / `MethodChannel` |

### 3.3 Permissions

The plugin itself declares and requests nothing. Permissions are declared by the **host** in `module.json5`; `user_grant` permissions need `reason` and `usedScene`, and ACL-restricted ones also need `acls` in the signing profile (see items 1–2 in 1.2).

**Two more things before shipping, both done in AppGallery Connect (Huawei developer console):**

- **Apply for the ACL on behalf of the app.** An ACL-restricted permission (e.g. `ohos.permission.READ_PASTEBOARD`) has to be requested for the **app** there; only after approval can a signing profile carry the matching `acls`. A debug profile with the ACL is fine for local runs, but the **release build must use the approved one**. Do not declare the permission before the ACL is approved — declaring without `acls` in the profile makes installation fail with `install failed due to grant request permissions failed`.
- **Declare the privacy label honestly.** In the release submission, the "privacy label" entry must mark the data as **linked to the user** whenever the app really reads user data. Reading the clipboard through this plugin is exactly that — do not hide it to get through review; a declaration that contradicts actual behaviour is rejected or delisted. The `reason` text (why and when the clipboard is read) plus the "ask only on an explicit paste that came back empty" policy from 1.2 is the answer when review asks.

> `needsAcl` follows the docs' `受限开放权限` category (113 entries today), not the number of selectable entries in the AGC "ACL permissions" tab; AGC filters that list by account and app. Use the AGC tab as the source of truth before release.
>
> Neither a missing ACL nor a denied user has to break the feature: degrade as `example/lib/pasteboard_permission.dart` does — `check` / `ensure` return `false`, reading the clipboard falls back to the in-app cache, which behaves exactly like "permission not granted".

## 4. API

### 4.1 OhosPermission (enum)

Generated by `tool/sync_permissions.dart` from Huawei's developer documentation; `lib/src/permissions.g.dart` is not edited by hand. 300 entries; the five category page URLs come from the [Application Permissions](https://developer.huawei.com/consumer/cn/doc/doccenter-capabilities/app-permissions) index.

| Member / method | Type | Description | Default | ohos Support |
| --- | --- | --- | --- | --- |
| `value` | `String` | Permission name, e.g. `ohos.permission.READ_PASTEBOARD` | — | yes |
| `description` | `String` | One-line description from the official docs (empty when unavailable) | `''` | yes |
| `level` | `PermissionLevel` | `normal` / `systemBasic` / `systemCore`; `toString()` returns the raw string | — | yes |
| `grantMode` | `PermissionGrantMode` | `systemGrant` / `userGrant` / `manualSettings`; `toString()` returns the raw string | — | yes |
| `category` | `PermissionCategory` | Official category page; `restricted` means ACL-restricted | — | yes |
| `since` | `int?` | First API level that supports it | `null` | yes |
| `changeNote` | `String?` | The docs' 「变更信息」 text verbatim, `null` when there is no change record | `null` | yes |
| `needsUserGrant` | `bool` | `grantMode == PermissionGrantMode.userGrant` | — | yes |
| `restricted` | `bool` | `category == PermissionCategory.restricted` | — | yes |
| `needsAcl` | `bool` | Same as `restricted`: the signing profile must carry the `acls` entry | — | yes |
| `fromValue(String)` | `OhosPermission?` | Lookup by string, `null` when absent from the enum | — | yes |

The three enums behind those fields (also generated; `toString()` always returns the raw docs string, so output stays `normal` rather than `PermissionLevel.normal`):

| Enum | Members | Notes |
| --- | --- | --- |
| `PermissionLevel` | `normal` / `systemBasic` / `systemCore` | Mirrors `normal` / `system_basic` / `system_core` |
| `PermissionGrantMode` | `systemGrant` / `userGrant` / `manualSettings` | Granted at install / runtime dialog / user enables it in Settings |
| `PermissionCategory` | `openSystemGrant` / `openUserGrant` / `restricted` / `enterprise` / `mdm` | Official category pages; `restricted` is the ACL-restricted one |

**Snapshot base point**: the docs expose no version number for the permission list — the "更新时间" at the bottom of each category page is the only anchor, and the generated file turns it into code:

| Constant | Type | Meaning |
| --- | --- | --- |
| `permissionsDocUpdatedAt` | `Map<PermissionCategory, String>` | The official update time of each category page at scrape time, e.g. `2026-12-08 16:50` |
| `permissionsGeneratedAt` | `String` | When this file was generated (ISO 8601) |

To check whether a vendored copy is current, compare `permissionsDocUpdatedAt` with the page's current "更新时间"; every CHANGELOG entry in this repository records the snapshot it was built from.

### 4.2 Config

Not applicable (the plugin has no configurable options).

### 4.3 Utility class HarmonyPermission

| Method | Returns | Description | ohos Support |
| --- | --- | --- | --- |
| `HarmonyPermission.check(OhosPermission)` | `Future<bool>` | Grant status without a dialog; throws `MissingPluginException` when the channel is missing | yes |
| `HarmonyPermission.request(List<OhosPermission>)` | `Future<Map<OhosPermission, PermissionRequestResult>>` | Requests a set of permissions, results keyed by the input enum, each carrying both outcome and detail: `granted` / `deniedThisTime` (the dialog was shown and denied) / `needsSettings` (no dialog was shown, send the user to Settings) / `invalidRequest` (`code == 2`), plus the raw `code`, `dialogShown` and a typed `errorReason` (see 4.5); an empty list returns an empty map without touching the channel | yes |
| `HarmonyPermission.ensure(OhosPermission)` | `Future<bool>` | Returns `true` when `check` passes, otherwise calls `request` once | yes |

### 4.4 Native method channel

Channel name: `harmony_permission`.

| Method | Description | OHOS implementation | Android implementation |
| --- | --- | --- | --- |
| `check` | argument `permission: String`, returns `bool` | `abilityAccessCtrl.checkAccessTokenSync(tokenId, permission)`; exceptions count as not granted | none (`notImplemented`) |
| `request` | argument `permissions: List<String>`, returns a `List<Map>` in input order, each `{permission, authResult, dialogShown?, errorReason?}` (`authResult`: `0` granted / `-1` denied / `2` invalid request) | `abilityAccessCtrl.requestPermissionsFromUser(uiAbilityContext, permissions)`, plus `response.dialogShownResults` / `response.errorReasons` (the key is omitted when the system does not return it); order follows `response.permissions`, not the input indices; empty names return an empty array, `no_ability_context` when no UIAbility is attached yet | none (`notImplemented`) |
| anything else | — | `notImplemented` | `notImplemented` |

### 4.5 Result types PermissionRequestResult / PermissionErrorReason

`PermissionRequestResult`, one per permission in `request`'s return map:

| Member | Type | Description |
| --- | --- | --- |
| `permission` | `OhosPermission` | Permission name reported by the system |
| `code` | `int` | Raw `authResults` value: `0` granted / `-1` denied / `2` invalid request |
| `dialogShown` | `bool?` | Whether a dialog was actually shown; `null` when the system omits the field (API < 12) |
| `errorReason` | `PermissionErrorReason?` | Why it failed; `null` when the system omits the field (API < 18) |
| `granted` | `bool` | `code == 0` |
| `deniedThisTime` | `bool` | `!granted && dialogShown == true` — the user denied this dialog |
| `needsSettings` | `bool` | `!granted && code == -1 && dialogShown == false` — no dialog anymore, guide the user to Settings |
| `invalidRequest` | `bool` | `code == 2` — the request itself is invalid (undeclared / wrong name) |

`PermissionErrorReason` is a **constant class** rather than an `enum`: if Huawei adds a code later, `fromCode` keeps the information by returning an instance carrying the raw `code` and the message "unknown reason code N".

| Constant | code | `message` |
| --- | --- | --- |
| `ok` | 0 | Request is valid (not the same as granted — check `granted`) |
| `invalidName` | 1 | Permission name has a wrong format or value |
| `notDeclared` | 2 | Not declared in `module.json5`'s `requestPermissions` |
| `preconditionNotMet` | 3 | Precondition not met (so far only location permissions) |
| `privacyNotAgreed` | 4 | The user has not agreed to the privacy statement yet |
| `dialogNotSupported` | 5 | This permission cannot be requested via a dialog |
| `manualSettingsOnly` | 6 | Can only be granted manually in Settings (API 21+) |
| `serviceError` | 12 | System service error, retryable (`retryable == true`) |

> To decide "send the user to Settings", use `needsSettings` instead of combining reason codes yourself — a reason code only explains **why it failed**.

## 5. Other

### Implementation

The Dart side only does three things: turn the enum into a string, invoke the `MethodChannel`, turn the result back. The real decision lives in ArkTS and is delegated entirely to `@kit.AbilityKit`'s `abilityAccessCtrl`: `checkAccessTokenSync` for status, `requestPermissionsFromUser` for the dialog. The plugin keeps no permission whitelist and caches no result.

On OHOS specifically:

- the grant dialog must attach to an **UIAbilityContext**; the plugin implements `AbilityAware` and receives `binding.getAbility().context` in `onAttachedToAbility`, so the host is not involved;
- `check` returns `false` when a tokenId is unavailable (treated as not granted) instead of throwing — a missing context does not crash it;
- `request` distinguishes "empty input" (returns an empty array) from "no context" (`no_ability_context`), so a wiring mistake is never disguised as a user denial;
- grant results travel as `0` / `-1`, matching `abilityAccessCtrl`'s own codes, and land in `PermissionRequestResult` on the Dart side (`granted` is `code == 0`);
- `request` also forwards `dialogShownResults` / `errorReasons` as they are. ArkTS stays judgment-free — `deniedThisTime` / `needsSettings` are decided on the Dart side, so adding protocol fields later does not touch call sites.

### Project structure

```
harmony_permission/
├── lib/
│   ├── harmony_permission.dart          # public entry: HarmonyPermission (channel wrapper)
│   └── src/permissions.g.dart        # generated: OhosPermission enum
├── example/                          # runnable HarmonyOS demo app
│   ├── lib/
│   │   ├── main.dart                 # control panel: check / request / ensure
│   │   ├── api_walkthrough.dart      # walkthrough + metadata reading
│   │   ├── permissions_browser.dart  # permission list: filter / search / fill the panel
│   │   ├── permission_badges.dart    # badge colours and wording shared by panel and list
│   │   ├── ensure_quietly.dart       # wrappers that degrade to false
│   │   └── pasteboard_permission.dart  # recommended app-side wrapper
│   ├── test/widget_test.dart         # channel-contract unit tests (no device)
│   ├── integration_test/permission_test.dart  # on-device channel smoke test
│   ├── ohos/                         # demo host project (CAMERA etc. declared)
│   ├── pubspec.yaml                  # depends on this package by path
│   └── analysis_options.yaml
├── tool/sync_permissions.dart        # scrape official docs and generate the enum
├── test/permissions_test.dart        # enum consistency and field checks
├── test/request_test.dart            # request channel contract and the three states
├── test/check_ensure_test.dart       # check / ensure channel contract and short-circuit branches
├── test/architecture/
│   ├── channel_contract_test.dart    # static comparison of channel and field names across Dart / ArkTS
│   └── no_signing_material_test.dart # commit gate: staged build profiles must not carry signing material
├── doc/
│   ├── ADAPTATION_BLOG.md            # implementation write-up: decisions, code mapping, failure modes
│   └── images/                       # demo app screenshots (referenced by 1.3)
├── analysis_options.yaml             # flutter_lints + excludes ohos/ and other non-Dart artifacts
└── ohos/
    ├── src/main/ets/components/plugin/
    │   └── HarmonyPermissionPlugin.ets  # native plugin implementation
    ├── src/main/module.json5         # HAR module config
    ├── index.ets                     # module entry
    ├── oh-package.json5              # package config
    └── build-profile.json5           # build config
```

### Native method mapping

| Method | OHOS implementation | Android implementation |
| --- | --- | --- |
| `check` | `HarmonyPermissionPlugin.ets` → `abilityAccessCtrl.checkAccessTokenSync` | none |
| `request` | `HarmonyPermissionPlugin.ets` → `abilityAccessCtrl.requestPermissionsFromUser` | none |

### OHOS adaptation notes

This plugin's OHOS port mainly did the following:

1. **Native plugin** (`HarmonyPermissionPlugin.ets`):
   - the channel name is the single segment `harmony_permission`;
   - `AbilityAware`: `onAttachedToAbility` reads the `UIAbilityContext` from `AbilityPluginBinding.getAbility().context`, `onDetachedFromAbility` clears it — used by `requestPermissionsFromUser`;
   - arguments are read as string / string array, invalid ones answer `result.error`, unknown methods answer `notImplemented`.

2. **Dart layer** (`harmony_permission.dart` / `permissions.g.dart`):
   - three static methods `check` / `request` / `ensure`, with `request` mapping the ordered results back onto the enum keys;
   - the 300-entry permission enum is generated; level, grant mode and category are enums, and the first API level is taken from the official docs.

3. **Other adaptation points** (`tool/sync_permissions.dart`):
   - Huawei's doc center is an Angular SPA, so the script renders pages with local Chrome and reads the DOM;
   - it fails when description coverage is too low, rather than emitting enums without descriptions.

### References

- [HarmonyOS permission list](https://developer.huawei.com/consumer/cn/doc/doccenter-capabilities/app-permissions)
- [requestPermissionsFromUser](https://developer.huawei.com/consumer/cn/doc/harmonyos-references/js-apis-abilityaccessctrl)
- [HarmonyOS Flutter adaptation guide](https://atomgit.com/cpf-flutter/flutter_flutter)

## 6. Known Issues

- OHOS only. Calls throw `MissingPluginException` on Android / iOS, so the caller has to degrade (see `example/lib/pasteboard_permission.dart`).
- The permission enum is a documentation snapshot (2026-12-08, 300 entries). Re-run `dart run tool/sync_permissions.dart` when Huawei adds permissions or revises the pages; a level / grant mode / category the generator does not know makes it fail before writing, and a one-line mapping fixes it.
- Not published to pub.dev (`publish_to: none`) and no standalone git tag.
- When several permissions are requested at once the system shows one aggregated dialog; how to group them is a host decision, not something the plugin does.

## 7. License

This project is released under the MIT license; see the [LICENSE](LICENSE) file.
