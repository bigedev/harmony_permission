# Flutter 鸿蒙运行时权限插件 harmony_permission 的实现复盘

> 本文记录 `harmony_permission`（鸿蒙运行时权限的通用申请通道）从零实现到落地验证的完整过程：
> 设计取舍、ArkTS 实现、Dart 契约、示例工程与常见失败形态。
>
> 这个库**没有上游**（Android / iOS 无对应实现，OHOS 是唯一平台），

---

## 一、背景

### 1.1 插件简介

`harmony_permission` 解决一个很窄的问题：**按权限名查询 / 申请鸿蒙运行时权限**，且不绑定任何具体权限。

在没有它的时候，一个 Flutter 鸿蒙应用要申请权限得做三件事：写一份 ArkTS 插件实现、把 `UIAbilityContext` 从宿主 `EntryAbility` 想办法递进插件、再在 Dart 侧拼字符串。三件事都跟业务无关，却每个应用都要重做一遍。

提供的能力：

- **`check`** —— 查询是否已授权，走 `checkAccessTokenSync`，**不弹窗**
- **`request`** —— 一次申请一组权限（系统只弹一个汇总框），每个权限回一个 `PermissionRequestResult`：既有成败，也有「本次是否真弹框」与失败原因，用来区分「用户刚拒绝」「系统不再弹框」与「申请本身无效」
- **`ensure`** —— 先查后申，已授权就不打扰用户
- **`OhosPermission` 枚举** —— 300 个权限名（含官方说明、级别、授权方式、分类页、起始 API level），拼错编译期就报
- **不维护权限白名单** —— 加新权限只改调用点与宿主 `module.json5`，插件不动

平台支持：

| 平台 | 状态 |
| --- | --- |
| ohos（HarmonyOS / OpenHarmony） | yes，唯一实现 |
| android / ios | 无实现，调用抛 `MissingPluginException`，调用方降级 |

> **项目地址**：[https://atomgit.com/oh-flutter/harmony_permission](https://atomgit.com/oh-flutter/harmony_permission)

### 1.2 实现目标

| 维度 | 要求 |
|------|------|
| 功能一致性 | `check` / `request` / `ensure` 覆盖「查状态、弹框（含结果明细）、先查后申」全部调用场景 |
| 宿主零侵入 | 授权弹窗需要的 `UIAbilityContext` 由插件自己拿，宿主 `EntryAbility` 不写一行注入代码 |
| 契约稳定 | 通道名、方法名、入参名、结果码与 Dart 侧严格一致；Dart 层不因原生改动而变 |
| 工程规范 | 对齐社区自研库形态：双语 OpenHarmony README、OpenHarmony CHANGELOG、可运行 example、`analysis_options.yaml` |

---

## 二、适配路线图

```
第 1 阶段：项目初始化 ── flutter create 生成 ohos/ HAR 模板
第 2 阶段：原生实现   ── AbilityAware 拿 context + check / request / 明细三组方法
第 3 阶段：插件注册   ── pubspec 注册 ohos 平台，HAR 名与 package 名对齐
第 4 阶段：示例验证   ── example 可运行控制面板 + 单元/集成测试 + assembleHap
```

---

## 三、逐步实现过程

### 第 1 阶段：项目初始化

```bash
flutter create . --template=plugin --platforms=ohos
```

生成标准 HAR 结构：

```
ohos/
├── index.ets                              # 模块入口，默认导出插件类
├── oh-package.json5                       # 包配置
├── build-profile.json5                    # 构建配置（apiType: stageMode）
├── hvigorfile.ts                          # harTasks
└── src/main/
    ├── module.json5                       # HAR 模块配置
    └── ets/components/plugin/
        └── HarmonyPermissionPlugin.ets     # 原生实现（核心）
```

`index.ets`：

```typescript
import HarmonyPermissionPlugin from './src/main/ets/components/plugin/HarmonyPermissionPlugin';

export default HarmonyPermissionPlugin;
```

`oh-package.json5` 里有一处**必须自己改对**的地方：`name` 要与 `pubspec.yaml` 的 `name` 完全一致，
因为工具生成的 `GeneratedPluginRegistrant.ets` 用 **pubspec 的 name 作为 import 路径**。

```json5
{
  "name": "harmony_permission",
  "version": "1.0.0",
  "main": "index.ets",
  "license": "MIT",
  "dependencies": {
    "@ohos/flutter_ohos": "file:libs/flutter.har"
  }
}
```

> `@ohos/flutter_ohos` 的实际解析由 `flutter_tools` 在构建时注入宿主 `oh-package.json5` 的 `overrides`，
> 插件目录里单独 `hvigorw assembleHar` 解析不到这个 har 属正常现象。

### 第 2 阶段：原生实现（核心）

#### 2.1 整体架构

属于典型的**方法调用型**插件（`MethodChannel` + `MethodCallHandler`），多一个 `AbilityAware`。

| | Android（参考实现思路） | OHOS（本插件） |
|---|---|---|
| 宿主单元 | `Activity` | `UIAbility` |
| 查状态 | `ContextCompat.checkSelfPermission(...)` | `abilityAccessCtrl.checkAccessTokenSync(tokenId, permission)` |
| 申请 | `ActivityCompat.requestPermissions(...)` + `onRequestPermissionsResult` | `atManager.requestPermissionsFromUser(context, permissions)`（Promise 直接回结果） |
| 上下文 | `Activity` 天然可见 | `FlutterPluginBinding` **只给 ApplicationContext**，弹框必须 `UIAbilityContext` |

最后一行是整个适配里唯一的"非等价"点，也是本文的核心决策（见第五章决策 3）。

#### 2.2 通道注册

```typescript
onAttachedToEngine(binding: FlutterPluginBinding): void {
  this.channel = new MethodChannel(binding.getBinaryMessenger(), CHANNEL_NAME);
  this.channel.setMethodCallHandler(this);
}

onDetachedFromEngine(binding: FlutterPluginBinding): void {
  if (this.channel !== null) {
    this.channel.setMethodCallHandler(null);
    this.channel = null;
  }
}
```

通道名收成单段 `harmony_permission`，与 Dart 侧 `MethodChannel('harmony_permission')` 一致；
未显式传 codec，两端默认都是 `StandardMethodCodec`。

#### 2.3 上下文获取（AbilityAware）

```typescript
export default class HarmonyPermissionPlugin implements FlutterPlugin, MethodCallHandler, AbilityAware {
  private channel: MethodChannel | null = null;
  private abilityContext: common.UIAbilityContext | null = null;

  getUniqueClassName(): string {
    return TAG;                            // 'HarmonyPermissionPlugin'，与 pubspec 的 pluginClass 一致
  }

  onAttachedToAbility(binding: AbilityPluginBinding): void {
    this.abilityContext = binding.getAbility().context as common.UIAbilityContext;
  }

  onDetachedFromAbility(): void {
    this.abilityContext = null;
  }
}
```

引擎会在插件挂到 `UIAbility` 时回调 `onAttachedToAbility` —— **插件注册早于或晚于 attach 都能拿到**，
宿主不需要在 `EntryAbility.onCreate` 里注入任何东西。

#### 2.4 方法实现对照

| 方法 | 入参 | 返回 | OHOS 实现 |
|---|---|---|---|
| `check` | `permission: String` | `bool` | `atManager.checkAccessTokenSync(tokenId, permission)`，异常按未授权处理 |
| `request` | `permissions: List<String>` | `List<Map>`（`permission` / `authResult` / `dialogShown?` / `errorReason?`，与入参同序；`authResult`：`0` 已授予 / `-1` 未授予 / `2` 无效请求） | `atManager.requestPermissionsFromUser(context, permissions)`，另读 `response.dialogShownResults` / `response.errorReasons`（缺字段不放键） |
| `ensure` | `permission: OhosPermission` | `bool` | 无通道方法：Dart 侧先 `check`，未授予再 `request` 一次 |
| 其他 | — | — | `notImplemented` |

`request` 的实现要点（区分"入参为空"和"缺 context"两种失败）：

```typescript
if (call.method === 'request') {
  const permissions: string[] = this.stringListArgument(call, 'permissions');
  if (permissions.length === 0) {
    result.success([]);                    // 空入参：直接回空，不发系统调用
    return;
  }
  const context: common.UIAbilityContext | null = this.abilityContext;
  if (context === null) {
    result.error('no_ability_context',
      'UIAbilityContext 尚未就绪：引擎还没有 attach 到 UIAbility', null);
    return;
  }
  this.requestPermissions(context, permissions)
    .then((codes: number[]) => result.success(codes))
    .catch((error: BusinessError) => {
      result.error(String(error.code), error.message, null);
    });
  return;
}
```

`check` 在拿不到 tokenId 时返回 `false` 而不是抛异常 —— 未注入 context 时也不会崩：

```typescript
private isGranted(permission: string): boolean {
  try {
    const atManager = abilityAccessCtrl.createAtManager();
    const tokenId = this.abilityContext !== null
      ? this.abilityContext.applicationInfo.accessTokenId
      : -1;
    if (tokenId < 0) {
      return false;
    }
    return atManager.checkAccessTokenSync(tokenId, permission as Permissions) ===
      abilityAccessCtrl.GrantStatus.PERMISSION_GRANTED;
  } catch (error) {
    return false;
  }
}
```

### 第 3 阶段：插件注册

```yaml
flutter:
  plugin:
    platforms:
      ohos:
        # 必须与 ohos/oh-package.json5 的 name 一致
        package: harmony_permission
        pluginClass: HarmonyPermissionPlugin
```

`pluginClass` 要与 ArkTS 默认导出的类名、`getUniqueClassName()` 的返回值三者一致，否则引擎报 `Plugin not found`。

### 第 4 阶段：示例工程与构建验证

```bash
cd example
flutter create . --template=app --platforms=ohos --project-name harmony_permission_example
flutter build hap --debug --no-codesign      # 只验证能编过，不签名
```

示例宿主 `ohos/entry/src/main/module.json5` 声明三个**免 ACL** 的 `user_grant` 权限，
`reason` 用字符串资源（不能写纯文本，schema 会校验失败）：

```json5
"requestPermissions": [
  { "name": "ohos.permission.INTERNET" },
  {
    "name": "ohos.permission.CAMERA",
    "reason": "$string:camera_reason",
    "usedScene": { "abilities": ["EntryAbility"], "when": "inuse" }
  }
  // MICROPHONE / APPROXIMATELY_LOCATION 同理
]
```

构建结果：

```
Running Hvigor task assembleHap...                                 14.6s
✓ Built build/ohos/hap/entry-default-unsigned.hap
```

> 真机安装另需签名 Profile（需绑定应用包名与调试设备）。本地用 OpenHarmony CA 自签的包在 HarmonyOS 商用真机上不可信，
> 这条在第八章"常见失败形态"里展开。
>
> **签名材料不入库**：DevEco 生成的 `example/ohos/build-profile.json5` 只适用于本机（含本机签名信息），
> 因此该文件被 `.gitignore` 排除，仓库里只保留 `build-profile.example.json5` 模板（克隆后 `cp` 一份再签名）。
> 仓库另有一条结构测试 `test/architecture/no_signing_material_test.dart` 兜底：一旦签名材料被暂存，测试直接失败。

---

## 四、完整代码对照

| 维度 | Android（常规做法） | OHOS（本插件） |
|------|-------------------|----------------|
| 权限名类型 | `String` / `Manifest.permission.*` 常量 | 文档里的字符串，插件侧生成 `OhosPermission` 枚举 |
| 查状态 | `ContextCompat.checkSelfPermission` | `abilityAccessCtrl.checkAccessTokenSync` |
| 申请 | `requestPermissions` + 回调 | `requestPermissionsFromUser` 返回 Promise |
| 结果形态 | `int[] grantResults` 回调 | `PermissionRequestResult.authResults`（`0` 授予 / `-1` 未授予 / `2` 无效请求） |
| 结果明细 | 只有"拒绝"一个状态 | 另有 `dialogShownResults`（API 12+，本次是否真弹框）与 `errorReasons`（API 18+，失败原因码） |
| 弹框上下文 | `Activity` | `UIAbilityContext`（靠 `AbilityAware` 获取） |
| 声明位置 | `AndroidManifest.xml` | 宿主 `module.json5` 的 `requestPermissions` |
| 受限权限额外要求 | 无（部分需动态申请） | ACL：签名 Profile 必须带 `acls` |

ArkTS 侧的语法注意点：

| 习惯写法 | ArkTS 里的写法 | 备注 |
|---|---|---|
| `any` | `ESObject` | 参数从 `MethodCall` 取出来是弱类型，需显式收窄 |
| `val` / `var` | `const` / `let` | — |
| 直接 await 回调 | `Promise.then` + `catch`，或在 `async` 方法里 await | `onMethodCall` 是同步签名，异步结果需回填 `MethodResult` |

---

## 五、关键决策说明

### 决策 1：权限用枚举传，插件不维护白名单

权限名来自华为官方文档（脚本抓取 300 条生成 `lib/src/permissions.g.dart`）。生成物还把各分类页底部的「更新时间」固化成 `permissionsDocUpdatedAt` —— 官方没有给权限列表单独的版本号，这是唯一可锚定的基点，调用方拿它与官网比对就能判断手里的库是否过期。插件本身**不认识任何具体权限**，
只把枚举翻成字符串发出去。这样加权限不用改插件，也不会写错一个文档里不存在的权限。

**维护策略**：文档更新后重跑 `dart run tool/sync_permissions.dart`，生成文件不手改。

### 决策 2：通道名收成单段 `harmony_permission`

社区习惯是反域名 + 分隔符（`com.example/simple`）。这里刻意用单段：包名、通道名、HAR 名、`pluginClass` 四者同名，
排查注册问题时不用再做一次名字映射。

### 决策 3：用 `AbilityAware` 而不是宿主注入 context

`FlutterPluginBinding` 只提供 `ApplicationContext`，而 `requestPermissionsFromUser` 必须挂在 `UIAbilityContext` 上。
两条路：宿主在 `EntryAbility.onCreate` 里把 context 塞给插件静态方法，或插件实现 `AbilityAware` 让引擎送进来。

| 方案 | 优点 | 缺点 |
|------|------|------|
| **`AbilityAware`** ✅ | 宿主零侵入；插件注册早晚都能拿到；多引擎/多实例天然正确 | 需处理 `onDetachedFromAbility` 置空 |
| 宿主注入静态方法 | 实现直观 | 每个宿主都要写；忘记写就静默失败；静态持有 context 易泄漏 |

选前者，并把"没有 context"显式报成 `no_ability_context`，而不是伪装成用户拒绝。

### 决策 4：结果码原样回传，派生语义放在 Dart 侧

ArkTS 侧原样回 `authResults`（Dart 侧存进 `PermissionRequestResult.code`），再在 Dart 侧派生
`granted` / `deniedThisTime` / `needsSettings` / `invalidRequest`。好处是原生侧不做语义判断，
要区分"永久拒绝 / 本次拒绝"只是换一个 getter，不用改通道协议（见决策 7）。

### 决策 5：`check` 静默降级，`request` 明确报错

- `check` 拿不到 tokenId → 返回 `false`（等价"没有权限"），UI 不会因为缺 context 崩掉；
- `request` 拿不到 context → `result.error('no_ability_context', ...)`，因为这时弹框根本不可能出现，
  静默返回空数组会让调用方以为是用户点了拒绝。

### 决策 6：`oh-package.json5` 的 `name` 与 pubspec 的 `name` 强制对齐

`GeneratedPluginRegistrant.ets` 用 pubspec 的 name 作为 import 路径。两者不一致时编译期就报"找不到模块"，
但报错位置在生成的注册文件里，容易被误判成引擎问题。这条写进 README 的注释里，避免误判。

### 决策 7：`request` 一次申请同时给出成败与原因

`authResults` 只有 `0` / `-1` / `2` 三种值，单看它分不清下面四种情形：

| 场景 | `authResults` | 本次是否弹了框 | 该怎么办 |
|------|--------------|--------------|---------|
| 早就授予过 | `0` | 否 | 直接用 |
| 本次弹框，用户点了拒绝 | `-1` | 是 | 可以解释原因后再申请一次 |
| 之前拒过，系统不再弹框 | `-1` | 否 | 再申请也不会弹，只能引导去设置页 |
| 权限没在 `module.json5` 声明 | `2` | 否 | 配置错误，不能当"用户拒绝"处理 |

真机实测（MatePad Mini / `OpenHarmony-7.0.0.111`，hilog 里的 `申请权限(明细)` 一行）：

| 操作序列 | 结果 |
|----------|------|
| 装机首次 `request(MICROPHONE)` → 允许 → 杀进程重启 → 再 `request` | `results=[0] dialogs=[false]`（静默通过） |
| 首次 `request(CAMERA)` → 不允许 → 重启 → 再 `request` ×2 | 先 `results=[-1] dialogs=[true]`，之后 `[-1] dialogs=[false]` |
| `request(READ_PASTEBOARD)`（`system_basic` 且未声明） | `results=[2] dialogs=[false] reasons=[2]` |

第二行值得注意：**在 7.0.0.111 上拒绝一次之后系统就不再弹框**（不是"拒两次才静默"），
而且状态跨进程重启持久化 —— "点了几次都不弹窗"不是插件坏了，是系统已经记住拒绝。

明细就放在 `request` 的返回值里，不另设入口：`dialogShownResults` 与 `errorReasons` 本来就是同一次系统申请的附带字段。
返回值按权限给一个 `PermissionRequestResult` —— 要布尔就取 `granted`，要判断下一步去哪就取 `deniedThisTime` / `needsSettings`，
同一份结果两种读法，调用点不必先决定用哪个方法。

原生只搬数据，语义判断留在 Dart：

| ArkTS `PermissionRequestResult` | `request` 返回项 | Dart `PermissionRequestResult` |
|---|---|---|
| `authResults[i]` | `authResult` | `code` → `granted` / `invalidRequest` |
| `dialogShownResults[i]`（API 12+） | `dialogShown` | `dialogShown` → `deniedThisTime` / `needsSettings` |
| `errorReasons[i]`（API 18+） | `errorReason` | `errorReason`（`PermissionErrorReason` 常量） |

两个实现细节值得记一笔：

- **顺序以 `response.permissions` 为准**。系统会过滤掉未声明/无权的权限，`authResults` 的下标与入参不再一一对应，
  拿入参下标硬对会串行；
- **缺字段就不放键**，Dart 侧读成 `null`。API 12 / 18 之前的机器没有这两个数组，不能默认 `false` 当成"没弹框"，
  那会把"不知道"误判成"要去设置页"。

`errorReason` 也没有直接暴露成 `int`，而是常量类（`PermissionErrorReason.notDeclared` 等）：
`if (reason == 2)` 这种代码没人读得懂；官方以后新增码值时 `fromCode` 会保留原始 code，而不是丢掉信息。

---

## 六、测试与验证

### 测试环境

| 项目 | 版本 |
|------|------|
| Flutter | 3.41.9+ohos-1.0.2 |
| Dart | 3.11.5 |
| HarmonyOS SDK | compatible `5.0.5(17)` / target `26.0.0` |
| IDE | DevEco Studio 26.0.0 |
| 设备 ROM | 7.0.0.111(SP16C00E111R4P2)（MLR-AL00） |

**版本获取方式：**

| 版本项 | 获取方式 |
|--------|----------|
| Flutter / Dart | `flutter --version` |
| HarmonyOS SDK | `example/ohos/build-profile.json5` 的 `compatibleSdkVersion` / `targetSdkVersion` |
| IDE | `/usr/libexec/PlistBuddy -c "Print :CFBundleShortVersionString" /Applications/DevEco-Studio.app/Contents/Info.plist` |
| 设备 ROM | `hdc shell param get const.product.software.version` |

### 验证要点

1. **枚举自洽** —— `test/permissions_test.dart`：值唯一、命名唯一、`fromValue` 反查、说明覆盖率 ≥ 90%（4 项全过）
2. **明细协议** —— `test/request_test.dart`：`request` 的方法名/入参；`[0]` → `granted`；
   `[-1]+true` → `deniedThisTime`；`[-1]+false` → `needsSettings`；`[2]` → `invalidRequest` 且不误判成"去设置页"；
   未知原因码保留原始 code；旧系统缺 `dialogShown` 时字段为 `null`（8 项全过）
3. **通道契约** —— `example/test/widget_test.dart`：`check` 发 `method=check` + `permission=ohos.permission.CAMERA`；
   `request` 的 `[0]` 映射为 `granted == true`；`request` 结果把"没弹框"翻译成去设置页；结果区可清空；宽窄布局切换；
   通道抛 `MissingPluginException` 时降级为 `false`（8 项全过）
4. **真机通道** —— `example/integration_test/permission_test.dart`：只跑不弹窗的 `check`，验证注册与 ArkTS 侧连通
5. **弹窗与授权** —— 真实宿主应用实测：粘贴触发授权弹窗，选"允许"后成功读到剪贴板
6. **明细三态** —— 示例在真机上把三种组合都跑了一遍（见决策 7 的实测表），界面分别显示
   `已授予，未弹框` / `本次拒绝` / `系统不再弹框，需去设置页手动开启` / `申请无效：未在 module.json5 的 requestPermissions 里声明`
7. **构建验证** —— `flutter build hap --debug`（已签名）→ `assembleHap` 成功产出 HAP 并安装到真机；`flutter analyze` 无告警
8. **插件注册** —— `GeneratedPluginRegistrant.ets` 正确 import 并 `add(new HarmonyPermissionPlugin())`

---

## 七、运行效果

示例工程是一个最小的**权限控制面板**，分两块：

1. **正常路径**：下拉选权限 → 点 `check` / `request` / `ensure` → 结果与权限 metadata 实时打印（`request` 会一并打印本次是否弹框与失败原因）。
   声明的三个权限都是 `normal` 级 `user_grant`，不需要 ACL。
2. **反向演示（ACL 没配好）**：针对 `READ_PASTEBOARD`（`system_basic`，ACL 受限）故意不声明、不给 acls，
   三个按钮分别验证「查询为 false」「request 不弹框」「直接读剪贴板拿到空内容」。

界面按宽度自适应：宽屏左右分栏（左栏自己滚、右栏结果独立滚）；竖屏把控制项固定在顶部，
结果区吃满剩余高度并独立滚动，ACL 演示与说明收进 AppBar 的弹窗。结果行按语义上色
（绿 = 授予、橙 = 未授予 / 需去设置、红 = 申请无效），支持清空与选中复制。

之所以要把失败路径做成示例的一部分：ACL 缺失在鸿蒙上表现为**静默功能失效**（读剪贴板只回空数据，
系统也不会替应用弹框），不专门演一遍很难判断是自己写错了还是权限没拿到。

> 示例已在 HarmonyOS 真机（MatePad Mini，`OpenHarmony-7.0.0.111`）上安装运行：四类结果、系统授权弹窗
> 与"拒绝后不再弹框"的链路均与决策 7 的记录一致。示例包名为 `cn.eltoro.harmony_permission_example`，
> 需用绑定该包名的调试 Profile 签名后 `hdc install`。

---

## 八、遗留问题与改进方向

### 常见失败形态

| 问题 | 现象 / 报错 | 根因与解法 |
|------|-------------|-----------|
| HAR 名与包名不一致 | `GeneratedPluginRegistrant.ets` 编译报找不到模块 | 注册文件用 pubspec 的 `name` 作 import 路径；`oh-package.json5` 的 `name` 必须完全一致 |
| 只有 ApplicationContext | `requestPermissionsFromUser` 拿不到弹框 / 报错 | 弹框要求 `UIAbilityContext`；实现 `AbilityAware`，在 `onAttachedToAbility` 里取 `binding.getAbility().context` |
| 宿主注入的 context 过期 | 切后台再回前台后申请权限失败 | 静态持有 context 会跨 Ability 生命周期；由 `onDetachedFromAbility` 置空、引擎每次 attach 重新给 |
| `reason` 写纯文本 | `module.json5` schema 校验失败，装不上 | `reason` 必须是 `$string:xxx` 资源引用；三种语言各补一份字符串资源 |
| ACL 权限没 acls | `install failed due to grant request permissions failed` | `system_basic` 权限要求签名 Profile 带 `acls`；本地调试用带 ACL 的调试 Profile，上架前在 AGC 申请 |
| 本地自签装不上真机 | 安装被拒（签名校验失败） | HarmonyOS 商用真机只信华为签发的调试 Profile（需绑定应用包名与调试设备）；SDK 里的 OpenHarmony CA 自签只能用于 OpenHarmony 模拟器 |
| 华为文档中心抓不到权限表 | 脚本拿到空 DOM | 文档中心是 Angular SPA，需先渲染再取 DOM；`tool/sync_permissions.dart` 用本机 Chrome 渲染，并校验说明覆盖率 |

### 已知问题

1. **只有 OHOS 实现** —— Android / iOS 调用抛 `MissingPluginException`，调用方需自行兜底（`example/lib/ensure_quietly.dart` 是参考写法）。
2. **权限枚举是文档快照** —— 2026-12-08 抓取的 300 项，华为新增或改版后需重跑脚本；出现没见过的级别 / 授权方式 / 分类时脚本会在写入前失败并打印该值，补一行映射即可。
3. **`request` 不替调用方分组** —— 一次传多个权限时系统只弹一个汇总框，哪些权限该一起申请是宿主策略。
4. **拒绝一次即静默** —— 在 `7.0.0.111` 上用户拒绝一次后系统不再弹框，且状态跨重启持久化；
   `request` 只能如实报出 `needsSettings`，真正让用户重新授权还得靠"设置 > 应用 > 权限"（或卸载重装）。

### 未来优化

- **发布到 pub.dev** —— 目前 `publish_to: none`，作为 Git / path 依赖使用；发布前需补英文 description 与独立仓。
- **示例真机自动化** —— 把"点允许"这一步用 `uitest` 驱动，纳入 CI。

---

## 九、总结

实现一个只面向 OHOS 的 Flutter 插件，路径可以概括为三步：

```
1. 定契约 ── 先定通道名/方法名/入参/结果码，Dart 与 ArkTS 两侧按同一份契约写
2. 补上下文 ── 需要 UIAbilityContext 的能力（权限弹窗、窗口、相机）一律走 AbilityAware，不靠宿主注入
3. 留证据 ── 单元测试锁契约、integration_test 锁连通性、assembleHap 锁编译，三者都能在无真机时跑
4. 留余地 ── 一次申请就把系统给的原值与附带明细（是否弹框、失败原因）全带上，Dart 侧再派生语义；以后要更多细节只加可选字段，调用方式不变
```

`harmony_permission` 的落地规模：`ohos/` 侧 1 个 ArkTS 实现类 + 5 个模板文件，Dart 侧 2 个文件
（`harmony_permission.dart`、生成的 `permissions.g.dart`），`pubspec.yaml` 增 5 行注册与元数据；
宿主侧唯一需要改的是 `module.json5` 里声明权限 —— 这也正是它想省掉的那部分重复劳动。

---

## 参考文档

- [项目仓库](https://atomgit.com/oh-flutter/harmony_permission)
- [HarmonyOS 应用权限列表](https://developer.huawei.com/consumer/cn/doc/doccenter-capabilities/app-permissions)
- [requestPermissionsFromUser](https://developer.huawei.com/consumer/cn/doc/harmonyos-references/js-apis-abilityaccessctrl)
- [HarmonyOS Flutter 适配指南](https://atomgit.com/cpf-flutter/flutter_flutter)

---

## 开源协议

MIT，详见 [LICENSE](../LICENSE)。
