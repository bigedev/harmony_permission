import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:harmony_permission/harmony_permission.dart';

/// 单元测试里没有 ArkTS 侧实现，所以把通道挡在 Dart 层：验证 `request` 的方法名、
/// 入参契约，以及 `authResults` + `dialogShownResults` + `errorReasons` 三个数组
/// 怎么拼成可读的状态。
const MethodChannel _channel = MethodChannel('harmony_permission');

void _mock(Future<Object?> Function(MethodCall call) handler) {
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      .setMockMethodCallHandler(_channel, handler);
}

Map<Object?, Object?> _item(
  String permission,
  int authResult, {
  bool? dialogShown,
  int? errorReason,
}) {
  return <Object?, Object?>{
    'permission': permission,
    'authResult': authResult,
    'dialogShown': ?dialogShown,
    'errorReason': ?errorReason,
  };
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(_channel, null);
  });

  test('request 的通道契约：方法名与入参', () async {
    late MethodCall captured;
    _mock((MethodCall call) async {
      captured = call;
      return <Object?>[_item('ohos.permission.CAMERA', 0, dialogShown: true)];
    });

    await HarmonyPermission.request(<OhosPermission>[OhosPermission.camera]);

    expect(captured.method, 'request');
    expect(
      (captured.arguments as Map<Object?, Object?>)['permissions'],
      <Object?>['ohos.permission.CAMERA'],
    );
  });

  test('空列表不发通道调用，直接返回空 Map', () async {
    _mock((MethodCall call) async => throw StateError('不该被调用'));

    final Map<OhosPermission, PermissionRequestResult> result =
        await HarmonyPermission.request(<OhosPermission>[]);

    expect(result, isEmpty);
  });

  test('已授予：granted 为真，没弹框也不影响', () async {
    _mock((MethodCall call) async => <Object?>[
          _item('ohos.permission.CAMERA', 0, dialogShown: false),
        ]);

    final PermissionRequestResult detail =
        (await HarmonyPermission.request(<OhosPermission>[
      OhosPermission.camera,
    ]))[OhosPermission.camera]!;

    expect(detail.granted, isTrue);
    expect(detail.dialogShown, isFalse);
    expect(detail.deniedThisTime, isFalse);
    expect(detail.needsSettings, isFalse);
  });

  test('弹了框但用户拒绝：deniedThisTime，不是 needsSettings', () async {
    _mock((MethodCall call) async => <Object?>[
          _item('ohos.permission.CAMERA', -1, dialogShown: true),
        ]);

    final PermissionRequestResult detail =
        (await HarmonyPermission.request(<OhosPermission>[
      OhosPermission.camera,
    ]))[OhosPermission.camera]!;

    expect(detail.granted, isFalse);
    expect(detail.deniedThisTime, isTrue);
    expect(detail.needsSettings, isFalse);
  });

  test('系统没弹框：needsSettings，提示去设置页', () async {
    _mock((MethodCall call) async => <Object?>[
          _item('ohos.permission.CAMERA', -1, dialogShown: false),
        ]);

    final PermissionRequestResult detail =
        (await HarmonyPermission.request(<OhosPermission>[
      OhosPermission.camera,
    ]))[OhosPermission.camera]!;

    expect(detail.granted, isFalse);
    expect(detail.deniedThisTime, isFalse);
    expect(detail.needsSettings, isTrue);
  });

  test('无效请求（权限没声明）：invalidRequest 带上原因码', () async {
    _mock((MethodCall call) async => <Object?>[
          _item('ohos.permission.READ_PASTEBOARD', 2,
              dialogShown: false, errorReason: 2),
        ]);

    final PermissionRequestResult detail =
        (await HarmonyPermission.request(<OhosPermission>[
      OhosPermission.readPasteboard,
    ]))[OhosPermission.readPasteboard]!;

    expect(detail.granted, isFalse);
    expect(detail.invalidRequest, isTrue);
    expect(detail.errorReason, PermissionErrorReason.notDeclared);
    expect(detail.errorReason!.code, 2);
    expect(detail.errorReason!.message, contains('module.json5'));
    expect(detail.errorReason!.retryable, isFalse);
    // 无效请求不是「用户拒绝」，不该被引导去设置页
    expect(detail.needsSettings, isFalse);
  });

  test('未知原因码不丢信息：保留原始 code 并在 message 里点明', () async {
    _mock((MethodCall call) async => <Object?>[
          _item('ohos.permission.CAMERA', -1, dialogShown: false, errorReason: 99),
        ]);

    final PermissionRequestResult detail =
        (await HarmonyPermission.request(<OhosPermission>[
      OhosPermission.camera,
    ]))[OhosPermission.camera]!;

    expect(detail.errorReason!.code, 99);
    expect(detail.errorReason!.message, contains('99'));
  });

  test('系统过滤掉未声明的权限时，按回报名配对而不是入参下标', () async {
    // 官方行为：requestPermissionsFromUser 可能不返回未声明的权限。
    _mock((MethodCall call) async => <Object?>[
          _item('ohos.permission.MICROPHONE', 0, dialogShown: true),
        ]);

    final Map<OhosPermission, PermissionRequestResult> result =
        await HarmonyPermission.request(<OhosPermission>[
      OhosPermission.camera,
      OhosPermission.microphone,
    ]);

    // CAMERA 被过滤：它不该出现在结果里，更不该顶着 MICROPHONE 的结果。
    expect(result.containsKey(OhosPermission.camera), isFalse);
    expect(result[OhosPermission.microphone]!.granted, isTrue);
  });

  test('系统换了顺序时按回报名配对', () async {
    _mock((MethodCall call) async => <Object?>[
          _item('ohos.permission.MICROPHONE', -1, dialogShown: false),
          _item('ohos.permission.CAMERA', 0, dialogShown: true),
        ]);

    final Map<OhosPermission, PermissionRequestResult> result =
        await HarmonyPermission.request(<OhosPermission>[
      OhosPermission.camera,
      OhosPermission.microphone,
    ]);

    expect(result[OhosPermission.camera]!.granted, isTrue);
    expect(result[OhosPermission.microphone]!.granted, isFalse);
  });

  test('结果里认不出的权限名不会顶替入参', () async {
    _mock((MethodCall call) async => <Object?>[
          _item('ohos.permission.NOT_A_REAL_PERMISSION', 0, dialogShown: true),
        ]);

    final Map<OhosPermission, PermissionRequestResult> result =
        await HarmonyPermission.request(<OhosPermission>[OhosPermission.camera]);

    // 认不出的名字退回入参下标，对应到 CAMERA，但 permission 字段仍是入参那条。
    expect(result[OhosPermission.camera]!.permission, OhosPermission.camera);
    expect(result[OhosPermission.camera]!.granted, isTrue);
  });

  test('前置条件不满足时不把用户往设置页指', () async {
    _mock((MethodCall call) async => <Object?>[
          _item('ohos.permission.APPROXIMATELY_LOCATION', -1,
              dialogShown: false, errorReason: 3),
        ]);

    final PermissionRequestResult detail =
        (await HarmonyPermission.request(<OhosPermission>[
      OhosPermission.approximatelyLocation,
    ]))[OhosPermission.approximatelyLocation]!;

    expect(detail.errorReason, PermissionErrorReason.preconditionNotMet);
    expect(detail.needsSettings, isFalse);
  });

  test('manual_settings 权限没有 dialogShown 也能判定「要去设置页」', () async {
    // 旧系统不回 dialogShown，只能靠 errorReason=6 判出来。
    _mock((MethodCall call) async => <Object?>[
          _item('ohos.permission.ACCESS_USER_FULL_DISK', -1, errorReason: 6),
        ]);

    final PermissionRequestResult detail =
        (await HarmonyPermission.request(<OhosPermission>[
      OhosPermission.accessUserFullDisk,
    ]))[OhosPermission.accessUserFullDisk]!;

    expect(detail.dialogShown, isNull);
    expect(detail.needsSettings, isTrue);
  });

  test('原因码按码值相等，结果对象按字段相等', () {
    expect(const PermissionErrorReason(2, '随便写的说明'),
        PermissionErrorReason.notDeclared);
    expect(PermissionErrorReason.fromCode(99),
        const PermissionErrorReason(99, '未收录'));
    expect(PermissionErrorReason.notDeclared.hashCode,
        const PermissionErrorReason(2, 'x').hashCode);

    const PermissionRequestResult a = PermissionRequestResult(
      permission: OhosPermission.camera,
      code: 0,
      dialogShown: true,
    );
    const PermissionRequestResult b = PermissionRequestResult(
      permission: OhosPermission.camera,
      code: 0,
      dialogShown: true,
    );
    expect(a, b);
    expect(a.hashCode, b.hashCode);
  });

  test('旧系统不返回 dialogShown 时字段为 null，状态不前移', () async {
    _mock((MethodCall call) async => <Object?>[
          _item('ohos.permission.CAMERA', -1),
        ]);

    final PermissionRequestResult detail =
        (await HarmonyPermission.request(<OhosPermission>[
      OhosPermission.camera,
    ]))[OhosPermission.camera]!;

    expect(detail.dialogShown, isNull);
    expect(detail.errorReason, isNull);
    expect(detail.deniedThisTime, isFalse);
    expect(detail.needsSettings, isFalse);
    expect(detail.granted, isFalse);
  });
}
