import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:harmony_permission/harmony_permission.dart';

// `check` / `ensure` 的单测：之前只有 request 有覆盖，而 ensure 是调用方用得最多的
// 那个（先查后申），三条分支必须锁住。
const MethodChannel _channel = MethodChannel('harmony_permission');

void _mock(Future<Object?> Function(MethodCall call) handler) {
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      .setMockMethodCallHandler(_channel, handler);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(_channel, null);
  });

  group('check', () {
    test('通道的 true / false 原样透出，入参是权限全名', () async {
      _mock((MethodCall call) async {
        expect(call.method, 'check');
        expect(
          (call.arguments as Map<Object?, Object?>)['permission'],
          'ohos.permission.CAMERA',
        );
        return true;
      });
      expect(await HarmonyPermission.check(OhosPermission.camera), isTrue);

      _mock((MethodCall call) async => false);
      expect(await HarmonyPermission.check(OhosPermission.camera), isFalse);
    });

    test('通道回 null 当作 false，不抛异常', () async {
      _mock((MethodCall call) async => null);
      expect(await HarmonyPermission.check(OhosPermission.camera), isFalse);
    });

    test('原生明确报错时抛 PlatformException，由调用方兜底', () async {
      // 原生在取不到 accessTokenId 时回 no_token_id，而不是假装「没授权」。
      _mock((MethodCall call) async {
        throw PlatformException(
          code: 'no_token_id',
          message: '取不到应用的 accessTokenId',
        );
      });

      await expectLater(
        HarmonyPermission.check(OhosPermission.camera),
        throwsA(isA<PlatformException>()),
      );
    });
  });

  group('ensure', () {
    test('已授权：只查一次，不发申请', () async {
      final List<String> methods = <String>[];
      _mock((MethodCall call) async {
        methods.add(call.method);
        return true;
      });

      expect(await HarmonyPermission.ensure(OhosPermission.camera), isTrue);
      expect(methods, <String>['check']);
    });

    test('未授权：查一次再申请一次，按申请结果作答', () async {
      final List<String> methods = <String>[];
      _mock((MethodCall call) async {
        methods.add(call.method);
        if (call.method == 'check') {
          return false;
        }
        return <Object?>[
          <Object?, Object?>{
            'permission': 'ohos.permission.CAMERA',
            'authResult': 0,
            'dialogShown': true,
          },
        ];
      });

      expect(await HarmonyPermission.ensure(OhosPermission.camera), isTrue);
      expect(methods, <String>['check', 'request']);
    });

    test('用户在弹框里拒绝：ensure 回 false', () async {
      _mock((MethodCall call) async {
        if (call.method == 'check') {
          return false;
        }
        return <Object?>[
          <Object?, Object?>{
            'permission': 'ohos.permission.CAMERA',
            'authResult': -1,
            'dialogShown': true,
          },
        ];
      });

      expect(await HarmonyPermission.ensure(OhosPermission.camera), isFalse);
    });

    test('系统没回这条权限（被过滤）：按 false 处理，不抛异常', () async {
      _mock((MethodCall call) async {
        if (call.method == 'check') {
          return false;
        }
        return <Object?>[];
      });

      expect(await HarmonyPermission.ensure(OhosPermission.camera), isFalse);
    });
  });
}
