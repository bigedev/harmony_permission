# CHANGELOG.OpenHarmony

<!--
This file records version changes of the HarmonyOS / OpenHarmony (ohos) adaptation.
`harmony_permission` has no upstream plugin and no separate port version: OHOS is
its first and only implementation, so one version line covers both.

Every release below corresponds to a git tag equal to the package version in
`pubspec.yaml` (e.g. `0.1.0`).

Rules:
- Newest version block goes on top.
- Heading format: ## {version} - {YYYY-MM-DD} (date from the annotated git tag)
- Entries start with "* " and are written in English; derive them from the adaptation commits.
-->

## 0.1.1 - 2026-12-08

> Permission snapshot: Huawei docs of 2026-09-09 / 2026-11-11 / 2026-12-08 (300 entries); the per-page update times are exposed as `permissionsDocUpdatedAt`.

* Refresh the generated `OhosPermission` enum from 267 to 300 entries (33 added, none removed) after switching the generator to the `doccenter-capabilities` category pages linked from the [Application Permissions](https://developer.huawei.com/consumer/cn/doc/doccenter-capabilities/app-permissions) index; the restricted, enterprise and MDM pages are pinned to 2026-12-08 16:50.
* Update `tool/sync_permissions.dart` to accept dotted permission names (`kernel.*`, `vehicle.*`, `atomicService.*`, `sec.*`) both when scraping the docs and when deriving Dart enum member names.

## 0.1.0 - 2026-11-15

> Permission snapshot: Huawei docs of 2026-09-09 / 2026-11-11 / 2026-11-13 (267 entries); the per-page update times are exposed as `permissionsDocUpdatedAt`.

* Add OpenHarmony (ohos) support for runtime permission requests: `check` / `request` / `ensure` over the `harmony_permission` MethodChannel, backed by `abilityAccessCtrl` (`checkAccessTokenSync` and `requestPermissionsFromUser`).
* Add the generated `OhosPermission` enum (267 permissions scraped from Huawei's permission docs) carrying `value` / `description` / `level` / `grantMode` / `category` / `since`, plus `fromValue` / `needsUserGrant` / `restricted` / `needsAcl`. `level`, `grantMode` and `category` are typed enums (`PermissionLevel` / `PermissionGrantMode` / `PermissionCategory`) whose `toString()` returns the raw docs string, so a new value from Huawei fails generation instead of silently becoming an empty string.
* Acquire the UIAbilityContext automatically through `AbilityAware` (no host-side injection); `request` answers `no_ability_context` only when the engine has not attached a UIAbility yet.
* Add a runnable `example/` HarmonyOS app (control panel over `check` / `request` / `ensure`) with `example/ohos` declaring the demo permissions, plus channel-contract unit tests and an on-device integration test; the API walkthrough and the recommended app-side wrapper live in `example/lib/`. The panel adapts to width (side-by-side on wide screens, pinned controls plus an independently scrolling, clearable result pane on phones) and colour-codes each result (granted / warning / error).
* Add `analysis_options.yaml` (`flutter_lints`) to the package and the example, and publish metadata (`homepage` / `repository` / `issue_tracker` / `documentation` / `license`) to `pubspec.yaml`.
* Add `doc/ADAPTATION_BLOG.md`: the implementation write-up (contract-first design, `AbilityAware` instead of host injection, Android-vs-OHOS code mapping, common failure modes).
* Record the official snapshot base point: `permissionsDocUpdatedAt` maps each `PermissionCategory` to the "更新时间" of its docs page and `permissionsGeneratedAt` holds the generation time, so a host can tell whether the vendored copy is still current; per-permission `changeNote` carries the docs' "变更信息" text (null when there is none). The generator now fails when a page has no update time or a field value it does not know.
* Add a negative demo for ACL-restricted permissions: `ohos.permission.READ_PASTEBOARD` (`system_basic`) stays undeclared and without acls, so the example shows the denial path (`check` → `false`, `request` shows no dialog, clipboard read returns empty); the install-time failure mode (declared but no acls) is documented instead of reproduced.
* Add `tool/sync_permissions.dart` to regenerate the permission enum from the official docs, and `test/permissions_test.dart` for enum consistency.
* `HarmonyPermission.request` returns a `PermissionRequestResult` per permission: the channel method `request` answers a `List<Map>` carrying `authResult` plus `dialogShownResults` (API 12+) and `errorReasons` (API 18+), so hosts can tell "the user just denied the dialog" (`deniedThisTime`) from "the system no longer shows a dialog, send the user to Settings" (`needsSettings`) or "the request itself is invalid" (`invalidRequest`). One call covers both the outcome and the reason.
* `PermissionRequestResult.errorReason` is a `PermissionErrorReason` constant (`ok` / `invalidName` / `notDeclared` / `preconditionNotMet` / `privacyNotAgreed` / `dialogNotSupported` / `manualSettingsOnly` / `serviceError`, plus `retryable`) rather than a bare code; unknown codes keep their raw value in an ad-hoc instance instead of being dropped.
* Add `test/request_test.dart` (channel contract + the three outcomes, including the old-system case where `dialogShownResults` is absent) and a `request` button in the example that prints the same outcomes.
* Add `test/check_ensure_test.dart`: `check` / `ensure` channel contract plus `ensure`'s two branches (already granted short-circuits without a `request`, otherwise exactly one `request`), since `ensure` is the entry point most hosts call.
* Add the example's permission list (`example/lib/permissions_browser.dart`) over all 267 generated entries: filter by category / level / grant mode / since, keyword search, and a row tap fills the control panel; `example/lib/permission_badges.dart` keeps badge colours and wording identical between the panel and the list. Screenshots land in `doc/images/`.
* Add `test/architecture/channel_contract_test.dart` (the channel name and the field names ArkTS answers are compared statically against the Dart side, so changing one end only fails here instead of on a device) and `test/architecture/no_signing_material_test.dart` (a commit gate: staged `*build-profile*.json5` must not carry signing material, and the files that receive it must stay git-ignored with an `.example.json5` template).
