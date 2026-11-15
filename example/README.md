# harmony_permission_example

`harmony_permission` 的可运行示例（HarmonyOS / OpenHarmony）。

插件本身没有界面，这个 app 就是一个最小的**权限控制面板**：选一个权限 → 点 `check` / `request` / `ensure` → 结果与权限 metadata 实时打印。

```bash
flutter pub get
flutter run -d <ohos-device>
# 只想验证能编过：
flutter build hap --debug --no-codesign
```

> **首次构建前**先复制签名配置模板（`ohos/build-profile.json5` 不入库——DevEco 生成的文件只适用于本机，含本机签名信息）：
>
> ```bash
> cp ohos/build-profile.example.json5 ohos/build-profile.json5
> ```
>
> 然后在 DevEco Studio 里打开 `ohos` → `File > Project Structure > Signing Configs` → 勾 `Automatically generate signature`。
> 校验闸门：本仓库的 `test/architecture/no_signing_material_test.dart` 会在签名材料被 `git add` 时直接报错。

## 查权限：权限列表

下拉只放了演示用的几条，267 条全量在「权限列表」里（下拉右侧的按钮进去）。四个维度都能筛，互相是「与」：

| 维度 | 控件 | 说明 |
| --- | --- | --- |
| 分类 | 单选 chip | 官方五个分类页；选中某类后右上角显示该页的官方更新时间 |
| 级别 | 单选 chip | `normal` / `system_basic` / `system_core` |
| 授权方式 | 单选 chip | `system_grant` / `user_grant` / `manual_settings` |
| 起始版本 | 双端滑块 | `since` 是连续数值（当前 6~26），滑块两端即区间上下界；拉满＝不限。想确认「我目标 API 24，能用哪些」就把右端拖到 24 |

再加关键字搜索（命中权限名 / 枚举名 / 官方说明）。有点选就回填到控制面板，所以它是「挑权限」的主入口，不只是查询表。任何筛选生效时摘要行出「重置筛选」。

## 示例宿主声明了哪些权限

`ohos/entry/src/main/module.json5` 里声明了三个 `normal` 级、`user_grant`、**不需要 ACL** 的权限，装到设备上就能弹框：

| 权限 | level | grantMode | category | needsAcl |
| --- | --- | --- | --- | --- |
| `ohos.permission.CAMERA` | `normal` | `user_grant` | 开放权限（用户授权） | 否 |
| `ohos.permission.MICROPHONE` | `normal` | `user_grant` | 开放权限（用户授权） | 否 |
| `ohos.permission.APPROXIMATELY_LOCATION` | `normal` | `user_grant` | 开放权限（用户授权） | 否 |

> ACL（`acls`）只约束「受限开放权限」这一类（`OhosPermission.needsAcl`）；其余权限只要在 `module.json5` 里声明 + 运行时申请即可。

## 反向演示：ACL 没配好会怎样

页面上有一块「ACL 受限权限演示」卡片（宽屏在左栏，竖屏在 AppBar 的「ACL 演示与说明」弹窗里），针对 `ohos.permission.READ_PASTEBOARD`（`system_basic` / `user_grant` / `needsAcl`）演示**被拒绝**的链路。它**故意不声明、不给 ACL**，三个按钮的预期结果：

| 操作 | 预期结果 |
| --- | --- |
| `check(READ_PASTEBOARD)` | `false`（未声明 = 未授予） |
| `request(READ_PASTEBOARD)` | 不弹框，结果 `false`（系统只对已声明的权限弹框） |
| 直接读剪贴板 | 拿到空内容（`Clipboard.getData` 回 `null`/空串） |

另一种失败形态是**声明了但签名 Profile 没带 `acls`**：那不是运行期拒绝，而是安装直接失败（`install failed due to grant request permissions failed`）。要复现它，把 `READ_PASTEBOARD` 加进 `module.json5` 再装即可 —— 装不上是预期，验完记得撤掉。

要在示例里真正跑通读剪贴板：先在 AppGallery Connect 给这个包名申请 ACL、拿到带 `acls` 的 Profile，再把权限加进 `requestPermissions`。

## 文件

| 文件 | 作用 |
| --- | --- |
| `lib/main.dart` | 控制面板（三条 API 各一个按钮 + 权限信息卡片（标签 + 说明 + 变更说明 + 该分类的官方更新时间与快照同步时间）+ ACL 被拒绝演示）；`request` 的结果会把 `dialogShown` 翻成人话：已授予 / 本次拒绝 / 系统不再弹框需去设置。布局随宽度自适应：宽屏左右分栏，竖屏控制项固定顶部、结果区独立滚动（可清空 / 可选中复制），ACL 演示与说明收进 AppBar 的弹窗 |
| `lib/permissions_browser.dart` | 权限列表（267 条）：分类 / 级别 / 授权方式 / 起始版本四个维度筛选 + 关键字搜索，点一行回填到控制面板。筛选条件抽成 `PermissionFilter`，可脱离界面单测 |
| `lib/permission_badges.dart` | 权限标签（级别 / 授权方式 / 分类页 / 需 ACL / since / `变更 API x`），控制面板与列表页共用，保证同一条权限在两处长得一样。变更徽标的版本取变更说明里出现过的最大 API 版本（官方句子按时间顺序写，如「在API 9-19，…；从API 20开始，…」），共 41 条权限带变更说明 |
| `lib/api_walkthrough.dart` | `check` / `request` / `ensure` 走查（读代码用，含 `stdout` 打印） |
| `lib/ensure_quietly.dart` | 通道不在（Android / iOS）时降级为 `false` / 空 Map 的三个薄封装 |
| `lib/pasteboard_permission.dart` | 应用侧封装参考实现（权限策略与降级） |
| `test/widget_test.dart` | 界面单元测试（通道契约、明细三态文案、结果区清空、宽窄布局、异常降级、权限列表四个维度筛选），不需要真机 |
| `integration_test/permission_test.dart` | 真机通道连通性（只跑不弹窗的 `check`） |

## 测试

```bash
flutter test                                   # 单元测试
flutter test integration_test -d <ohos-device>  # 真机（需已签名可安装）
```
