import 'package:flutter_test/flutter_test.dart';
import 'package:harmony_permission/harmony_permission.dart';

void main() {
  test('生成的权限枚举自洽：值唯一、命名唯一、都能反查', () {
    final Set<String> values = <String>{};
    final Set<String> names = <String>{};
    for (final OhosPermission permission in OhosPermission.values) {
      expect(permission.value, startsWith('ohos.permission.'));
      expect(values.add(permission.value), isTrue,
          reason: '权限值重复：${permission.value}');
      expect(names.add(permission.name), isTrue,
          reason: '枚举名重复：${permission.name}');
      expect(OhosPermission.fromValue(permission.value), permission);
    }
  });

  test('权限数量与抓取规模相符（防文档改版后生成残缺枚举）', () {
    expect(OhosPermission.values.length, greaterThanOrEqualTo(150));
  });

  test('绝大多数权限带官方说明', () {
    final int withDescription = OhosPermission.values
        .where((OhosPermission p) => p.description.isNotEmpty)
        .length;
    expect(withDescription / OhosPermission.values.length,
        greaterThanOrEqualTo(0.9));
  });

  test('本应用用到的权限都在枚举里，且字段与官方文档一致', () {
    const OhosPermission read = OhosPermission.readPasteboard;
    expect(read.value, 'ohos.permission.READ_PASTEBOARD');
    expect(read.description, isNotEmpty);
    expect(read.level, PermissionLevel.systemBasic);
    expect(read.grantMode, PermissionGrantMode.userGrant);
    expect(read.category, PermissionCategory.restricted);
    expect(read.needsUserGrant, isTrue);
    expect(read.needsAcl, isTrue, reason: '受限开放权限，Profile 必须带 acls');
    expect(read.since, isNotNull);

    const OhosPermission internet = OhosPermission.internet;
    expect(internet.value, 'ohos.permission.INTERNET');
    expect(internet.level, PermissionLevel.normal);
    expect(internet.grantMode, PermissionGrantMode.systemGrant);
    expect(internet.needsUserGrant, isFalse);
    expect(internet.needsAcl, isFalse);

    expect(OhosPermission.fromValue('ohos.permission.NOT_A_REAL_PERMISSION'),
        isNull);
  });

  test('三种授权方式与三个级别都能表达，toString 回原始字符串', () {
    final Set<PermissionGrantMode> grants = OhosPermission.values
        .map((OhosPermission p) => p.grantMode)
        .toSet();
    expect(
        grants,
        containsAll(<PermissionGrantMode>[
          PermissionGrantMode.systemGrant,
          PermissionGrantMode.userGrant,
          PermissionGrantMode.manualSettings,
        ]));
    expect(PermissionLevel.values, hasLength(3));

    final OhosPermission manual = OhosPermission.values.firstWhere(
      (OhosPermission p) => p.grantMode == PermissionGrantMode.manualSettings,
    );
    expect(manual.needsUserGrant, isFalse,
        reason: 'manual_settings 不弹窗，是让用户去设置页手动开启');

    expect(PermissionLevel.systemBasic.toString(), 'system_basic');
    expect(PermissionGrantMode.manualSettings.toString(), 'manual_settings');
    expect(PermissionCategory.restricted.toString(), '受限开放权限');
  });

  test('受限开放权限与 needsAcl 一一对应', () {
    for (final OhosPermission permission in OhosPermission.values) {
      expect(permission.needsAcl,
          permission.category == PermissionCategory.restricted);
    }
  });

  test('每个分类页都记录了官方「更新时间」，可作为版本基点核对', () {
    for (final PermissionCategory category in PermissionCategory.values) {
      final String? updatedAt = permissionsDocUpdatedAt[category];
      expect(updatedAt, isNotNull, reason: '缺少 $category 的官方更新时间');
      expect(updatedAt, matches(r'^\d{4}-\d{2}-\d{2} \d{2}:\d{2}$'));
    }
    expect(permissionsGeneratedAt, matches(r'^\d{4}-\d{2}-\d{2}T'));
  });

  test('变更信息按官方文档抓取', () {
    const OhosPermission screenRecording = OhosPermission.customScreenRecording;
    expect(screenRecording.changeNote, isNotNull);
    expect(screenRecording.grantMode, PermissionGrantMode.manualSettings);

    final int withNote = OhosPermission.values
        .where((OhosPermission p) => p.changeNote != null)
        .length;
    expect(withNote, greaterThan(10), reason: '有变更记录的权限不应只有个位数');
  });
}
