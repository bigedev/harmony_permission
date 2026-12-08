// 生成 ohos 权限枚举：从华为开发者文档「应用权限」各分类页抓取权限名与说明，
// 输出 lib/src/permissions.g.dart，供 Dart 侧以枚举引用，避免手写权限字符串。
//
// 用法（在仓库根目录下）：
//   dart run tool/sync_permissions.dart            # 联网抓取并重新生成
//   dart run tool/sync_permissions.dart --dry-run  # 只打印数量与增删，不写文件
//
// 为什么要用 Chrome：华为文档中心是 Angular SPA，直接 curl 只能拿到空壳
// （<app-root></app-root>），分类页也没有 .md 备选地址；必须渲染后取 DOM。
// 脚本会自己找 Chrome（macOS 默认路径 / `google-chrome` / 环境变量 CHROME）。
//
// 文档正文的结构是「h2 标题 + 首个 <p> 说明 + 权限级别 / 授权方式 / 起始版本」，
// 脚本按这个结构取字段，不做通用 HTML 解析（少一层依赖，也少一处随文档改版失效的点）。
//
// 鸿蒙发新权限时：重跑一次即可，脚本会打印「新增 / 消失」清单便于核对；
// 若某天文档改版导致抓不到说明，脚本会因「说明覆盖率」不足而失败，
// 宁可失败也不要生成一堆没有说明的枚举。

import 'dart:io';
import 'dart:math' as math;

/// 华为文档中心「应用权限」索引页下挂的分类页（2026-12-08 取自
/// https://developer.huawei.com/consumer/cn/doc/doccenter-capabilities/app-permissions）。
/// 这些页面就是各权限的权威清单；普通应用只可能申请到前 5 类。
const Map<String, String> _categoryDocs = <String, String>{
  '开放权限（系统授权）':
      'https://developer.huawei.com/consumer/cn/doc/doccenter-capabilities/permissions-for-all',
  '开放权限（用户授权）':
      'https://developer.huawei.com/consumer/cn/doc/doccenter-capabilities/permissions-for-all-user',
  '受限开放权限':
      'https://developer.huawei.com/consumer/cn/doc/doccenter-capabilities/restricted-permissions',
  '企业类应用可用权限':
      'https://developer.huawei.com/consumer/cn/doc/doccenter-capabilities/permissions-for-enterprise-apps',
  'MDM 应用可用权限':
      'https://developer.huawei.com/consumer/cn/doc/doccenter-capabilities/permissions-for-mdm-apps',
};

final RegExp _headingPattern = RegExp(
  r'<h2 id="ohospermission[a-z0-9_]*">\s*(ohos\.permission\.[A-Za-z0-9_.]+)',
);
final RegExp _paragraphPattern = RegExp(r'<p[^>]*>(.*?)</p>', dotAll: true);
final RegExp _levelPattern = RegExp(r'权限级别</strong>\s*[：:]\s*([a-zA-Z_]+)');
final RegExp _grantPattern = RegExp(r'授权方式</strong>\s*[：:]\s*([^<\n]+)');
final RegExp _sincePattern = RegExp(r'起始版本</strong>\s*[：:]\s*(\d+)');

/// 「变更信息」有两种写法：`<strong>变更信息</strong>：…` 与 `<strong>变更信息：</strong> …`。
final RegExp _changeNotePattern = RegExp(
  r'<strong>变更信息[：:]?\s*</strong>\s*[：:]?\s*(.*?)</p>',
  dotAll: true,
);

/// 页面底部的「更新时间: 2026-11-11 10:59」，官方唯一可锚定的版本基点。
final RegExp _updatedAtPattern =
    RegExp(r'更新时间[:：]\s*(\d{4}-\d{2}-\d{2} \d{2}:\d{2})');

/// 低于这个数量说明页面没渲染出来或文档改版，直接失败更安全。
const int _minExpected = 150;

/// 带说明的比例低于它就认为结构变了（正常应该接近 100%）。
const double _minDescriptionRatio = 0.9;

const String _outputPath = 'lib/src/permissions.g.dart';

/// 文档字段取值 → 生成的 Dart 枚举项。
///
/// 华为给权限加新的级别 / 授权方式 / 分类时，脚本会在生成前失败并打印那个值；
/// 到这里补一行映射、同步 `_enumDefinitions` 里的枚举项即可，不需要改调用方。
const Map<String, String> _levelToDart = <String, String>{
  'normal': 'PermissionLevel.normal',
  'system_basic': 'PermissionLevel.systemBasic',
  'system_core': 'PermissionLevel.systemCore',
};

const Map<String, String> _grantToDart = <String, String>{
  'system_grant': 'PermissionGrantMode.systemGrant',
  'user_grant': 'PermissionGrantMode.userGrant',
  'manual_settings': 'PermissionGrantMode.manualSettings',
};

const Map<String, String> _categoryToDart = <String, String>{
  '开放权限（系统授权）': 'PermissionCategory.openSystemGrant',
  '开放权限（用户授权）': 'PermissionCategory.openUserGrant',
  '受限开放权限': 'PermissionCategory.restricted',
  '企业类应用可用权限': 'PermissionCategory.enterprise',
  'MDM 应用可用权限': 'PermissionCategory.mdm',
};

Future<void> main(List<String> args) async {
  final bool dryRun = args.contains('--dry-run');
  final String? chrome = _findChrome();
  if (chrome == null) {
    stderr.writeln('找不到 Chrome。设置 CHROME=/path/to/chrome 后重试。');
    exitCode = 2;
    return;
  }

  final Map<String, _PermissionInfo> permissions = <String, _PermissionInfo>{};
  final Map<String, int> perPage = <String, int>{};
  final Map<String, String> pageUpdatedAt = <String, String>{};

  for (final MapEntry<String, String> entry in _categoryDocs.entries) {
    stdout.writeln('抓取 ${entry.key} …');
    final String dom = await _renderDom(chrome, entry.value);
    final List<_PermissionInfo> parsed = _parseSections(dom, entry.key);
    if (parsed.isEmpty) {
      stderr.writeln('  ✗ ${entry.key} 没解析出权限名（正文结构可能变了：不再是 h2 + <p>）：${entry.value}');
      exitCode = 1;
      return;
    }
    for (final _PermissionInfo info in parsed) {
      // 同一权限可能出现在多个分类页（如企业类 ∩ 受限），保留字段更全的那条
      final _PermissionInfo? existing = permissions[info.name];
      if (existing == null || info.score > existing.score) {
        permissions[info.name] = info;
      }
    }
    final String? updatedAt = _updatedAtPattern.firstMatch(dom)?.group(1);
    if (updatedAt == null) {
      stderr.writeln('  ✗ ${entry.key} 抓不到页面「更新时间」，无法锚定版本基点：${entry.value}');
      exitCode = 1;
      return;
    }
    pageUpdatedAt[entry.key] = updatedAt;
    perPage[entry.key] = parsed.length;
    stdout.writeln('  ✓ ${parsed.length} 个 · 更新时间 $updatedAt');
  }

  if (permissions.length < _minExpected) {
    stderr.writeln('只抓到 ${permissions.length} 个权限名（预期 ≥ $_minExpected），疑似页面未渲染完整，已中止。');
    exitCode = 1;
    return;
  }

  final List<_PermissionInfo> sorted = permissions.values.toList()
    ..sort((_PermissionInfo a, _PermissionInfo b) => a.name.compareTo(b.name));
  final int withDescription = sorted
      .where((_PermissionInfo info) => info.description.isNotEmpty)
      .length;
  final double ratio = withDescription / sorted.length;

  final Set<String> previous = _readExistingValues();
  final Set<String> current = sorted.map((_PermissionInfo i) => i.name).toSet();
  final Set<String> added = current.difference(previous);
  final Set<String> removed = previous.difference(current);

  stdout
    ..writeln(
      '\n合计 ${sorted.length} 个权限名'
      '${previous.isEmpty ? '（此前无生成文件）' : ''}',
    )
    ..writeln('带说明 $withDescription 个（${(ratio * 100).toStringAsFixed(1)}%）');
  for (final MapEntry<String, int> entry in perPage.entries) {
    stdout.writeln('  ${entry.key}: ${entry.value}');
  }
  if (previous.isNotEmpty) {
    stdout.writeln('新增 ${added.length} 个：${added.isEmpty ? '无' : added.join(', ')}');
    stdout.writeln('消失 ${removed.length} 个：${removed.isEmpty ? '无' : removed.join(', ')}');
  }

  if (ratio < _minDescriptionRatio) {
    stderr.writeln(
      '\n说明覆盖率不足 ${(_minDescriptionRatio * 100).toStringAsFixed(0)}%，'
      '疑似文档结构变了（正文可能不再是 h2 + <p>），已中止，未写入文件。',
    );
    exitCode = 1;
    return;
  }
  // 文档出现没见过的取值时宁可失败，也不生成半成品枚举：
  // 到 _levelToDart / _grantToDart / _categoryToDart 补一行映射即可，调用方不受影响。
  final List<String> unknown = <String>[];
  for (final _PermissionInfo info in sorted) {
    if (info.level.isEmpty) {
      unknown.add('${info.name}：抓不到「权限级别」');
    } else if (!_levelToDart.containsKey(info.level)) {
      unknown.add('${info.name}：未知的权限级别「${info.level}」');
    }
    if (info.grantMode.isEmpty) {
      unknown.add('${info.name}：抓不到「授权方式」');
    } else if (!_grantToDart.containsKey(info.grantMode)) {
      unknown.add('${info.name}：未知的授权方式「${info.grantMode}」');
    }
    if (!_categoryToDart.containsKey(info.category)) {
      unknown.add('${info.name}：未知的分类页「${info.category}」');
    }
  }
  if (unknown.isNotEmpty) {
    stderr
      ..writeln('\n有 ${unknown.length} 个字段抓不到或不在已知集合里，已中止，未写入文件：')
      ..writeln('  ${unknown.take(20).join('\n  ')}')
      ..writeln('  补法：在 _levelToDart / _grantToDart / _categoryToDart 加一行映射，'
          '并同步 _enumDefinitions 里的枚举项。');
    exitCode = 1;
    return;
  }

  if (dryRun) {
    stdout.writeln('\n--dry-run：未写入 $_outputPath');
    return;
  }

  final File output = File(_outputPath);
  output.parent.createSync(recursive: true);
  output.writeAsStringSync(_generate(sorted, withDescription, pageUpdatedAt));
  stdout.writeln('\n已写入 $_outputPath');
}

/// 按「h2 标题 → 下一个 h2」切段，取首个 `<p>` 当说明，再补 level / grantMode / since。
List<_PermissionInfo> _parseSections(String dom, String category) {
  final List<RegExpMatch> headings = _headingPattern.allMatches(dom).toList();
  final List<_PermissionInfo> result = <_PermissionInfo>[];
  for (int i = 0; i < headings.length; i++) {
    final RegExpMatch heading = headings[i];
    final int start = heading.end;
    final int end = i + 1 < headings.length
        ? headings[i + 1].start
        : math.min(start + 8000, dom.length);
    final String section = dom.substring(start, end);

    final _PermissionInfo info = _PermissionInfo(name: heading.group(1)!, category: category);
    final RegExpMatch? paragraph = _paragraphPattern.firstMatch(section);
    if (paragraph != null) {
      info.description = _plainText(paragraph.group(1)!);
    }
    info.level = _levelPattern.firstMatch(section)?.group(1) ?? '';
    final String grantText = _grantPattern.firstMatch(section)?.group(1) ?? '';
    // 「系统授权（system_grant）」→ 取括号里的英文枚举值
    info.grantMode = RegExp(r'[a-z_]{5,}').firstMatch(grantText)?.group(0) ?? '';
    final String? since = _sincePattern.firstMatch(section)?.group(1);
    info.since = since == null ? null : int.tryParse(since);
    final RegExpMatch? change = _changeNotePattern.firstMatch(section);
    if (change != null) {
      final String note = _plainText(change.group(1)!);
      // 文档里也会写「无」，那等同于没有变更信息。
      if (note.isNotEmpty && note != '无') {
        info.changeNote = note;
      }
    }
    result.add(info);
  }
  return result;
}

/// 去掉标签、解掉常见实体、折叠空白。
String _plainText(String html) {
  String text = html.replaceAll(RegExp(r'<[^>]+>'), ' ');
  const Map<String, String> entities = <String, String>{
    '&nbsp;': ' ',
    '&amp;': '&',
    '&lt;': '<',
    '&gt;': '>',
    '&quot;': '"',
    '&#39;': "'",
  };
  for (final MapEntry<String, String> entity in entities.entries) {
    text = text.replaceAll(entity.key, entity.value);
  }
  return text.replaceAll(RegExp(r'\s+'), ' ').trim();
}

/// 用 Chrome 无头渲染取 DOM；SPA 必须渲染后才有正文。
Future<String> _renderDom(String chrome, String url) async {
  final Directory profile = Directory.systemTemp.createTempSync('harmony-perm-chrome-');
  try {
    final ProcessResult result = await Process.run(chrome, <String>[
      '--headless=new',
      '--disable-gpu',
      '--no-sandbox',
      '--user-data-dir=${profile.path}',
      '--virtual-time-budget=20000',
      '--dump-dom',
      url,
    ]);
    if (result.exitCode != 0) {
      throw StateError('Chrome 退出码 ${result.exitCode}：${result.stderr}');
    }
    return result.stdout as String;
  } finally {
    try {
      profile.deleteSync(recursive: true);
    } on FileSystemException {
      // 临时目录清不掉不影响结果
    }
  }
}

String? _findChrome() {
  final List<String> candidates = <String>[
    ?Platform.environment['CHROME'],
    '/Applications/Google Chrome.app/Contents/MacOS/Google Chrome',
    'google-chrome',
    'google-chrome-stable',
    'chromium',
    'chromium-browser',
  ];
  for (final String candidate in candidates) {
    if (candidate.isEmpty) {
      continue;
    }
    if (File(candidate).existsSync()) {
      return candidate;
    }
    final ProcessResult which = Process.runSync('which', <String>[candidate]);
    if (which.exitCode == 0) {
      return candidate;
    }
  }
  return null;
}

/// 读旧生成文件里的权限值，用于打印增删差异。
Set<String> _readExistingValues() {
  final File file = File(_outputPath);
  if (!file.existsSync()) {
    return <String>{};
  }
  return RegExp(
    r"'(ohos\.permission\.[A-Za-z0-9_.]+)'",
  ).allMatches(file.readAsStringSync()).map((RegExpMatch m) => m.group(1)!).toSet();
}

/// 生成到产物里的字段枚举，与上面三张映射表一一对应。
const String _enumDefinitions = '''
/// 权限级别（华为文档「权限级别」）。
enum PermissionLevel {
  normal('normal'),
  systemBasic('system_basic'),
  systemCore('system_core');

  const PermissionLevel(this.value);

  /// 官方文档里的原字符串，例如 `system_basic`。
  final String value;

  @override
  String toString() => value;
}

/// 授权方式（华为文档「授权方式」）。
enum PermissionGrantMode {
  systemGrant('system_grant'),
  userGrant('user_grant'),
  manualSettings('manual_settings');

  const PermissionGrantMode(this.value);

  /// 官方文档里的原字符串，例如 `user_grant`。
  final String value;

  @override
  String toString() => value;
}

/// 权限所在的官方分类页。
///
/// [restricted]（受限开放权限）即需要在签名 Profile 里声明 `acls` 的那一类。
enum PermissionCategory {
  openSystemGrant('开放权限（系统授权）'),
  openUserGrant('开放权限（用户授权）'),
  restricted('受限开放权限'),
  enterprise('企业类应用可用权限'),
  mdm('MDM 应用可用权限');

  const PermissionCategory(this.label);

  /// 官方分类页标题。
  final String label;

  @override
  String toString() => label;
}
''';

String _generate(
  List<_PermissionInfo> permissions,
  int withDescription,
  Map<String, String> pageUpdatedAt,
) {
  final String generatedAt = DateTime.now().toIso8601String();
  final StringBuffer out = StringBuffer()
    ..writeln('// GENERATED FILE — 由 tool/sync_permissions.dart 生成，请勿手改。')
    ..writeln('//')
    ..writeln('// 重新生成：dart run tool/sync_permissions.dart')
    ..writeln('// 来源：华为开发者文档「应用权限」各分类页')
    ..writeln(
      '//       https://developer.huawei.com/consumer/cn/doc/doccenter-capabilities/app-permissions',
    )
    ..writeln('// 抓取时间：$generatedAt')
    ..writeln(
      '// 文档更新时间：${pageUpdatedAt.entries.map((MapEntry<String, String> e) => '${e.key} ${e.value}').join('；')}',
    )
    ..writeln('// 权限数量：${permissions.length}（其中 $withDescription 个带官方说明）')
    ..writeln('//')
    ..writeln('// 用法：HarmonyPermission.check(OhosPermission.readPasteboard)')
    ..writeln('// 新增权限后重跑脚本即可；申请前仍别忘了在宿主的 module.json5 里声明。')
    ..writeln()
    ..write(_enumDefinitions)
    ..writeln()
    ..writeln('/// 本次快照对应的华为文档各分类页「更新时间」。')
    ..writeln('///')
    ..writeln('/// 官方没有给权限列表单独的版本号，页面底部的更新时间是唯一可锚定的基点：')
    ..writeln('/// 与官网当前页面比对，即可判断本库是否过期。')
    ..writeln('const Map<PermissionCategory, String> permissionsDocUpdatedAt =')
    ..writeln('    <PermissionCategory, String>{');

  for (final MapEntry<String, String> entry in pageUpdatedAt.entries) {
    out.writeln("  ${_categoryToDart[entry.key]}: '${_escape(entry.value)}',");
  }

  out
    ..writeln('};')
    ..writeln()
    ..writeln('/// 本文件生成时间（重跑 `tool/sync_permissions.dart` 即刷新）。')
    ..writeln("const String permissionsGeneratedAt = '$generatedAt';")
    ..writeln()
    ..writeln('/// 鸿蒙权限名（`ohos.permission.*`）的枚举形态。')
    ..writeln('///')
    ..writeln('/// [value] 是声明在 module.json5 里的原字符串；[description] 是官方文档里的')
    ..writeln('/// 一句话说明；[level] / [grantMode] / [category] / [since] / [changeNote]')
    ..writeln('/// 依次对应文档里的权限级别、授权方式、分类页、起始版本与变更信息。')
    ..writeln('enum OhosPermission {');

  final Map<String, String> usedNames = <String, String>{};
  for (final _PermissionInfo info in permissions) {
    final String dartName = _dartName(info.name, usedNames);
    usedNames[dartName] = info.name;
    // 注释为：权限名称、级别、授权模式、生效版本 \n 说明 [\n 变更信息]
    final String changeNoteDoc = info.changeNote.isEmpty
        ? ''
        : '\n  ///\n  /// 变更信息：${info.changeNote}';
    out
      ..writeln(
        '  /// ${info.name}'
        '${info.level.isEmpty ? '' : ' · ${info.level}'}'
        '${info.grantMode.isEmpty ? '' : ' · ${info.grantMode}'}'
        '${info.since == null ? '' : ' · since ${info.since}'}'
        '\n'
        '  ///'
        '\n'
        '  /// ${info.description}'
        '$changeNoteDoc',
      )
      ..writeln("  $dartName(")
      ..writeln("    '${info.name}',")
      ..writeln("    '${_escape(info.description)}',")
      ..writeln('    level: ${_levelToDart[info.level]},')
      ..writeln('    grantMode: ${_grantToDart[info.grantMode]},')
      ..writeln('    category: ${_categoryToDart[info.category]},')
      ..writeln('    since: ${info.since ?? 'null'},');
    if (info.changeNote.isNotEmpty) {
      out.writeln("    changeNote: '${_escape(info.changeNote)}',");
    }
    out.writeln('  ),');
  }

  out
    ..writeln('  ;')
    ..writeln()
    ..writeln('  const OhosPermission(')
    ..writeln('    this.value,')
    ..writeln('    this.description, {')
    ..writeln('    required this.level,')
    ..writeln('    required this.grantMode,')
    ..writeln('    required this.category,')
    ..writeln('    this.since,')
    ..writeln('    this.changeNote,')
    ..writeln('  });')
    ..writeln()
    ..writeln('  /// 鸿蒙权限名字符串，如 `ohos.permission.READ_PASTEBOARD`。')
    ..writeln('  final String value;')
    ..writeln()
    ..writeln('  /// 官方文档里的一句话说明（抓不到时为空串）。')
    ..writeln('  final String description;')
    ..writeln()
    ..writeln('  /// 权限级别。')
    ..writeln('  final PermissionLevel level;')
    ..writeln()
    ..writeln('  /// 授权方式：安装即授予 / 运行时弹窗 / 用户去设置页手动开启。')
    ..writeln('  final PermissionGrantMode grantMode;')
    ..writeln()
    ..writeln('  /// 权限所在的官方分类页。')
    ..writeln('  final PermissionCategory category;')
    ..writeln()
    ..writeln('  /// 起始版本（API level），抓不到时为 null。')
    ..writeln('  final int? since;')
    ..writeln()
    ..writeln('  /// 官方文档「变更信息」原文（没有变更记录时为 null）。')
    ..writeln('  final String? changeNote;')
    ..writeln()
    ..writeln('  /// 是否需要运行时向用户申请（`user_grant`）。')
    ..writeln('  bool get needsUserGrant => grantMode == PermissionGrantMode.userGrant;')
    ..writeln()
    ..writeln('  /// 是否属于「受限开放权限」：签名 Profile 里必须声明 ACL。')
    ..writeln('  bool get restricted => category == PermissionCategory.restricted;')
    ..writeln()
    ..writeln('  /// [restricted] 的同义读法，供「要不要配 ACL」的判断直接使用。')
    ..writeln('  bool get needsAcl => restricted;')
    ..writeln()
    ..writeln('  static final Map<String, OhosPermission> _byValue =')
    ..writeln('      <String, OhosPermission>{for (final OhosPermission p in values) p.value: p};')
    ..writeln()
    ..writeln('  /// 从字符串反查（枚举里没有该权限时返回 null）。')
    ..writeln('  static OhosPermission? fromValue(String value) => _byValue[value];');

  return '${out.toString()}}\n';
}

String _escape(String text) =>
    text.replaceAll(r'\', r'\\').replaceAll("'", r"\'").replaceAll('\n', ' ');

/// `ohos.permission.READ_PASTEBOARD` → `readPasteboard`；
/// `ohos.permission.kernel.ALLOW_DEBUG` → `kernelAllowDebug`。
String _dartName(String permission, Map<String, String> used) {
  final String bare = permission.substring('ohos.permission.'.length);
  final List<String> parts = bare
      .toLowerCase()
      .split(RegExp(r'[._]+'))
      .where((String part) => part.isNotEmpty)
      .toList();
  final StringBuffer name = StringBuffer();
  for (int i = 0; i < parts.length; i++) {
    final String part = parts[i];
    name.write(i == 0 ? part : part[0].toUpperCase() + part.substring(1));
  }
  String candidate = name.toString();
  if (RegExp(r'^[0-9]').hasMatch(candidate)) {
    candidate = 'p$candidate';
  }
  if (_dartKeywords.contains(candidate)) {
    candidate = '${candidate}Permission';
  }
  // 极端情况下的同名碰撞：加序号，保证编译通过且不丢权限
  int suffix = 2;
  final String base = candidate;
  while (used.containsKey(candidate)) {
    candidate = '$base$suffix';
    suffix++;
  }
  return candidate;
}

const Set<String> _dartKeywords = <String>{
  'abstract',
  'as',
  'assert',
  'async',
  'await',
  'break',
  'case',
  'catch',
  'class',
  'const',
  'continue',
  'covariant',
  'default',
  'deferred',
  'do',
  'dynamic',
  'else',
  'enum',
  'export',
  'extends',
  'extension',
  'external',
  'factory',
  'false',
  'final',
  'finally',
  'for',
  'function',
  'get',
  'hide',
  'if',
  'implements',
  'import',
  'in',
  'interface',
  'is',
  'late',
  'library',
  'mixin',
  'new',
  'null',
  'on',
  'operator',
  'part',
  'required',
  'rethrow',
  'return',
  'set',
  'show',
  'static',
  'super',
  'switch',
  'sync',
  'this',
  'throw',
  'true',
  'try',
  'typedef',
  'var',
  'void',
  'while',
  'with',
  'yield',
};

class _PermissionInfo {
  _PermissionInfo({required this.name, required this.category});

  final String name;
  final String category;
  String description = '';
  String level = '';
  String grantMode = '';
  int? since;
  String changeNote = '';

  /// 字段越全越优先（同一权限出现在多个分类页时用得上）。
  int get score =>
      (description.isEmpty ? 0 : 4) +
      (level.isEmpty ? 0 : 2) +
      (grantMode.isEmpty ? 0 : 2) +
      (since == null ? 0 : 1) +
      (changeNote.isEmpty ? 0 : 1);
}
