import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:harmony_permission/harmony_permission.dart';
import 'package:harmony_permission_example/main.dart';
import 'package:harmony_permission_example/permission_badges.dart';
import 'package:harmony_permission_example/permissions_browser.dart';

/// 期望条数一律从数据里算，权限表刷新后不用回来改断言。
int _count(bool Function(OhosPermission) test) =>
    OhosPermission.values.where(test).length;

/// 单元测试里没有 ArkTS 侧实现，所以把通道挡在 Dart 层：
/// 既能验证「方法名 + 入参」与原生侧约定一致，也不依赖真机。
const MethodChannel _channel = MethodChannel('harmony_permission');

void _mock(Future<Object?> Function(MethodCall call) handler) {
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      .setMockMethodCallHandler(_channel, handler);
}

/// 结果区在页面下半部分，默认 800x600 视口里 ListView 还没把它建出来。
void _useTallView(WidgetTester tester) {
  tester.view.physicalSize = const Size(1000, 2400);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
}

void main() {
  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(_channel, null);
  });

  testWidgets('控制面板渲染出三个调用入口与当前权限的 metadata', (WidgetTester tester) async {
    await tester.pumpWidget(const HarmonyPermissionExampleApp());

    // 三条 API 各一个按钮。
    expect(find.text('check（不弹窗）'), findsOneWidget);
    expect(find.text('request（弹窗）'), findsOneWidget);
    expect(find.text('ensure（先查后申）'), findsOneWidget);

    // 默认选中 CAMERA，信息卡片用和权限列表同一套标签，说明补在下面。
    expect(find.textContaining('ohos.permission.CAMERA'), findsWidgets);
    expect(find.text('normal'), findsOneWidget);
    expect(find.text('user_grant'), findsOneWidget);
    expect(find.text('开放权限（用户授权）'), findsOneWidget);
    expect(find.text('since 9'), findsOneWidget);
    expect(find.text('需 ACL'), findsNothing);
    // CAMERA 没有变更信息，不该凭空长出「变更 API x」徽标。
    expect(find.textContaining('变更 API'), findsNothing);
    expect(find.textContaining('变更：'), findsNothing);
    expect(find.text('允许应用使用相机。'), findsOneWidget);
    // 最后一行交代数据来路：CAMERA 所属分类页的官方更新时间 + 快照同步时间。
    expect(
      find.text('官方更新 ${permissionsDocUpdatedAt[OhosPermission.camera.category]}'
          ' · 同步于 ${permissionsGeneratedAt.split('T').first}'),
      findsOneWidget,
    );

    // 还没调用过。
    expect(find.text('还没有调用记录'), findsOneWidget);
  });

  testWidgets('check 按通道契约发 method/arguments，并把结果写进结果区', (WidgetTester tester) async {
    _useTallView(tester);
    _mock((MethodCall call) async {
      expect(call.method, 'check');
      expect((call.arguments as Map<Object?, Object?>)['permission'], 'ohos.permission.CAMERA');
      return true;
    });

    await tester.pumpWidget(const HarmonyPermissionExampleApp());
    await tester.tap(find.text('check（不弹窗）'));
    await tester.pumpAndSettle();

    expect(find.textContaining('check(camera) → true'), findsOneWidget);
  });

  testWidgets('request 把结果映射成「授权状态 + 明细」', (WidgetTester tester) async {
    _useTallView(tester);
    _mock((MethodCall call) async {
      expect(call.method, 'request');
      expect(
        (call.arguments as Map<Object?, Object?>)['permissions'],
        <Object?>['ohos.permission.CAMERA'],
      );
      // 同一次申请：authResults 0 已授予 / -1 未授予 / 2 无效请求，
      // dialogShownResults 说明本次是否真的弹了框。
      return <Object?>[
        <Object?, Object?>{
          'permission': 'ohos.permission.CAMERA',
          'authResult': 0,
          'dialogShown': true,
          'errorReason': 0,
        },
      ];
    });

    await tester.pumpWidget(const HarmonyPermissionExampleApp());
    await tester.tap(find.text('request（弹窗）'));
    await tester.pumpAndSettle();

    expect(find.textContaining('request(camera) → true'), findsOneWidget);
    expect(find.textContaining('已授予，本次弹了框'), findsOneWidget);
  });

  testWidgets('request 把「本次没弹框」翻译成去设置页', (WidgetTester tester) async {
    _useTallView(tester);
    _mock((MethodCall call) async {
      expect(call.method, 'request');
      // authResults = -1 且 dialogShownResults = false：系统已经不弹框了。
      return <Object?>[
        <Object?, Object?>{
          'permission': 'ohos.permission.CAMERA',
          'authResult': -1,
          'dialogShown': false,
          'errorReason': 0,
        },
      ];
    });

    await tester.pumpWidget(const HarmonyPermissionExampleApp());
    await tester.tap(find.text('request（弹窗）'));
    await tester.pumpAndSettle();

    expect(find.textContaining('request(camera) → false'), findsOneWidget);
    expect(find.textContaining('系统不再弹框，需去设置页手动开启'), findsOneWidget);
  });

  testWidgets('结果区可以清空，且只有它在滚动', (WidgetTester tester) async {
    _useTallView(tester);
    _mock((MethodCall call) async => true);

    await tester.pumpWidget(const HarmonyPermissionExampleApp());
    await tester.tap(find.text('check（不弹窗）'));
    await tester.pumpAndSettle();
    expect(find.textContaining('check(camera) → true'), findsOneWidget);
    expect(find.text('还没有调用记录'), findsNothing);

    await tester.tap(find.text('清空'));
    await tester.pumpAndSettle();

    expect(find.text('还没有调用记录'), findsOneWidget);
    expect(find.textContaining('check(camera) → true'), findsNothing);
  });

  testWidgets('宽屏左右分栏；窄屏改上下并把 ACL 演示收进弹窗', (WidgetTester tester) async {
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    // 平板宽度：左右分栏（竖直分隔条），ACL 卡片直接在左栏。
    tester.view.physicalSize = const Size(1000, 1600);
    await tester.pumpWidget(const HarmonyPermissionExampleApp());
    expect(find.byType(VerticalDivider), findsOneWidget);
    expect(find.byTooltip('ACL 演示与说明'), findsNothing);

    // 手机宽度：竖分隔条消失，ACL 演示挪进 AppBar 的弹窗。
    tester.view.physicalSize = const Size(600, 1000);
    await tester.pumpWidget(const HarmonyPermissionExampleApp());
    expect(find.byType(VerticalDivider), findsNothing);
    expect(find.byTooltip('ACL 演示与说明'), findsOneWidget);

    await tester.tap(find.byTooltip('ACL 演示与说明'));
    await tester.pumpAndSettle();
    expect(find.text('ACL 受限权限演示：READ_PASTEBOARD'), findsOneWidget);
    expect(find.text('直接读剪贴板'), findsOneWidget);
  });

  testWidgets('权限列表入口在下拉旁边，可按关键字筛选并回填到控制面板', (WidgetTester tester) async {
    _useTallView(tester);

    await tester.pumpWidget(const HarmonyPermissionExampleApp());
    await tester.tap(find.text('权限列表'));
    await tester.pumpAndSettle();

    // 全量摊开，默认每个维度都是「全部」；267 条里挑一个演示候选之外的。
    expect(find.byKey(const Key('filter-category-all')), findsOneWidget);
    expect(find.text('共 ${OhosPermission.values.length} 条'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'VIBRATE');
    await tester.pumpAndSettle();
    expect(find.text('共 1 条'), findsOneWidget);

    await tester.tap(find.text('ohos.permission.VIBRATE'));
    await tester.pumpAndSettle();

    // 回到控制面板：下拉与标签都换成刚挑的权限（VIBRATE 归开放权限-系统授权）。
    expect(find.byType(TextField), findsNothing);
    expect(find.text('ohos.permission.VIBRATE'), findsOneWidget);
    expect(find.text('system_grant'), findsOneWidget);
    expect(find.text('开放权限（系统授权）'), findsOneWidget);
    expect(find.text('since 7'), findsOneWidget);
  });

  testWidgets('权限列表可按级别 / 授权方式筛选，并可一键重置', (WidgetTester tester) async {
    _useTallView(tester);

    await tester.pumpWidget(const HarmonyPermissionExampleApp());
    await tester.tap(find.text('权限列表'));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('filter-level-system_basic')));
    await tester.pumpAndSettle();
    expect(
      find.text('共 ${_count((OhosPermission p) => p.level == PermissionLevel.systemBasic)} 条'),
      findsOneWidget,
    );

    // 两个维度相与：级别收窄后再加授权方式。
    await tester.tap(find.byKey(const Key('filter-grant-manual_settings')));
    await tester.pumpAndSettle();
    expect(
      find.text(
        '共 ${_count((OhosPermission p) => p.level == PermissionLevel.systemBasic && p.grantMode == PermissionGrantMode.manualSettings)} 条',
      ),
      findsOneWidget,
    );

    await tester.tap(find.text('重置筛选'));
    await tester.pumpAndSettle();
    expect(find.text('共 ${OhosPermission.values.length} 条'), findsOneWidget);
    expect(find.text('重置筛选'), findsNothing);
  });

  testWidgets('起始版本滑块收窄后条数减少，拉满回到不限', (WidgetTester tester) async {
    _useTallView(tester);

    await tester.pumpWidget(const HarmonyPermissionExampleApp());
    await tester.tap(find.text('权限列表'));
    await tester.pumpAndSettle();

    expect(find.text('不限'), findsOneWidget);

    // 从轨道右端按下，最近的拇指是区间上界：往左拖把上界收窄。
    final Rect track = tester.getRect(find.byKey(const Key('filter-since')));
    final Offset endThumb = Offset(track.right - 6, track.center.dy);

    await tester.dragFrom(endThumb, const Offset(-100, 0));
    await tester.pumpAndSettle();
    expect(find.text('不限'), findsNothing);
    expect(find.text('共 ${OhosPermission.values.length} 条'), findsNothing);

    // 再往右拖回端点，区间重新拉满，回到不限。
    await tester.dragFrom(endThumb, const Offset(400, 0));
    await tester.pumpAndSettle();
    expect(find.text('不限'), findsOneWidget);
    expect(find.text('共 ${OhosPermission.values.length} 条'), findsOneWidget);
  });

  testWidgets('权限列表：键盘顶起来也不会把筛选区挤到溢出', (WidgetTester tester) async {
    // 横屏 + 键盘：可视高度只剩一半，早先这里会顶出 "BOTTOM OVERFLOWED" 黄条。
    tester.view.physicalSize = const Size(1000, 500);
    tester.view.devicePixelRatio = 1.0;
    tester.view.viewInsets = const FakeViewPadding(bottom: 260);
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const MaterialApp(
      home: PermissionsBrowserPage(current: OhosPermission.camera),
    ));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.byKey(const Key('filter-since')), findsOneWidget);
  });

  testWidgets('带变更说明的权限：首页标签给出生效版本，并补一句变了什么', (WidgetTester tester) async {
    _useTallView(tester);

    await tester.pumpWidget(const HarmonyPermissionExampleApp());
    await tester.tap(find.text('权限列表'));
    await tester.pumpAndSettle();

    // ACCESS_USER_FULL_DISK：since 22，说明写「从API 22开始，面向普通应用开放」。
    await tester.enterText(find.byType(TextField), 'FULL_DISK');
    await tester.pumpAndSettle();
    await tester.tap(find.text('ohos.permission.ACCESS_USER_FULL_DISK'));
    await tester.pumpAndSettle();

    expect(find.text('变更 API 22'), findsOneWidget);
    expect(find.textContaining('从API 22开始，面向普通应用开放'), findsOneWidget);
    expect(find.text('需 ACL'), findsOneWidget);
  });

  testWidgets('ACL 演示区块：未声明权限时读剪贴板拿到空内容', (WidgetTester tester) async {
    _useTallView(tester);
    _mock((MethodCall call) async => false);
    // 剪贴板走的是 flutter/platform 通道，单独挡一层：模拟"没有权限时只有空数据"。
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, (MethodCall call) async {
      if (call.method == 'Clipboard.getData') {
        return <String, Object?>{'text': ''};
      }
      return null;
    });
    addTearDown(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, null);
    });

    await tester.pumpWidget(const HarmonyPermissionExampleApp());
    expect(find.text('check(READ_PASTEBOARD)'), findsOneWidget);
    expect(find.text('request(READ_PASTEBOARD)'), findsOneWidget);

    await tester.tap(find.text('直接读剪贴板'));
    await tester.pumpAndSettle();

    expect(find.textContaining('读剪贴板 → 空'), findsOneWidget);
  });

  testWidgets('通道异常（非 OHOS 平台）时降级为 false，不抛给 UI', (WidgetTester tester) async {
    _useTallView(tester);
    _mock((MethodCall call) async {
      throw MissingPluginException('no implementation for ${call.method}');
    });

    await tester.pumpWidget(const HarmonyPermissionExampleApp());
    await tester.tap(find.text('check（不弹窗）'));
    await tester.pumpAndSettle();

    expect(find.textContaining('check(camera) → false'), findsOneWidget);
  });

  group('changeApiVersion', () {
    test('几种官方写法都能读出主版本号', () {
      expect(changeApiVersion('从API 22开始，获取该权限后，增加支持P2P能力的使用。'), 22);
      expect(
        changeApiVersion('在API20，该权限面向系统应用开放；从API 21开始，面向MDM应用开放。'),
        21,
      );
      expect(changeApiVersion('从API版本26.0.0开始，增加支持在平板上申请。'), 26);
      expect(
        changeApiVersion('API 20-22，该权限仅支持在PC/2in1设备上申请；从API 23 开始，增加支持在平板上申请。'),
        23,
      );
      expect(changeApiVersion(null), isNull);
      expect(changeApiVersion('说明里没有版本号'), isNull);
    });

    test('每条变更说明都能算出版本，且版本确实出现在原文里', () {
      final List<OhosPermission> changed = OhosPermission.values
          .where((OhosPermission p) => p.changeNote != null)
          .toList();
      expect(changed, isNotEmpty);
      for (final OhosPermission permission in changed) {
        final String note = permission.changeNote!;
        final int? version = changeApiVersion(note);
        // 官方换了新的说法（比如只给设备范围不给版本号）这里会先炸，提醒补规则。
        expect(version, isNotNull, reason: '${permission.value}: $note');
        expect(note.contains('$version'), isTrue, reason: note);
      }
    });
  });

  group('PermissionFilter', () {
    test('空条件不筛任何条目', () {
      const PermissionFilter filter = PermissionFilter();
      expect(filter.isActive, isFalse);
      expect(filter.apply(OhosPermission.values),
          hasLength(OhosPermission.values.length));
    });

    test('级别 / 授权方式与数据一致', () {
      const PermissionFilter filter = PermissionFilter(
        level: PermissionLevel.systemCore,
        grantMode: PermissionGrantMode.manualSettings,
      );
      final List<OhosPermission> list =
          filter.apply(OhosPermission.values);
      expect(
        list,
        hasLength(_count((OhosPermission p) =>
            p.level == PermissionLevel.systemCore &&
            p.grantMode == PermissionGrantMode.manualSettings)),
      );
      expect(
        list.every((OhosPermission p) =>
            p.level == PermissionLevel.systemCore &&
            p.grantMode == PermissionGrantMode.manualSettings),
        isTrue,
      );
    });

    test('起始版本区间两端都生效，且没有 since 的条目被排除', () {
      final List<OhosPermission> onlyNewest =
          const PermissionFilter(sinceMin: 26, sinceMax: 26)
              .apply(OhosPermission.values);
      expect(onlyNewest, isNotEmpty);
      expect(onlyNewest.every((OhosPermission p) => p.since == 26), isTrue);
      expect(onlyNewest,
          hasLength(_count((OhosPermission p) => p.since == 26)));

      // 只限下界：等于"我目标 API 24，能用的都有哪些"。
      final List<OhosPermission> upTo24 =
          const PermissionFilter(sinceMax: 24).apply(OhosPermission.values);
      expect(upTo24.every((OhosPermission p) => (p.since ?? 1 << 30) <= 24),
          isTrue);
      expect(upTo24.length, greaterThan(onlyNewest.length));
    });

    test('关键字命中权限名、枚举名或说明', () {
      final List<OhosPermission> byValue =
          const PermissionFilter(query: 'ohos.permission.VIBRATE')
              .apply(OhosPermission.values);
      expect(byValue.map((OhosPermission p) => p.value),
          contains('ohos.permission.VIBRATE'));

      final List<OhosPermission> byEnumName =
          const PermissionFilter(query: 'vibrate').apply(OhosPermission.values);
      expect(byEnumName.map((OhosPermission p) => p.value),
          contains('ohos.permission.VIBRATE'));

      // 说明里提到的词也能搜到（剪贴板几条的中文说明）。
      final List<OhosPermission> byDescription =
          const PermissionFilter(query: '剪贴板').apply(OhosPermission.values);
      expect(byDescription, isNotEmpty);
      expect(
        byDescription.every((OhosPermission p) =>
            p.description.contains('剪贴板') ||
            p.value.toLowerCase().contains('剪贴板')),
        isTrue,
      );
    });
  });
}
