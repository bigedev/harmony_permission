# Changelog

Notable changes to this package, by package version (the `version` in `pubspec.yaml`).

HarmonyOS adaptation releases are versioned separately and tracked in
[CHANGELOG.OpenHarmony.md](CHANGELOG.OpenHarmony.md); this file stays the entry point for
anyone who just wants to know what the package does today.

## 0.1.1 - 2026-12-08

* Refresh the generated permission snapshot from Huawei's `doccenter-capabilities` category pages: 300 entries (33 added, none removed), with the restricted, enterprise and MDM pages pinned to 2026-12-08 16:50.

## 0.1.0 - 2026-11-15

* Initial release: `HarmonyPermission.check` / `request` / `ensure` over the
  `harmony_permission` MethodChannel, backed by `abilityAccessCtrl`.
* `HarmonyPermission.request` returns a `PermissionRequestResult` per permission: `granted` plus
  `dialogShown` and a typed `errorReason`, so a host can tell "the user just denied" from "no
  dialog anymore — go to Settings" without a second call. Call sites that only need a bool read
  `result.granted`.
* `OhosPermission` enum with 267 permissions (value, official description, level, grant mode,
  category, first API level, change note), generated from Huawei's permission docs by
  `tool/sync_permissions.dart`. `level` / `grantMode` / `category` are typed enums whose
  `toString()` returns the raw docs string; `needsAcl` marks the ACL-restricted ones;
  `changeNote` keeps the docs' per-permission change history.
* `permissionsDocUpdatedAt` / `permissionsGeneratedAt` pin the snapshot to the official
  "更新时间" of each docs page, so a host can check whether the vendored copy is current.
* Host-side prerequisites are part of the contract: declaration in `module.json5` and the ACL in
  the signing profile. The UIAbilityContext the dialog needs is acquired automatically through
  `AbilityAware`; hosts do not inject it.
* Example: runnable HarmonyOS demo app under `example/` (control panel over
  `check` / `request` / `ensure`, with `example/ohos` declaring the demo
  permissions, plus a negative demo of an undeclared ACL-restricted permission
  such as `READ_PASTEBOARD`); `example/lib/api_walkthrough.dart` is the read-only
  walkthrough, `example/lib/permissions_browser.dart` lists all 267 permissions with
  filters and fills the panel on a row tap, and `example/lib/pasteboard_permission.dart`
  is the recommended app-side wrapper.
