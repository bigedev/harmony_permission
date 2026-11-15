// 跨语言契约闸门：通道名与「原生要回的字段名」在 Dart / ArkTS 两侧各写一份，
// 改一边忘了另一边只会在真机上炸，所以在这里静态比对。
//
// 维护方式：新增方法或字段时同步改本文件的期望列表 —— 触发失败比线上静默丢字段好。

import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:harmony_permission/harmony_permission.dart';

const String _pluginPath =
    'ohos/src/main/ets/components/plugin/HarmonyPermissionPlugin.ets';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Dart ↔ ArkTS 通道契约', () {
    late String source;

    setUpAll(() {
      final File file = File(_pluginPath);
      expect(file.existsSync(), isTrue,
          reason: '找不到 ArkTS 实现：$_pluginPath（测试需在仓库根运行）');
      source = file.readAsStringSync();
    });

    test('通道名两侧一致，且 Dart 调的就是这个名字', () async {
      final RegExpMatch? match =
          RegExp(r"CHANNEL_NAME\s*:\s*string\s*=\s*'([^']+)'").firstMatch(source);
      expect(match, isNotNull, reason: 'ArkTS 侧找不到 CHANNEL_NAME 常量');
      final String channelName = match!.group(1)!;

      // Dart 侧名字是私有的，用「打桩能不能命中」间接验证。
      late MethodCall captured;
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(MethodChannel(channelName),
              (MethodCall call) async {
        captured = call;
        return true;
      });
      addTearDown(() {
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(MethodChannel(channelName), null);
      });

      await HarmonyPermission.check(OhosPermission.camera);
      expect(captured.method, 'check');
    });

    test('ArkTS 侧实现了 check / request 两个方法名', () {
      for (final String method in <String>['check', 'request']) {
        expect(source, contains("call.method === '$method'"),
            reason: 'ArkTS 侧没有处理方法 $method');
      }
    });

    test('request 结果里的字段名与 Dart 侧读的键一致', () {
      for (final String key in <String>[
        'permission',
        'authResult',
        'dialogShown',
        'errorReason',
      ]) {
        expect(source, contains("'$key'"),
            reason: 'ArkTS 侧没有回字段 $key');
      }
    });
  });
}
