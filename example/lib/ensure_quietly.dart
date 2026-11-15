// 三个「通道不在也不炸」的薄封装：`check` / `request` / `ensure`。
//
// 为什么示例里要包一层：`harmony_permission` 只有 OHOS 实现，Android / iOS 上
// MethodChannel 会抛 [MissingPluginException]。把异常吞掉换成「没有权限」，
// 调用点就不用写 `if (Platform.isOhos)`，UI 反应也一致 —— 拿不到权限和拿不到
// 通道，对用户来说是同一件事。

import 'dart:io';

import 'package:flutter/services.dart';
import 'package:harmony_permission/harmony_permission.dart';

/// 查询是否已授权，不弹窗；通道不存在时按「没有」处理。
Future<bool> checkQuietly(OhosPermission permission) async {
  try {
    return await HarmonyPermission.check(permission);
  } on MissingPluginException {
    return false;
  } on PlatformException catch (error) {
    stderr.writeln('permission channel failed: ${error.code} ${error.message}');
    return false;
  }
}

/// 申请一组权限；通道不存在时返回空 Map（调用方按「都没给」处理）。
Future<Map<OhosPermission, PermissionRequestResult>> requestQuietly(
  List<OhosPermission> permissions,
) async {
  try {
    return await HarmonyPermission.request(permissions);
  } on MissingPluginException {
    return <OhosPermission, PermissionRequestResult>{};
  } on PlatformException catch (error) {
    stderr.writeln('permission channel failed: ${error.code} ${error.message}');
    return <OhosPermission, PermissionRequestResult>{};
  }
}

/// 已授权直接用，否则申请一次；通道不存在时返回 `false`。
Future<bool> ensureQuietly(OhosPermission permission) async {
  try {
    return await HarmonyPermission.ensure(permission);
  } on MissingPluginException {
    return false;
  } on PlatformException catch (error) {
    stderr.writeln('permission channel failed: ${error.code} ${error.message}');
    return false;
  }
}
