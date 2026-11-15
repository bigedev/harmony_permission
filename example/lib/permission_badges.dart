// 权限标签：控制面板与权限列表共用同一套配色与文案，同一条权限在哪儿看都一个样。
//
// 文案全是官方文档原样值：权限级别、授权方式、分类页标题、since；只给「需 ACL」
// 补一句中文，因为文档里这一项叫「ACL 使能」但对使用者来说问的就是"要不要配 ACL"。

import 'package:flutter/material.dart';
import 'package:harmony_permission/harmony_permission.dart';

/// 变更说明里的「从哪个 API 版本开始变了」。
///
/// 官方句子按时间顺序写（`在API 9-19，…；从API 20开始，…`），所以取文中出现过的
/// 最大版本就是这次调整的生效版本；写法有 `API 12`、`API20`、`API 23 开始`、
/// `API版本26.0.0` 几种，主版本号够用。
int? changeApiVersion(String? changeNote) {
  if (changeNote == null || changeNote.isEmpty) {
    return null;
  }
  // 「版本」要整组可选：写成 `版本?` 只是让「本」可选，「版」会变成必选。
  final RegExp pattern = RegExp(r'API\s*(?:版本)?\s*(\d+)(?:\.\d+)*');
  int? latest;
  for (final RegExpMatch match in pattern.allMatches(changeNote)) {
    final int version = int.parse(match.group(1)!);
    if (latest == null || version > latest) {
      latest = version;
    }
  }
  return latest;
}

class PermissionBadges extends StatelessWidget {
  const PermissionBadges({
    super.key,
    required this.permission,
    this.showCategory = false,
    this.spacing = 6,
    this.runSpacing = 4,
  });

  final OhosPermission permission;

  /// 控制面板需要知道它属于哪个分类页；列表页的分类已经被筛过，不必重复。
  final bool showCategory;

  final double spacing;
  final double runSpacing;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    return Wrap(
      spacing: spacing,
      runSpacing: runSpacing,
      children: <Widget>[
        _badge(theme, permission.level.value, colors.secondaryContainer),
        _badge(theme, permission.grantMode.value, colors.tertiaryContainer),
        if (showCategory)
          _badge(theme, permission.category.label, colors.primaryContainer),
        if (permission.needsAcl)
          _badge(theme, '需 ACL', colors.errorContainer),
        if (permission.since != null)
          _badge(
            theme,
            'since ${permission.since}',
            colors.surfaceContainerHighest,
          ),
        // 授权范围 / 级别 / 支持设备在某个版本后变过，属于"看版本再决定"的提醒。
        if (permission.changeNote != null)
          _badge(
            theme,
            _changeLabel(permission.changeNote!),
            colors.errorContainer,
          ),
      ],
    );
  }

  String _changeLabel(String changeNote) {
    final int? version = changeApiVersion(changeNote);
    return version == null ? '有变更' : '变更 API $version';
  }

  Widget _badge(ThemeData theme, String text, Color background) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(text, style: theme.textTheme.labelSmall),
    );
  }
}
