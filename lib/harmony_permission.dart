import 'package:flutter/services.dart';

import 'src/permissions.g.dart';

export 'src/permissions.g.dart';

/// 鸿蒙运行时权限的通用申请通道。
///
/// 只做三件事：查询状态、申请授权、把结果按枚举返回。权限用
/// [OhosPermission]（由 `tool/sync_permissions.dart` 从官方文档生成的
/// 267 个名字）而不是字符串 —— 拼错会编译报错，也不会写出一个文档里不存在的权限。
///
/// 两点前提，缺一个都申请不到：
/// 1. 宿主应用先在 `ohos/entry/src/main/module.json5` 的 `requestPermissions` 里声明；
///    `user_grant` 权限还要写 `reason`（资源字符串）与 `usedScene`。
/// 2. ACL 受限权限（`availableLevel = system_basic`）要求签名 Profile 带 `acls`，
///    否则安装或申请会失败。
///
/// 只实现 OHOS；其他平台调用会抛 [MissingPluginException]，调用方自行兜底。
class HarmonyPermission {
  const HarmonyPermission._();

  static const MethodChannel _channel = MethodChannel('harmony_permission');

  /// 查询是否已授权（不弹窗）。
  static Future<bool> check(OhosPermission permission) async {
    return await _channel.invokeMethod<bool>('check', <String, Object?>{
          'permission': permission.value,
        }) ??
        false;
  }

  /// 申请一组权限，返回每个权限的完整结果。
  ///
  /// 只应在用户主动触发、且确实需要该能力时调用 —— 启动即申请会被判
  /// 「频繁申请权限」。一次申请多个时，系统只弹一个汇总框。
  ///
  /// 返回值里既有「成没成」（`result.granted`），也有「为什么」：
  /// [PermissionRequestResult.dialogShown] 说明本次是否真的弹了框，
  /// [PermissionRequestResult.errorReason] 说明申请为什么无效。只要 bool 的调用方
  /// 直接读 `granted` 即可，不需要第二个方法。
  ///
  /// 返回的 Map **只包含系统真的回报过的权限**：系统可能过滤掉未声明的权限，也可能
  /// 换顺序，所以这里按系统回报的权限名配对，而不是拿入参下标硬对。取值请写成
  /// `results[p]?.granted ?? false`，别用 `results[p]!`。
  ///
  /// OHOS 侧还会因「UIAbilityContext 未就绪」「系统服务异常」等原因抛
  /// [PlatformException]（非 OHOS 平台抛 [MissingPluginException]）；需要静默兜底的
  /// 调用方参考 `example/lib/ensure_quietly.dart`。
  static Future<Map<OhosPermission, PermissionRequestResult>> request(
    List<OhosPermission> permissions,
  ) async {
    if (permissions.isEmpty) {
      return <OhosPermission, PermissionRequestResult>{};
    }
    final List<Object?>? rows = await _channel.invokeListMethod<Object?>(
      'request',
      <String, Object?>{
        'permissions': <String>[
          for (final OhosPermission permission in permissions) permission.value,
        ],
      },
    );
    final Map<OhosPermission, PermissionRequestResult> detailed =
        <OhosPermission, PermissionRequestResult>{};
    final List<Object?> items = rows ?? const <Object?>[];
    for (int i = 0; i < items.length; i++) {
      final Object? raw = items[i];
      final Map<Object?, Object?> item =
          raw is Map ? raw : const <Object?, Object?>{};
      final Object? reported = item['permission'];
      // 优先信系统回报的权限名；只有它缺失时才退回入参下标。
      final OhosPermission? named =
          reported is String ? OhosPermission.fromValue(reported) : null;
      final OhosPermission? permission =
          named ?? (i < permissions.length ? permissions[i] : null);
      if (permission == null) {
        continue;
      }
      detailed[permission] = PermissionRequestResult(
        permission: permission,
        code: (item['authResult'] as int?) ?? -1,
        dialogShown: item['dialogShown'] as bool?,
        errorReason: PermissionErrorReason.fromCode(item['errorReason'] as int?),
      );
    }
    return detailed;
  }

  /// 已授权直接返回 true；未授权则申请一次。
  static Future<bool> ensure(OhosPermission permission) async {
    if (await check(permission)) {
      return true;
    }
    final Map<OhosPermission, PermissionRequestResult> results =
        await request(<OhosPermission>[permission]);
    return results[permission]?.granted ?? false;
  }
}

/// 一次申请中单个权限的结果：[HarmonyPermission.request] 的返回值元素，
/// 既给「成没成」，也给「本次是否真的弹了框」与失败原因。
///
/// 鸿蒙的 `authResults` 只有 `0` / `-1` / `2` 三种值，光看它无法分辨
/// 「用户刚在弹框里点了拒绝」和「系统压根没弹框」—— 后者再怎么调 [request]
/// 也不会弹，只能引导用户去设置页。
class PermissionRequestResult {
  const PermissionRequestResult({
    required this.permission,
    required this.code,
    this.dialogShown,
    this.errorReason,
  });

  /// 系统回报的权限名（一般与申请时一致）。
  final OhosPermission permission;

  /// `0` 已授予 / `-1` 未授予 / `2` 无效请求（未声明、权限名不存在 …）。
  final int code;

  /// 本次是否真的弹出了授权框；`null` 表示系统没给这个字段（API < 12）。
  final bool? dialogShown;

  /// 申请失败的原因（API 18+，旧系统为 `null`）。调用方直接比常量即可：
  ///
  /// ```dart
  /// if (detail.errorReason == PermissionErrorReason.notDeclared) { … }
  /// ```
  ///
  /// 判断「要不要引导去设置页」请用 [needsSettings]，别自己拿原因码拼。
  final PermissionErrorReason? errorReason;

  bool get granted => code == 0;

  /// 用户在这次的弹框里点了拒绝（还能再申请一次，看系统策略）。
  bool get deniedThisTime => !granted && dialogShown == true;

  /// 系统没有弹框、只能引导用户去「设置 > 应用 > 权限」手动开启的情况。
  ///
  /// 先看 [errorReason]：权限名/声明问题、前置条件不满足、隐私声明没同意、系统服务
  /// 异常都不是「去设置页」能解决的 —— 把用户往设置里指只会白跑一趟。
  bool get needsSettings {
    if (granted) {
      return false;
    }
    final PermissionErrorReason? reason = errorReason;
    if (reason != null) {
      if (reason == PermissionErrorReason.manualSettingsOnly) {
        return true;
      }
      if (_notSolvedInSettings.contains(reason)) {
        return false;
      }
    }
    // 经典组合：之前拒过，系统已经不再弹框。
    return code == -1 && dialogShown == false;
  }

  /// 去设置页也解决不了的原因：要么得开发者改代码，要么得先在应用内满足前置条件。
  ///
  /// 用 `final` 而不是 `const`：[PermissionErrorReason] 重写了 `==`，常量集合不允许。
  static final Set<PermissionErrorReason> _notSolvedInSettings =
      <PermissionErrorReason>{
    PermissionErrorReason.invalidName,
    PermissionErrorReason.notDeclared,
    PermissionErrorReason.preconditionNotMet,
    PermissionErrorReason.privacyNotAgreed,
    PermissionErrorReason.serviceError,
  };

  /// 申请本身无效（没声明、权限名拼错 …），不是用户拒绝。
  bool get invalidRequest => code == 2;

  @override
  bool operator ==(Object other) =>
      other is PermissionRequestResult &&
      other.permission == permission &&
      other.code == code &&
      other.dialogShown == dialogShown &&
      other.errorReason == errorReason;

  @override
  int get hashCode => Object.hash(permission, code, dialogShown, errorReason);

  @override
  String toString() => 'PermissionRequestResult(${permission.value}, '
      'code: $code, dialogShown: $dialogShown, '
      'errorReason: ${errorReason?.toString() ?? '—'})';
}

/// 申请失败的原因（对应原生 `errorReasons`，API 18+）。
///
/// 用常量类而不是 `enum`：官方以后可能新增码值，[fromCode] 遇到不认识的值不会
/// 丢信息，而是回一个带原始 [code] 的实例，[message] 里写明「未知原因码」。
class PermissionErrorReason {
  const PermissionErrorReason(this.code, this.message);

  /// 原生回传的码值。
  final int code;

  /// 一句话中文说明，已包含「该怎么处理」的提示。
  final String message;

  /// `0` 本次请求有效 —— 注意这不等于已授予，授予与否看
  /// [PermissionRequestResult.granted]。
  static const PermissionErrorReason ok = PermissionErrorReason(0, '请求有效');

  /// `1` 权限名格式或取值不对。
  static const PermissionErrorReason invalidName =
      PermissionErrorReason(1, '权限名格式或取值不对');

  /// `2` 权限没在 `module.json5` 的 `requestPermissions` 里声明。
  static const PermissionErrorReason notDeclared =
      PermissionErrorReason(2, '未在 module.json5 的 requestPermissions 里声明');

  /// `3` 申请前置条件不满足（目前仅见于定位权限）。
  static const PermissionErrorReason preconditionNotMet =
      PermissionErrorReason(3, '申请前置条件不满足（目前仅见于定位权限）');

  /// `4` 用户还没同意隐私声明，要先引导同意再申请。
  static const PermissionErrorReason privacyNotAgreed =
      PermissionErrorReason(4, '用户尚未同意隐私声明，需先引导同意');

  /// `5` 该权限不走弹框申请，得用系统规定的授权方式。
  static const PermissionErrorReason dialogNotSupported =
      PermissionErrorReason(5, '该权限不支持弹框申请，需改用其它授权方式');

  /// `6` 该权限属于 `manual_settings`，只能去设置页手动开（API 21+）。
  static const PermissionErrorReason manualSettingsOnly =
      PermissionErrorReason(6, '该权限只能在设置页手动授权');

  /// `12` 系统服务异常，可稍后重试。
  static const PermissionErrorReason serviceError =
      PermissionErrorReason(12, '系统服务异常，可稍后重试');

  static const Map<int, PermissionErrorReason> _known =
      <int, PermissionErrorReason>{
    0: ok,
    1: invalidName,
    2: notDeclared,
    3: preconditionNotMet,
    4: privacyNotAgreed,
    5: dialogNotSupported,
    6: manualSettingsOnly,
    12: serviceError,
  };

  /// 码值转实例：`null` 原样返回（旧系统没这个字段），未知码回带原始码的实例。
  static PermissionErrorReason? fromCode(int? code) {
    if (code == null) {
      return null;
    }
    return _known[code] ?? PermissionErrorReason(code, '未知原因码 $code');
  }

  /// 是否值得原样重试（只有服务异常属于这一类）。
  bool get retryable => code == 12;

  /// 按码值比较：手搓的 `PermissionErrorReason(2, …)` 与 [notDeclared] 相等。
  @override
  bool operator ==(Object other) =>
      other is PermissionErrorReason && other.code == code;

  @override
  int get hashCode => code.hashCode;

  @override
  String toString() => '$message（code: $code）';
}
