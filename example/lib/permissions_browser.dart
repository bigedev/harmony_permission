// 权限列表：按分类 / 级别 / 授权方式 / 起始版本筛，再加关键字搜索；
// 点一行把该权限带回控制面板。
//
// 267 条全部来自 `tool/sync_permissions.dart` 对华为文档的抓取；这一页只是把生成物
// 摊开给使用者查：级别、授权方式、是否受限开放权限、起始版本、变更信息。顶部右侧
// 显示的 `permissionsDocUpdatedAt` 是官方页面的更新时间，用来判断手里的插件是否过期。

import 'package:flutter/material.dart';
import 'package:harmony_permission/harmony_permission.dart';

import 'permission_badges.dart';

/// 权限列表的筛选条件。四个维度互不相干，全空即不筛。
///
/// 抽成独立类是为了能脱离界面单测：滑块区间换算、空条件、多条件相与这些容易写错的
/// 地方，不必靠拖控件来验证。
@immutable
class PermissionFilter {
  const PermissionFilter({
    this.query = '',
    this.category,
    this.level,
    this.grantMode,
    this.sinceMin,
    this.sinceMax,
  });

  /// 关键字，命中权限名 / 枚举名 / 官方说明。
  final String query;
  final PermissionCategory? category;
  final PermissionLevel? level;
  final PermissionGrantMode? grantMode;

  /// 起始版本区间的两端；`null` 表示这一端不限。
  final int? sinceMin;
  final int? sinceMax;

  bool get isActive =>
      query.trim().isNotEmpty ||
      category != null ||
      level != null ||
      grantMode != null ||
      sinceMin != null ||
      sinceMax != null;

  bool matches(OhosPermission permission) {
    if (category != null && permission.category != category) {
      return false;
    }
    if (level != null && permission.level != level) {
      return false;
    }
    if (grantMode != null && permission.grantMode != grantMode) {
      return false;
    }
    if (sinceMin != null || sinceMax != null) {
      final int? since = permission.since;
      // 官方文档没写起始版本的条目，在限定区间时直接排除，避免"看起来不限"。
      if (since == null) {
        return false;
      }
      if (sinceMin != null && since < sinceMin!) {
        return false;
      }
      if (sinceMax != null && since > sinceMax!) {
        return false;
      }
    }
    final String needle = query.trim().toLowerCase();
    if (needle.isEmpty) {
      return true;
    }
    return permission.value.toLowerCase().contains(needle) ||
        permission.name.toLowerCase().contains(needle) ||
        permission.description.toLowerCase().contains(needle);
  }

  List<OhosPermission> apply(Iterable<OhosPermission> source) =>
      source.where(matches).toList();
}

class PermissionsBrowserPage extends StatefulWidget {
  const PermissionsBrowserPage({super.key, required this.current});

  /// 控制面板当前选中的权限，列表里高亮它。
  final OhosPermission current;

  @override
  State<PermissionsBrowserPage> createState() => _PermissionsBrowserPageState();
}

class _PermissionsBrowserPageState extends State<PermissionsBrowserPage> {
  static const TextStyle _mono = TextStyle(
    fontFamily: 'monospace',
    fontSize: 12.5,
    height: 1.4,
  );

  /// 筛选行的左侧维度名。
  static const TextStyle _dimensionLabel = TextStyle(
    fontSize: 11.5,
    fontWeight: FontWeight.w600,
  );

  /// 数据里 `since` 的实际跨度（当前 6~26），滑块量程取它而不是写死。
  static final int _minSince = _sinceBounds().first;
  static final int _maxSince = _sinceBounds().last;

  static List<int> _sinceBounds() {
    final List<int> values = OhosPermission.values
        .map((OhosPermission permission) => permission.since)
        .whereType<int>()
        .toList()
      ..sort();
    if (values.isEmpty) {
      return <int>[7, 26];
    }
    return <int>[values.first, values.last];
  }

  final TextEditingController _search = TextEditingController();

  PermissionCategory? _category;
  PermissionLevel? _level;
  PermissionGrantMode? _grantMode;

  /// 起始版本区间；`null` 表示不限（等价于滑块拉满）。
  RangeValues? _since;
  String _query = '';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  PermissionFilter get _filter => PermissionFilter(
        query: _query,
        category: _category,
        level: _level,
        grantMode: _grantMode,
        sinceMin: _since?.start.round(),
        sinceMax: _since?.end.round(),
      );

  String get _sinceLabel {
    final RangeValues? since = _since;
    if (since == null) {
      return '不限';
    }
    return 'API ${since.start.round()}–${since.end.round()}';
  }

  String get _snapshotText {
    final PermissionCategory? category = _category;
    if (category != null) {
      return '官方更新 ${permissionsDocUpdatedAt[category] ?? '—'}';
    }
    return '同步于 ${permissionsGeneratedAt.split('T').first}';
  }

  void _resetFilters() {
    setState(() {
      _search.clear();
      _query = '';
      _category = null;
      _level = null;
      _grantMode = null;
      _since = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final PermissionFilter filter = _filter;
    final List<OhosPermission> list = filter.apply(OhosPermission.values);

    return Scaffold(
      // 搜索框在 AppBar 里，键盘弹出时不该压缩正文：横屏下压不下会黄条溢出。
      resizeToAvoidBottomInset: false,
      appBar: AppBar(
        title: const Text('权限列表'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(56),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
            child: TextField(
              controller: _search,
              decoration: InputDecoration(
                isDense: true,
                prefixIcon: const Icon(Icons.search),
                hintText: '搜索权限名或说明（pasteboard / camera…）',
                border: const OutlineInputBorder(),
                suffixIcon: _query.isEmpty
                    ? null
                    : IconButton(
                        tooltip: '清除关键字',
                        icon: const Icon(Icons.clear, size: 18),
                        onPressed: () => setState(() {
                          _search.clear();
                          _query = '';
                        }),
                      ),
              ),
              onChanged: (String value) => setState(() => _query = value),
            ),
          ),
        ),
      ),
      body: Column(
        children: <Widget>[
          _filterBar(theme),
          _summaryRow(theme, filter, list.length),
          const Divider(height: 1),
          Expanded(
            child: list.isEmpty
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        const Text('没有匹配的权限'),
                        if (filter.isActive)
                          TextButton(
                            onPressed: _resetFilters,
                            child: const Text('重置筛选'),
                          ),
                      ],
                    ),
                  )
                : ListView.separated(
                    // 键盘不会被正文挤压，那滚列表时顺手收起它。
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    itemCount: list.length,
                    separatorBuilder: (BuildContext context, int index) =>
                        const Divider(height: 1),
                    itemBuilder: (BuildContext context, int index) =>
                        _row(theme, list[index]),
                  ),
          ),
        ],
      ),
    );
  }

  /// 四行筛选：分类走官方分类页，级别 / 授权方式取文档原值，起始版本用双端滑块。
  Widget _filterBar(ThemeData theme) {
    return Container(
      width: double.infinity,
      color: theme.colorScheme.surfaceContainerLow,
      padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
      child: Column(
        children: <Widget>[
          _chipRow<PermissionCategory>(
            dimension: 'category',
            label: '分类',
            selected: _category,
            values: PermissionCategory.values,
            labelOf: (PermissionCategory value) => value.label,
            onSelected: (PermissionCategory? value) =>
                setState(() => _category = value),
          ),
          _chipRow<PermissionLevel>(
            dimension: 'level',
            label: '级别',
            selected: _level,
            values: PermissionLevel.values,
            labelOf: (PermissionLevel value) => value.value,
            onSelected: (PermissionLevel? value) =>
                setState(() => _level = value),
          ),
          _chipRow<PermissionGrantMode>(
            dimension: 'grant',
            label: '授权',
            selected: _grantMode,
            values: PermissionGrantMode.values,
            labelOf: (PermissionGrantMode value) => value.value,
            onSelected: (PermissionGrantMode? value) =>
                setState(() => _grantMode = value),
          ),
          _sinceRow(theme),
        ],
      ),
    );
  }

  Widget _chipRow<T>({
    required String dimension,
    required String label,
    required T? selected,
    required List<T> values,
    required String Function(T value) labelOf,
    required ValueChanged<T?> onSelected,
  }) {
    return SizedBox(
      height: 38,
      child: Row(
        children: <Widget>[
          SizedBox(width: 36, child: Text(label, style: _dimensionLabel)),
          Expanded(
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: <Widget>[
                Center(
                  child: _chip(
                    '全部',
                    key: Key('filter-$dimension-all'),
                    selected: selected == null,
                    onTap: () => onSelected(null),
                  ),
                ),
                for (final T value in values)
                  Center(
                    child: _chip(
                      labelOf(value),
                      key: Key('filter-$dimension-${labelOf(value)}'),
                      selected: selected == value,
                      onTap: () => onSelected(value),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// 起始版本是连续数值，用双端滑块比切档位更诚实：两端分别是区间上下界。
  Widget _sinceRow(ThemeData theme) {
    final RangeValues values =
        _since ?? RangeValues(_minSince.toDouble(), _maxSince.toDouble());
    return SizedBox(
      height: 42,
      child: Row(
        children: <Widget>[
          SizedBox(width: 36, child: Text('起始', style: _dimensionLabel)),
          Expanded(
            child: SliderTheme(
              data: SliderTheme.of(context).copyWith(
                trackHeight: 2,
                thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 7),
                overlayShape: const RoundSliderOverlayShape(overlayRadius: 12),
                valueIndicatorShape: const PaddleSliderValueIndicatorShape(),
                showValueIndicator: ShowValueIndicator.onlyForDiscrete,
              ),
              child: RangeSlider(
                key: const Key('filter-since'),
                values: values,
                min: _minSince.toDouble(),
                max: _maxSince.toDouble(),
                divisions: _maxSince - _minSince,
                labels: RangeLabels(
                  'API ${values.start.round()}',
                  'API ${values.end.round()}',
                ),
                onChanged: (RangeValues next) {
                  setState(() {
                    // 拉满等于不筛，这样"不限"只有一个状态，不必再维护开关。
                    final bool fullRange = next.start.round() <= _minSince &&
                        next.end.round() >= _maxSince;
                    _since = fullRange ? null : next;
                  });
                },
              ),
            ),
          ),
          SizedBox(
            width: 74,
            child: Text(
              _sinceLabel,
              textAlign: TextAlign.end,
              style: theme.textTheme.labelSmall,
            ),
          ),
        ],
      ),
    );
  }

  Widget _summaryRow(ThemeData theme, PermissionFilter filter, int count) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 6, 8, 6),
      child: Row(
        children: <Widget>[
          Text('共 $count 条', style: theme.textTheme.labelMedium),
          const Spacer(),
          if (filter.isActive)
            TextButton(
              onPressed: _resetFilters,
              style: TextButton.styleFrom(
                visualDensity: VisualDensity.compact,
                padding: const EdgeInsets.symmetric(horizontal: 8),
                minimumSize: const Size(0, 28),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: const Text('重置筛选'),
            ),
          const SizedBox(width: 8),
          Text(_snapshotText, style: theme.textTheme.labelSmall),
        ],
      ),
    );
  }

  Widget _chip(
    String label, {
    required Key key,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return Padding(
      key: key,
      padding: const EdgeInsets.only(right: 6),
      child: ChoiceChip(
        label: Text(label, style: const TextStyle(fontSize: 12)),
        selected: selected,
        onSelected: (bool _) => onTap(),
        visualDensity: VisualDensity.compact,
        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
    );
  }

  Widget _row(ThemeData theme, OhosPermission permission) {
    final bool selected = permission == widget.current;
    return ListTile(
      dense: true,
      selected: selected,
      onTap: () => Navigator.of(context).pop(permission),
      title: Text(permission.value, style: _mono),
      subtitle: Padding(
        padding: const EdgeInsets.only(top: 2),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              permission.description,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: 4),
            PermissionBadges(permission: permission),
            if (permission.changeNote != null) ...<Widget>[
              const SizedBox(height: 4),
              Text(
                '变更：${permission.changeNote}',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelSmall,
              ),
            ],
          ],
        ),
      ),
      trailing: selected ? const Icon(Icons.check, size: 18) : null,
    );
  }
}
