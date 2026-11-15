// 签名材料入库闸门（结构测试，不测行为）。
//
// 背景：DevEco Studio 的「Automatically generate signature」会把证书**绝对路径**和
// **加密后的口令**写进 `build-profile.json5`。那属于机器相关材料，按
// `flutter-ohos-adaptation-spec` 是明确的提交黑名单内容。
//
// 两道闸：
//   1. 暂存区（= 即将入库的内容）里的 `*build-profile*.json5` 不许出现签名字段；
//      扫的是 index 而不是工作区，所以本机签完名、工作区被改脏也不会误报，只有真的
//      `git add` 进去才会红 —— 正是提交前该拦的时机。
//   2. 那类会被写入签名材料的具体文件必须仍被 `.gitignore` 覆盖，且有配套的
//      `.example.json5` 模板 —— 防止有人为了"让构建跑起来"把 ignore 行删掉。
//
// 维护方式：新增带签名需求的 example 工程时，同步在 `_ignoredBuildProfiles` 里加一行。

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// 会被写入签名材料的文件 → 配套模板。两者路径都相对仓库根。
const Map<String, String> _ignoredBuildProfiles = <String, String>{
  'example/ohos/build-profile.json5': 'example/ohos/build-profile.example.json5',
};

/// DevEco 自动签名写入 build-profile.json5 后出现的特征串。
const List<String> _signingFingerprints = <String>[
  '"storePassword"',
  '"keyPassword"',
  '"storeFile"',
  '"certpath"',
  '.p12',
  '.p7b',
];

/// 签名材料里必然带本机绝对路径（证书在用户 home 下）。
final RegExp _absoluteHomePath = RegExp(r'"/(?:Users|home)/[^"]*"');

String _repoRoot() {
  Directory dir = Directory.current.absolute;
  while (true) {
    if (Directory('${dir.path}${Platform.pathSeparator}.git').existsSync()) {
      return dir.path;
    }
    final Directory parent = dir.parent;
    if (parent.path == dir.path) {
      throw StateError('找不到 git 仓库根目录（当前目录：${Directory.current.path}）');
    }
    dir = parent;
  }
}

void main() {
  final String root = _repoRoot();

  ProcessResult git(List<String> args) =>
      Process.runSync('git', <String>['-C', root, ...args]);

  test('暂存区里的 build-profile*.json5 不含签名材料', () {
    final ProcessResult ls = git(<String>['ls-files', '--', '*build-profile*.json5']);
    expect(ls.exitCode, 0, reason: 'git ls-files 失败：${ls.stderr}');
    final List<String> paths = (ls.stdout as String)
        .split('\n')
        .map((String line) => line.trim())
        .where((String line) => line.isNotEmpty)
        .toList();
    expect(paths, isNotEmpty,
        reason: '一个 build-profile*.json5 都没扫到，说明本测试已经失效');

    final List<String> problems = <String>[];
    for (final String path in paths) {
      // `:path` 读的是 index 里的内容 —— 也就是下一次 commit 会写入的东西。
      final ProcessResult show = git(<String>['show', ':$path']);
      if (show.exitCode != 0) {
        problems.add('$path：读不到暂存内容（${(show.stderr as String).trim()}）');
        continue;
      }
      final String content = show.stdout as String;
      for (final String fingerprint in _signingFingerprints) {
        if (content.contains(fingerprint)) {
          problems.add('$path：命中签名字段 `$fingerprint`');
        }
      }
      final RegExpMatch? absolute = _absoluteHomePath.firstMatch(content);
      if (absolute != null) {
        problems.add('$path：含本机绝对路径 ${absolute.group(0)}');
      }
    }

    expect(problems, isEmpty,
        reason: '签名材料不该入库：\n${problems.join('\n')}\n'
            '修法：git restore --staged <该文件>，并把改动还原成模板里的空 signingConfigs。');
  });

  test('会被写入签名材料的 build-profile.json5 仍被 .gitignore 覆盖', () {
    for (final String path in _ignoredBuildProfiles.keys) {
      final ProcessResult ignored =
          git(<String>['check-ignore', '-q', '--', path]);
      expect(ignored.exitCode, 0,
          reason: '$path 没有被 .gitignore 覆盖 —— 一次 git add 就会把本机签名带进仓库');
    }
  });

  test('被 ignore 的 build-profile.json5 都有配套模板', () {
    for (final MapEntry<String, String> entry in _ignoredBuildProfiles.entries) {
      final File template = File('$root/${entry.value}');
      expect(template.existsSync(), isTrue,
          reason: '缺少模板 ${entry.value}：新克隆的仓库将无法构建（${entry.key} 不入库）');
      final String content = template.readAsStringSync();
      expect(content.contains('"signingConfigs": []'), isTrue,
          reason: '模板 ${entry.value} 的 signingConfigs 必须是空数组');
      for (final String fingerprint in _signingFingerprints) {
        expect(content.contains(fingerprint), isFalse,
            reason: '模板 ${entry.value} 里出现了签名字段 `$fingerprint`');
      }
    }
  });
}
