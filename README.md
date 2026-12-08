# harmony_permission

A generic runtime-permission channel for HarmonyOS / OpenHarmony, for Flutter plugins.

Ask for a permission by name and get its outcome: granted or not, whether the system dialog was actually shown, and why the request failed. Permissions are typed as an enum (`OhosPermission`) instead of a string, so a typo is a compile error and a name the official docs do not list cannot be requested. The plugin binds no specific permission — adding one touches the call site and the host declaration only.

| Platform | Status |
| --- | --- |
| ohos (HarmonyOS / OpenHarmony) | yes — the only implementation |
| android / ios | no — calls throw `MissingPluginException`, callers degrade |

## Quick start

```yaml
dependencies:
  harmony_permission:
    git:
      url: https://atomgit.com/oh-flutter/harmony_permission.git
      ref: main
```

```bash
flutter pub get
```

## Usage

```dart
import 'package:flutter/services.dart';
import 'package:harmony_permission/harmony_permission.dart';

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

## Host requirements

None of these can be done from Dart — miss any one and the permission is never granted:

1. Declare it in `ohos/entry/src/main/module.json5` under `requestPermissions`; `user_grant` permissions also need `reason` (a string resource) and `usedScene`.
2. ACL-restricted permissions (`availableLevel = system_basic`) need the matching `acls` in the signing profile, otherwise installation fails.
3. Ship it correctly: ask AppGallery Connect (Huawei developer console) for the ACL **for the app** before release — only an approved one can appear in the release signing profile, and declaring the permission without it fails installation. In the release submission, the privacy label entry must mark the data as **linked to the user** when the app really reads user data; reading the clipboard is user data, and a declaration that contradicts actual behaviour gets rejected or delisted.

The dialog itself needs no host code: the plugin is `AbilityAware`, so the engine hands it the UIAbilityContext when the ability attaches.

## API at a glance

| Call | Returns | Notes |
| --- | --- | --- |
| `HarmonyPermission.check(p)` | `Future<bool>` | No dialog |
| `HarmonyPermission.request([p…])` | `Future<Map<OhosPermission, PermissionRequestResult>>` | One aggregated system dialog, results keyed by input; each result gives the outcome plus `dialogShown` / typed `errorReason`, so it tells "user just denied" from "no dialog anymore, go to Settings" |
| `HarmonyPermission.ensure(p)` | `Future<bool>` | `check`, then `request` once if denied |
| `OhosPermission` | 300 entries | `value` / `description` / `level` / `grantMode` / `category` / `since` / `changeNote`, plus `fromValue` / `needsUserGrant` / `restricted` / `needsAcl` |
| `permissionsDocUpdatedAt` | `Map<PermissionCategory, String>` | Official update time of each category page at scrape time — the version anchor for the snapshot |

## Example app

`example/` is a runnable HarmonyOS demo: pick a permission, run `check` / `request` / `ensure` on the left, read the outcome and the official metadata on the right. The button next to the picker opens a searchable list of all 300 permissions, filterable by category, level, grant mode and `since`, and hands the pick back to the panel.

| Control panel | Permission list |
| --- | --- |
| <img src="doc/images/example-home.jpeg" width="100%" /> | <img src="doc/images/example-permissions.jpeg" width="100%" /> |

## Documentation

- HarmonyOS adaptation guide: [English](README.OpenHarmony.md) · [中文](README.OpenHarmony_CN.md)
- Changelog: package versions in [CHANGELOG.md](CHANGELOG.md), HarmonyOS adaptation versions in [CHANGELOG.OpenHarmony.md](CHANGELOG.OpenHarmony.md)
- Implementation write-up (Chinese): [doc/ADAPTATION_BLOG.md](doc/ADAPTATION_BLOG.md) — why `AbilityAware`, Android-vs-OHOS code mapping, common failure modes
- Example: `example/` is a runnable HarmonyOS demo app (control panel over `check` / `request` / `ensure`); `example/lib/api_walkthrough.dart` is the read-only API walkthrough and `example/lib/pasteboard_permission.dart` the recommended app-side wrapper

## License

MIT — see [LICENSE](LICENSE).
