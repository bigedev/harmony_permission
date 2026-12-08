# harmony_permission

鸿蒙（HarmonyOS / OpenHarmony）运行时权限的通用申请通道（`harmony_permission`），支持 HarmonyOS / OpenHarmony 平台。按权限名查询与申请，权限用枚举而非字符串；插件不绑定任何具体权限，加新权限只改调用点与宿主声明。

> 主 README 见 [README.md](README.md)；本文件是鸿蒙适配说明，英文版见 [README.OpenHarmony.md](README.OpenHarmony.md)。

## 1. 安装与使用

### 1.1 安装方式

本包未发布到 pub.dev（`publish_to: none`），按 Git 或本地路径引入。

**方式一：Git 依赖（推荐）**

```yaml
dependencies:
  harmony_permission:
    git:
      url: https://atomgit.com/oh-flutter/harmony_permission.git
      ref: main
```

**方式二：本地路径依赖**

```yaml
dependencies:
  harmony_permission:
    path: ../harmony_permission
```

然后执行：

```bash
flutter pub get
```

### 1.2 使用案例

`example` 是一个可直接运行的鸿蒙示例应用（控制面板：选权限 → `check` / `request` / `ensure`，结果与权限 metadata 实时打印）。界面随宽度自适应：宽屏左右分栏，竖屏控制项固定在顶部、结果区独享剩余高度并独立滚动（可清空、可选中复制）：

```bash
cd example
flutter pub get
flutter run -d <ohos-device>        # 或 flutter build hap --debug
```

示例宿主的 `ohos/entry/src/main/module.json5` 已声明 `CAMERA` / `MICROPHONE` / `APPROXIMATELY_LOCATION`（都是 `normal` 级 `user_grant` 且**不需要** ACL，装到设备上就能弹框）。ACL 只约束「受限开放权限」这一类（`OhosPermission.needsAcl` 可逐项判断）。

还有一块**反向演示**（宽屏在左栏、竖屏在 AppBar 的「ACL 演示与说明」弹窗里）：`READ_PASTEBOARD`（`system_basic`，ACL 受限）故意不声明、不给 ACL，用来观察被拒绝的链路 —— `check` → `false`、`request` 不弹框、直接读剪贴板拿到空内容。另一种失败形态「声明了但 Profile 没 `acls`」是安装期失败（`install failed due to grant request permissions failed`），复现方式见 `example/README.md`。

代码位置：

- `example/lib/main.dart`：控制面板（三条 API 各一个按钮，结果区独立滚动、可清空、可选中复制）；
- `example/lib/api_walkthrough.dart`：`check` / `request` / `ensure` 走查 + metadata 读取；
- `example/lib/permissions_browser.dart`：权限列表（按分类 / 级别 / 授权方式 / 起始版本筛选 + 关键字搜索，点一行回填面板）；
- `example/lib/permission_badges.dart`：控制面板与权限列表共用的标签配色与文案；
- `example/lib/pasteboard_permission.dart`：应用侧封装参考实现（「本应用要哪个权限、通道不在时怎么降级」）；
- `example/lib/ensure_quietly.dart`：通道不在（Android / iOS）时降级为 `false` / 空 Map 的三个薄封装；
- `example/test/widget_test.dart`：示例界面的单元测试（通道契约、明细三态的文案、结果区清空、宽窄布局切换、异常降级），不依赖真机；
- `example/integration_test/permission_test.dart`：真机上的通道连通性测试（只跑不弹窗的 `check`）。

```dart
import 'package:harmony_permission/harmony_permission.dart';
import 'package:flutter/services.dart';

/// 通道不存在（Android / iOS）时返回 false，调用点不用写平台分支。
Future<bool> ensureQuietly(OhosPermission permission) async {
  try {
    return await HarmonyPermission.ensure(permission); // 已授权直接 true，否则申请一次
  } on MissingPluginException {
    return false;
  } on PlatformException {
    return false;
  }
}

// 只在用户主动触发、且确实读不到内容时调用
final bool granted = await ensureQuietly(OhosPermission.readPasteboard);
```

宿主侧还有三件事，插件代替不了（缺任何一件都申请不到）：

1. 在 `ohos/entry/src/main/module.json5` 的 `requestPermissions` 里声明权限；`user_grant` 权限还要写 `reason`（字符串资源）与 `usedScene`：

   ```json5
   "requestPermissions": [
     {
       "name": "ohos.permission.READ_PASTEBOARD",
       "reason": "$string:pasteboard_reason",
       "usedScene": { "abilities": ["EntryAbility"], "when": "inuse" }
     }
   ]
   ```

2. ACL 受限权限（`availableLevel = system_basic`）要求签名 Profile 带对应 `acls`，否则安装直接失败（`install failed due to grant request permissions failed`）。正式上架前还要在华为开发者（AppGallery Connect）为应用申请该 ACL，并在隐私标签里如实勾选「关联用户数据」——见 [3.3 权限](#33-权限)。

不需要再写代码：授权弹窗必须挂在 UIAbilityContext 上，而 `FlutterPluginBinding` 只给 ApplicationContext —— 插件实现 `AbilityAware`，引擎在 attach UIAbility 时会自动把 context 送进来（插件注册早于或晚于 attach 都能拿到），宿主 `EntryAbility` 无需任何改动。

### 1.3 演示应用

仓库里的 `example` 是可运行的鸿蒙示例：左侧选权限、跑 `check` / `request` / `ensure`，右侧打印结果与官方 metadata（级别 / 授权方式 / 分类 / since / 变更）；下拉右侧的「权限列表」把 300 条权限摊开，可按分类、级别、授权方式、起始版本筛选，点一行回填到面板。

| 控制面板 | 权限列表 |
| --- | --- |
| <img src="doc/images/example-home.jpeg" width="100%" /> | <img src="doc/images/example-permissions.jpeg" width="100%" /> |

## 2. 功能特性

| 功能 | 说明 | ohos 支持 |
| --- | --- | --- |
| 查询授权状态 | `HarmonyPermission.check`，走 `checkAccessTokenSync`，**不弹窗** | yes |
| 申请授权 | `HarmonyPermission.request`，一次可传多个权限，系统只弹一个汇总框 | yes |
| 先查后申 | `HarmonyPermission.ensure`，已授予不打扰用户 | yes |
| 区分「刚拒绝 / 不再弹框」 | `request` 的返回值带 `dialogShown`（本次是否真的弹了框）与 `errorReason`（申请失败原因），不用再调第二个方法 | yes |
| 权限名枚举 | `OhosPermission` 300 项，含 `level` / `grantMode` / `category` / `since` / 官方说明 | yes |
| 字符串反查 | `OhosPermission.fromValue('ohos.permission.X')` | yes |
| 判断是否需弹窗 | `OhosPermission.needsUserGrant`（`grantMode == PermissionGrantMode.userGrant`） | yes |
| 判断是否需 ACL | `OhosPermission.needsAcl`（等同 `restricted`：受限开放权限必须在 Profile 里声明 `acls`） | yes |
| Android / iOS 实现 | 无实现，调用抛 `MissingPluginException`，由调用方兜底 | no |

> **说明**：`request` 的 UIAbilityContext 由引擎在 attach UIAbility 时自动提供，只有引擎尚未 attach 时才返回 `no_ability_context`（而不是静默失败）；`system_grant` 权限安装即授予，调用 `request` 不会弹窗。
>
> `request` 除了一次申请的成败，还回传两个可选明细（`dialogShownResults` 自 API 12、`errorReasons` 自 API 18，旧系统取不到就是 `null`）。它解决的是 `bool` 说不清的三种 `false`：用户刚点了拒绝、系统已经不再弹框（只能去设置页开）、申请本身无效（没在 `module.json5` 声明）。只要成败的调用方直接读 `result.granted` 即可。

## 3. 约束与限制

### 3.1 兼容性

在以下版本中已测试通过：

| 项目            | 版本                          |
| ------------- | --------------------------- |
| Flutter       | 3.41.9+ohos-1.0.2           |
| Dart          | 3.11.5                      |
| HarmonyOS SDK | 5.0.5(17)（target 26.0.0）   |
| IDE           | DevEco Studio 26.0.0        |
| 设备 ROM        | 7.0.0.111(SP16C00E111R4P2)  |

> 宿主的 `compatibleSdkVersion` 为 `5.0.5(17)`；单个权限还能用多久取决于枚举里的 `since`（例如 `ohos.permission.READ_PASTEBOARD` 自 API 11 起可用）。
>
> 设备类型：`ohos/src/main/module.json5` 声明 `phone` / `tablet` / `2in1`（手机 / 平板 / PC）。

### 3.2 依赖

| 依赖 | 版本 | 说明 |
| --- | --- | --- |
| `flutter` | SDK 自带 | 仅用于 `MethodChannel` 与 `MissingPluginException` |
| `@kit.AbilityKit` | 随 SDK | OHOS 侧 `abilityAccessCtrl` 的来源 |
| `@ohos/flutter_ohos` | `file:libs/flutter.har` | `ohos/oh-package.json5` 中声明，提供 `FlutterPlugin` / `MethodChannel` |

### 3.3 权限

插件自身不声明、不申请任何权限。被申请的权限由**宿主**在 `module.json5` 里声明，`user_grant` 权限需要 `reason` 与 `usedScene`，ACL 受限权限还需要签名 Profile 的 `acls`（见 1.2 第 1~2 条）。

**发布上架前还有两件事，都要在华为开发者（AppGallery Connect）里完成：**

- **为应用申请 ACL**：ACL 受限权限（如 `ohos.permission.READ_PASTEBOARD`）要在华为开发者（AppGallery Connect）为**应用**提交受限权限申请，审核通过后签名 Profile 才能带上对应的 `acls`。本地调试可用带该 ACL 的调试 Profile，**上架包必须用审核通过的**；没拿到 ACL 就先别在 `module.json5` 里声明——声明了但 Profile 里没有 `acls`，安装会直接失败（`install failed due to grant request permissions failed`）。
- **隐私标签如实录入**：上架版本在「隐私标签信息录入」中要按应用**真实行为**选择「关联用户数据」。用本插件读剪贴板即属于读取用户数据，不要为了过审隐去；申报与实际行为不一致会被驳回或下架。评审问起时，`reason` 文案（为什么需要读剪贴板、什么时候读）与 1.2 里「只在用户主动粘贴且读不到内容时申请」的策略就是答复依据。

> `needsAcl` 对应文档「受限开放权限」分类（当前 113 项），不是 AGC「ACL权限」页签里的可申请条数；后者按账号与应用动态过滤，上架前以 AGC 页签为准。
>
> 拿不到 ACL 或用户拒绝时不必让功能崩：按 `example/lib/pasteboard_permission.dart` 兜底即可——`check` / `ensure` 返回 `false`，读剪贴板失败退回应用内缓存，行为与「没这个权限」一致。

## 4. API

### 4.1 OhosPermission（枚举）

由 `tool/sync_permissions.dart` 从华为开发者文档生成，`lib/src/permissions.g.dart` 不手改。共 300 项；5 个分类页地址取自 [应用权限列表](https://developer.huawei.com/consumer/cn/doc/doccenter-capabilities/app-permissions) 索引页。

| 成员 / 方法 | 类型 | 说明 | 默认值 | ohos 支持 |
| --- | --- | --- | --- | --- |
| `value` | `String` | 权限名，如 `ohos.permission.READ_PASTEBOARD` | — | yes |
| `description` | `String` | 官方文档的一句话说明（抓不到时为空串） | `''` | yes |
| `level` | `PermissionLevel` | `normal` / `systemBasic` / `systemCore`，`toString()` 回原串 | — | yes |
| `grantMode` | `PermissionGrantMode` | `systemGrant` / `userGrant` / `manualSettings`，`toString()` 回原串 | — | yes |
| `category` | `PermissionCategory` | 所属官方分类页，`restricted` 即受限开放权限 | — | yes |
| `since` | `int?` | 起始 API level | `null` | yes |
| `changeNote` | `String?` | 官方文档「变更信息」原文，无变更记录时为 `null` | `null` | yes |
| `needsUserGrant` | `bool` | `grantMode == PermissionGrantMode.userGrant` | — | yes |
| `restricted` | `bool` | `category == PermissionCategory.restricted` | — | yes |
| `needsAcl` | `bool` | 同 `restricted`：签名 Profile 里必须声明 `acls` | — | yes |
| `fromValue(String)` | `OhosPermission?` | 字符串反查，枚举里没有时返回 `null` | — | yes |

字段用的三个枚举（同样由脚本生成，`toString()` 一律返回官方原串，不会出现 `PermissionLevel.normal` 这种输出）：

| 枚举 | 成员 | 说明 |
| --- | --- | --- |
| `PermissionLevel` | `normal` / `systemBasic` / `systemCore` | 对应文档的 `normal` / `system_basic` / `system_core` |
| `PermissionGrantMode` | `systemGrant` / `userGrant` / `manualSettings` | 安装即授予 / 运行时弹窗 / 让用户去设置页手动开启 |
| `PermissionCategory` | `openSystemGrant` / `openUserGrant` / `restricted` / `enterprise` / `mdm` | 官方分类页；`restricted` 即「受限开放权限」 |

**版本基点**：官方没有给权限列表单独的版本号，各分类页底部的「更新时间」是唯一可锚定的基点，生成物把它固化成可编程常量：

| 常量 | 类型 | 说明 |
| --- | --- | --- |
| `permissionsDocUpdatedAt` | `Map<PermissionCategory, String>` | 抓取时各分类页的官方更新时间，如 `2026-12-08 16:50` |
| `permissionsGeneratedAt` | `String` | 本文件生成时间（ISO 8601） |

要确认引用的插件版本是否满足当前开发要求，把 `permissionsDocUpdatedAt` 与官网当前页面的更新时间比对即可；本仓每个 CHANGELOG 版本条目都记录了对应的快照基点。

### 4.2 Config 配置

不适用（插件没有可配置项）。

### 4.3 工具类 HarmonyPermission

| 方法 | 返回值 | 说明 | ohos 支持 |
| --- | --- | --- | --- |
| `HarmonyPermission.check(OhosPermission)` | `Future<bool>` | 查询是否已授权，不弹窗；通道异常时抛 `MissingPluginException` | yes |
| `HarmonyPermission.request(List<OhosPermission>)` | `Future<Map<OhosPermission, PermissionRequestResult>>` | 申请一组权限，返回与入参对应的结果，每项给出成败与明细：`granted` / `deniedThisTime`（本次弹框被拒）/ `needsSettings`（系统没弹框，需去设置页）/ `invalidRequest`（`code == 2`），另有原始 `code`、`dialogShown` 与类型化的 `errorReason`（见 4.5）；空列表直接返回空 Map，不发通道调用 | yes |
| `HarmonyPermission.ensure(OhosPermission)` | `Future<bool>` | `check` 为真直接返回；否则 `request` 一次 | yes |

### 4.4 原生方法通道

通道名：`harmony_permission`。

| 方法名 | 说明 | OHOS 实现 | Android 实现 |
| --- | --- | --- | --- |
| `check` | 入参 `permission: String`，返回 `bool` | `abilityAccessCtrl.checkAccessTokenSync(tokenId, permission)`，异常按未授权处理 | 无（`notImplemented`） |
| `request` | 入参 `permissions: List<String>`，返回与入参同序的 `List<Map>`，每项 `{permission, authResult, dialogShown?, errorReason?}`（`authResult`：`0` 已授予 / `-1` 未授予 / `2` 无效请求） | `abilityAccessCtrl.requestPermissionsFromUser(uiAbilityContext, permissions)`，另读 `response.dialogShownResults` / `response.errorReasons`（旧系统缺字段时不放该键）；顺序以 `response.permissions` 为准，不用入参下标硬对；权限名为空直接返回空数组，引擎尚未 attach UIAbility 时报 `no_ability_context` | 无（`notImplemented`） |
| 其他 | — | `notImplemented` | `notImplemented` |

### 4.5 结果类型 PermissionRequestResult / PermissionErrorReason

`request` 返回值里的 `PermissionRequestResult`：

| 成员 | 类型 | 说明 |
| --- | --- | --- |
| `permission` | `OhosPermission` | 系统回报的权限名 |
| `code` | `int` | 原生 `authResults` 原值：`0` 授予 / `-1` 未授予 / `2` 无效请求 |
| `dialogShown` | `bool?` | 本次是否真的弹了框；`null` = 旧系统没给该字段（API < 12） |
| `errorReason` | `PermissionErrorReason?` | 失败原因；`null` = 旧系统没给该字段（API < 18） |
| `granted` | `bool` | `code == 0` |
| `deniedThisTime` | `bool` | `!granted && dialogShown == true`，本次申请中用户点了拒绝 |
| `needsSettings` | `bool` | `!granted && code == -1 && dialogShown == false`，系统不再弹框，需引导去设置页 |
| `invalidRequest` | `bool` | `code == 2`，申请本身无效（没声明 / 名字不对） |

`PermissionErrorReason` 是**常量类**而不是 `enum`：官方以后新增码值时，`fromCode` 不会丢信息，而是回一个带原始 `code` 的实例，`message` 写成「未知原因码 N」。

| 常量 | code | `message` |
| --- | --- | --- |
| `ok` | 0 | 请求有效（≠ 已授予，授予与否看 `granted`） |
| `invalidName` | 1 | 权限名格式或取值不对 |
| `notDeclared` | 2 | 未在 `module.json5` 的 `requestPermissions` 里声明 |
| `preconditionNotMet` | 3 | 申请前置条件不满足（目前仅见于定位权限） |
| `privacyNotAgreed` | 4 | 用户尚未同意隐私声明，需先引导同意 |
| `dialogNotSupported` | 5 | 该权限不支持弹框申请，需改用其它授权方式 |
| `manualSettingsOnly` | 6 | 该权限只能在设置页手动授权（API 21+） |
| `serviceError` | 12 | 系统服务异常，可稍后重试（`retryable == true`） |

> 判断「要不要引导去设置页」请用 `needsSettings`，不要自己拿原因码拼 —— 原因码只解释**为什么没成**。

## 5. 其他

### 实现原理

Dart 侧只做三件事：把枚举翻成字符串、发 `MethodChannel` 调用、把结果翻回来。真正的权限判定在 ArkTS 侧，全部委托给 `@kit.AbilityKit` 的 `abilityAccessCtrl`：`checkAccessTokenSync` 查状态，`requestPermissionsFromUser` 弹框。插件不维护权限白名单，也不缓存授权结果。

在 OHOS 平台上：

- 授权弹窗必须挂在 **UIAbilityContext** 上，插件实现 `AbilityAware`，由引擎在 attach 时调用 `onAttachedToAbility` 拿到 `binding.getAbility().context`，宿主不参与；
- `check` 在拿不到 tokenId 时返回 `false`（视为未授权），不抛异常 —— 未注入 context 时也不会崩；
- `request` 明确区分「入参为空」（返回空数组）与「缺 context」（报 `no_ability_context`），避免把配置错误伪装成用户拒绝；
- 授权结果用 `0` / `-1` 回传，与 `abilityAccessCtrl` 的原生码值一致，Dart 侧放进 `PermissionRequestResult`（`granted` 即 `code == 0`）；
- `request` 顺带把 `dialogShownResults` / `errorReasons` 原样带上。原生侧不做语义判断，`deniedThisTime` / `needsSettings` 这些判定放在 Dart 侧，协议以后要加字段不用改调用方。

### 项目结构

```
harmony_permission/
├── lib/
│   ├── harmony_permission.dart          # 公共入口：HarmonyPermission（通道封装）
│   └── src/permissions.g.dart        # 生成文件：OhosPermission 枚举
├── example/                          # 可运行的鸿蒙示例应用
│   ├── lib/
│   │   ├── main.dart                 # 控制面板：check / request / ensure
│   │   ├── api_walkthrough.dart      # 三条 API 走查 + metadata 读取
│   │   ├── permissions_browser.dart  # 权限列表：筛选 / 搜索 / 回填面板
│   │   ├── permission_badges.dart    # 控制面板与列表共用的标签配色与文案
│   │   ├── ensure_quietly.dart       # 通道不在时降级为 false 的薄封装
│   │   └── pasteboard_permission.dart  # 应用侧封装参考实现
│   ├── test/widget_test.dart         # 通道契约单元测试（不依赖真机）
│   ├── integration_test/permission_test.dart  # 真机通道连通性
│   ├── ohos/                         # 示例宿主工程（已声明 CAMERA 等权限）
│   ├── pubspec.yaml                  # path 依赖本包
│   └── analysis_options.yaml
├── tool/sync_permissions.dart        # 从官方文档抓取并生成枚举
├── test/permissions_test.dart        # 枚举自洽性与字段核对
├── test/request_test.dart            # request 通道契约与三态判定
├── test/check_ensure_test.dart       # check / ensure 的通道契约与短路分支
├── test/architecture/
│   ├── channel_contract_test.dart    # Dart 与 ArkTS 两侧的通道名 / 字段名静态比对
│   └── no_signing_material_test.dart # 提交闸门：暂存区里的构建配置不许带签名材料
├── doc/
│   ├── ADAPTATION_BLOG.md            # 实现说明：设计取舍、代码对照、常见失败形态
│   └── images/                       # 示例应用截图（1.3 引用）
├── analysis_options.yaml             # flutter_lints + 排除 ohos/ 等非 Dart 产物
└── ohos/
    ├── src/main/ets/components/plugin/
    │   └── HarmonyPermissionPlugin.ets  # 原生插件实现
    ├── src/main/module.json5         # HAR 模块配置
    ├── index.ets                     # 模块入口
    ├── oh-package.json5              # 包配置
    └── build-profile.json5           # 构建配置
```

### 原生方法对照

| 方法名 | OHOS 实现 | Android 实现 |
| --- | --- | --- |
| `check` | `HarmonyPermissionPlugin.ets` → `abilityAccessCtrl.checkAccessTokenSync` | 无 |
| `request` | `HarmonyPermissionPlugin.ets` → `abilityAccessCtrl.requestPermissionsFromUser` | 无 |

### OHOS 适配说明

本插件在适配 OHOS 平台时主要做了以下修改：

1. **原生插件实现**（`HarmonyPermissionPlugin.ets`）：
   - 通道名收成单段 `harmony_permission`；
   - 实现 `AbilityAware`：`onAttachedToAbility` 里从 `AbilityPluginBinding.getAbility().context` 取 `UIAbilityContext`，`onDetachedFromAbility` 置空，供 `requestPermissionsFromUser` 使用；
   - 参数按字符串 / 字符串数组取出，非法入参走 `result.error`，未知方法 `notImplemented`。

2. **Dart 层适配**（`harmony_permission.dart` / `permissions.g.dart`）：
   - `check` / `request` / `ensure` 三个静态方法，`request` 把同序结果映射回枚举键；
   - 300 个权限枚举由脚本生成，字段来自官方文档（级别、授权方式、分类页、起始版本），级别与授权方式是枚举而非字符串。

3. **其他适配点**（`tool/sync_permissions.dart`）：
   - 华为文档中心是 Angular SPA，脚本用本机 Chrome 渲染后取 DOM；
   - 说明覆盖率不足时脚本直接失败，避免生成一堆没有说明的枚举。

### 参考文档

- [HarmonyOS 应用权限列表](https://developer.huawei.com/consumer/cn/doc/doccenter-capabilities/app-permissions)
- [requestPermissionsFromUser](https://developer.huawei.com/consumer/cn/doc/harmonyos-references/js-apis-abilityaccessctrl)
- [HarmonyOS Flutter 适配指南](https://atomgit.com/cpf-flutter/flutter_flutter)

## 6. 遗留问题

- 只有 OHOS 实现。Android / iOS 上调用会抛 `MissingPluginException`，调用方需自行兜底（见 `example/lib/pasteboard_permission.dart`）。
- 权限枚举是文档快照（2026-12-08，300 项）。华为新增权限或改版时需要重跑 `dart run tool/sync_permissions.dart`；文档出现新的级别 / 授权方式 / 分类时，脚本会在生成前失败并打印该值，补一行映射即可。
- 尚未发布到 pub.dev（`publish_to: none`），也没有独立 git tag。
- `request` 一次传多个权限时，系统只弹一个汇总框；分组策略（哪些一起申请）留给宿主决定，插件不代劳。

## 7. 开源协议

本项目采用 MIT 协议，详见 [LICENSE](LICENSE) 文件。
