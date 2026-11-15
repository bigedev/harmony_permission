// 走查整个对外接口：check → request → ensure，以及每个调用点都得自己处理的一件事
// （通道不在时怎么办）。
//
// 这份文件是用来**读**的，不是用来跑的：`harmony_permission` 只是
// `@ohos.abilityAccessCtrl` 之上的一层 MethodChannel，调用只有在 OpenHarmony 设备上
// 运行的 Flutter 应用里才会返回结果。可运行的版本是 `lib/main.dart`（同样 API 的一个
// 小控制面板）；这一份把结果打印出来，适合当编辑器里的参考。
//
// 有两件事插件无法代劳：
//   1. 在宿主的 `ohos/entry/src/main/module.json5` 里声明权限（`requestPermissions`）。
//      `user_grant` 权限还要写 `reason`（字符串资源）与 `usedScene`。
//   2. 权限受限（`availableLevel = system_basic`）时，签名 Profile 里要带上对应的 ACL，
//      否则安装直接失败（"install failed due to grant request permissions failed"）。
//
// 授权弹窗需要的 UIAbilityContext 由插件自行取得：实现了 `AbilityAware`，引擎在 attach
// UIAbility 时把它送进来，`EntryAbility` 无需任何注入。只有引擎还没 attach UIAbility
// 就调 `request`，才会拿到 `no_ability_context`。

import 'dart:io';

import 'package:flutter/services.dart';
import 'package:harmony_permission/harmony_permission.dart';

import 'ensure_quietly.dart';

Future<void> main() async {
  // ---------------- 1. 只查询，不弹窗 ----------------
  //
  // `check` 对应 `atManager.checkAccessTokenSync`。用它决定 UI 显示什么
  // （「已授权」/「去设置」），但不要拿它当"申请前的信任凭证"：它和 `ensure` 读的是
  // 同一个事实来源，只是不弹框。
  final bool canReadPasteboard = await checkQuietly(OhosPermission.readPasteboard);
  stdout.writeln('READ_PASTEBOARD granted: $canReadPasteboard');

  // ---------------- 2. 一次申请多个权限 ----------------
  //
  // `request` 返回以传入枚举为键的 Map，调用方不用把一串码值再对回权限名。
  // 一次调用 = 系统只弹一个汇总框（这是平台行为，不是插件加的）。
  //
  // 每个值都是 `PermissionRequestResult`：`.granted` 回答成没成，同一个对象还回答
  // *为什么* —— `dialogShown`（API 12+）与 `errorReason`（API 18+）把一个 `false`
  // 拆成三种：用户刚在弹框里点了拒绝、系统已经不再弹框（该引导去设置页）、申请本身
  // 无效（没在 module.json5 声明）。缺字段就是 null，旧系统不会被误判成
  // "没弹框 → 去设置页"。
  //
  // 只在用户主动触发时调用：启动即申请会被判「频繁申请权限」。
  final Map<OhosPermission, PermissionRequestResult> batch =
      await requestQuietly(<OhosPermission>[
    OhosPermission.camera,
    OhosPermission.microphone,
  ]);
  batch.forEach((OhosPermission permission, PermissionRequestResult result) {
    stdout.writeln('${permission.value}: granted=${result.granted}'
        ' dialogShown=${result.dialogShown}'
        ' needsSettings=${result.needsSettings}'
        ' errorReason=${result.errorReason}'
        ' (${permission.level}/${permission.grantMode}/since ${permission.since})');
  });

  // ---------------- 3. 最常见的调用点：ensure ----------------
  //
  // `ensure` = 先 check，未授予才走一次 `request`。粘贴读不到内容时就该是这个形状：
  // 先读、问一次、再读。完整封装见 `pasteboard_permission.dart`。
  final bool canPaste = await ensureQuietly(OhosPermission.readPasteboard);
  if (canPaste) {
    final ClipboardData? data = await Clipboard.getData(Clipboard.kTextPlain);
    stdout.writeln('clipboard text: ${data?.text ?? ''}');
  }

  // ---------------- 4. 读 metadata，而不是硬编码字符串 ----------------
  //
  // 每个枚举项都带着官方文档的说法，于是「这个要弹框」「这个自 API 11 起可用」这类
  // 分支都能靠数据说话。
  final OhosPermission? parsed = OhosPermission.fromValue('ohos.permission.READ_PASTEBOARD');
  stdout.writeln('parsed: ${parsed?.name} needsUserGrant=${parsed?.needsUserGrant}');
}
