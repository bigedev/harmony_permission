// 真机/模拟器上的通道验证：只走不弹窗的 `check`，所以不需要 ACL 也能跑。
//
//   flutter test integration_test/permission_test.dart -d <ohos-device>
//
// `request` 会拉起系统授权框，不适合放进自动化用例；它的人工验证步骤见
// README.OpenHarmony_CN.md 的「1.2 使用案例」。

import 'package:flutter_test/flutter_test.dart';
import 'package:harmony_permission/harmony_permission.dart';
import 'package:integration_test/integration_test.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('check 走通 ArkTS 通道并返回 bool', (WidgetTester tester) async {
    // 示例已在 module.json5 声明 CAMERA；此处只读状态，不弹窗。
    final bool granted = await HarmonyPermission.check(OhosPermission.camera);
    expect(granted, isA<bool>());
  });

  testWidgets('未声明的权限不会被判为已授权', (WidgetTester tester) async {
    // 示例宿主没有声明 READ_PASTEBOARD（ACL 受限），check 应为 false 而不是抛异常。
    final bool granted = await HarmonyPermission.check(OhosPermission.readPasteboard);
    expect(granted, isFalse);
  });

  testWidgets('枚举 metadata 与官方文档一致', (WidgetTester tester) async {
    expect(OhosPermission.camera.grantMode, PermissionGrantMode.userGrant);
    expect(OhosPermission.camera.needsUserGrant, isTrue);
    expect(OhosPermission.internet.grantMode, PermissionGrantMode.systemGrant);
  });
}
