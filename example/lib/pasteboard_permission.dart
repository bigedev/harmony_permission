// 调用方的**参考实现**：把「本应用要哪个权限、通道不在时怎么降级」收成一个类。
//
// 为什么这一段不在包里：包只提供通用通道（任意 `OhosPermission` → 查询 / 申请），
// 不知道宿主声明了哪些权限、也不知道签名 Profile 带没带 ACL。哪个权限算「本应用
// 需要」、申请失败要不要提示用户去设置、日志打到哪儿，都是宿主的策略 —— 宿主照
// 抄这一份即可。
//
// 这份实现取自一个真实宿主应用：日志收成可选回调，复制到工程后换成自己的
// logger 即可。
//
// 复制后调用点只有两行：
//
//     if (await PasteboardPermission.ensure()) { /* 再读一次剪贴板 */ }
//     if (await PasteboardPermission.has()) { /* 决定按钮是否置灰 */ }

import 'package:flutter/services.dart';
import 'package:harmony_permission/harmony_permission.dart';

/// 剪贴板**读**权限（`ohos.permission.READ_PASTEBOARD`）。
///
/// 鸿蒙把系统剪贴板的**写**开放给所有应用（`Clipboard.setData` 不需要权限），
/// **读**才是 ACL 受限权限（`availableLevel = system_basic`、`grantMode = user_grant`）：
/// 缺权限时 `Clipboard.getData` 只回空数据，而且**不会**替应用弹授权框。
///
/// 申请走通用通道 [HarmonyPermission]，这里只负责「本应用要哪个权限、通道不在时怎么降级」。
/// 声明在宿主的 `ohos/entry/src/main/module.json5`，签名 Profile 还需带该权限的 acls。
abstract final class PasteboardPermission {
  /// 由包里的生成枚举提供，不再手写字符串。
  static const OhosPermission read = OhosPermission.readPasteboard;

  /// 日志出口：宿主替换成自己的 logger（默认丢弃）。
  static void Function(String message) log = (String message) {};

  /// 是否已授予（不弹窗）；通道不存在（Android 等）时按「没有」处理。
  static Future<bool> has() => _guard(() => HarmonyPermission.check(read));

  /// 已授权直接用，否则申请一次。
  ///
  /// **只在用户主动粘贴、且系统剪贴板读不到内容时调用** —— 启动或进入编辑态就申请
  /// 会被判「频繁申请权限」，也会平白打断阅读。
  static Future<bool> ensure() => _guard(() => HarmonyPermission.ensure(read));

  static Future<bool> _guard(Future<bool> Function() action) async {
    try {
      return await action();
    } on MissingPluginException {
      return false;
    } on PlatformException catch (error) {
      log('权限通道异常：${error.code} ${error.message}');
      return false;
    }
  }
}
