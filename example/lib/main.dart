// 示例应用：一个最小的「权限控制面板」。
//
// 插件本身没有任何界面 —— 它只把 `ohos.permission.*` 的查询 / 申请变成几次
// MethodChannel 调用。这里用按钮把三条 API 各触发一次，方便在真机上看弹窗、
// 看返回值、核对 metadata。
//
// 布局：宽屏（平板）左右分栏 —— 左栏是控制项，右栏是结果；窄屏（手机）上下分。
// 结果区是独立滚动的，新的结果插到顶部，调很多次也不会把按钮顶出屏幕。
//
// 左栏下半部分是「ACL 没配好」的反向演示：`ohos.permission.READ_PASTEBOARD` 是
// system_basic 级的 ACL 受限权限，示例**故意不声明、不给 ACL**，用来观察
// check → false / request 不弹框 / 读剪贴板拿到空内容 这条被拒绝的链路。
// （另一种失败形态是「声明了但 Profile 没 acls」，那会直接装不上，复现方式见 README。）

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:harmony_permission/harmony_permission.dart';

import 'ensure_quietly.dart';
import 'permission_badges.dart';
import 'permissions_browser.dart';

void main() {
  runApp(const HarmonyPermissionExampleApp());
}

class HarmonyPermissionExampleApp extends StatelessWidget {
  const HarmonyPermissionExampleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'harmony_permission',
      theme: ThemeData(colorSchemeSeed: Colors.teal, useMaterial3: true),
      // 关掉右上角的 DEBUG 角标：这一页要贴进 README 当效果图。
      debugShowCheckedModeBanner: false,
      home: const PermissionPanelPage(),
    );
  }
}

/// 结果行的语义，只影响左侧小圆点的颜色，不参与任何判定。
enum _LogKind { success, warning, error, info }

class _LogEntry {
  const _LogEntry(this.time, this.text, this.kind);

  final String time;
  final String text;
  final _LogKind kind;
}

class PermissionPanelPage extends StatefulWidget {
  const PermissionPanelPage({super.key});

  @override
  State<PermissionPanelPage> createState() => _PermissionPanelPageState();
}

class _PermissionPanelPageState extends State<PermissionPanelPage> {
  /// 演示用的一小撮权限：前三个不需要 ACL，最后一个是 ACL 受限的读剪贴板。
  static const List<OhosPermission> _candidates = <OhosPermission>[
    OhosPermission.camera,
    OhosPermission.microphone,
    OhosPermission.approximatelyLocation,
    OhosPermission.readPasteboard,
  ];

  static const TextStyle _mono = TextStyle(
    fontFamily: 'monospace',
    fontSize: 12.5,
    height: 1.4,
  );

  OhosPermission _selected = _candidates.first;
  final List<_LogEntry> _log = <_LogEntry>[];
  final ScrollController _logScroll = ScrollController();
  bool _busy = false;

  @override
  void dispose() {
    _logScroll.dispose();
    super.dispose();
  }

  Future<void> _run(Future<void> Function() action) async {
    setState(() => _busy = true);
    try {
      await action();
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  void _append(String message, [_LogKind kind = _LogKind.info]) {
    final String time = DateTime.now().toIso8601String().substring(11, 19);
    setState(() => _log.insert(0, _LogEntry(time, message, kind)));
    // 结果倒序排列，新的一条在最上面：用户滚到中间时把视图拉回顶部。
    if (_logScroll.hasClients && _logScroll.offset > 0) {
      _logScroll.jumpTo(0);
    }
  }

  Future<void> _check() {
    return _run(() async {
      final bool granted = await checkQuietly(_selected);
      _append(
        'check(${_selected.name}) → $granted',
        granted ? _LogKind.success : _LogKind.warning,
      );
    });
  }

  /// 一次申请拿到完整结果：`granted` 回答「成没成」，`dialogShown` 与
  /// `errorReason` 回答「为什么」—— 后者是 bool 说不清的部分：`false` 可能是
  /// 用户刚点了拒绝，也可能是系统压根不再弹框（只能去设置页开）。
  Future<void> _request() {
    return _run(() async {
      final Map<OhosPermission, PermissionRequestResult> result =
          await requestQuietly(<OhosPermission>[_selected]);
      if (result.isEmpty) {
        _append(
          'request(${_selected.name}) → 通道不可用（非 OHOS 平台？）',
          _LogKind.error,
        );
        return;
      }
      result.forEach(
        (OhosPermission permission, PermissionRequestResult detail) {
          _append(
            'request(${permission.name}) → ${detail.granted}'
            '（${_describe(detail)}）',
            _kindOf(detail),
          );
        },
      );
    });
  }

  /// 把 `authResults` 一个数字说不清的状态翻成人话。
  String _describe(PermissionRequestResult detail) {
    if (detail.granted) {
      return detail.dialogShown == true ? '已授予，本次弹了框' : '已授予，未弹框';
    }
    if (detail.invalidRequest) {
      final PermissionErrorReason? reason = detail.errorReason;
      return reason == null
          ? '申请无效（权限名或其声明有问题）'
          : '申请无效：${reason.message}';
    }
    if (detail.needsSettings) {
      return '系统不再弹框，需去设置页手动开启';
    }
    if (detail.deniedThisTime) {
      return '本次拒绝';
    }
    return '未授予';
  }

  _LogKind _kindOf(PermissionRequestResult detail) {
    if (detail.granted) {
      return _LogKind.success;
    }
    return detail.invalidRequest ? _LogKind.error : _LogKind.warning;
  }

  Future<void> _ensure() {
    return _run(() async {
      final bool granted = await ensureQuietly(_selected);
      _append(
        'ensure(${_selected.name}) → $granted',
        granted ? _LogKind.success : _LogKind.warning,
      );
    });
  }

  // ---- ACL 受限权限（READ_PASTEBOARD）：故意不声明、不给 ACL ----

  Future<void> _aclCheck() {
    return _run(() async {
      final bool granted = await checkQuietly(OhosPermission.readPasteboard);
      _append(
        'check(readPasteboard) → $granted（未声明/无 ACL 时应为 false）',
        granted ? _LogKind.success : _LogKind.warning,
      );
    });
  }

  Future<void> _aclRequest() {
    return _run(() async {
      final Map<OhosPermission, PermissionRequestResult> result =
          await requestQuietly(<OhosPermission>[OhosPermission.readPasteboard]);
      if (result.isEmpty) {
        _append(
          'request(readPasteboard) → 通道不可用（非 OHOS 平台？）',
          _LogKind.error,
        );
        return;
      }
      result.forEach(
        (OhosPermission permission, PermissionRequestResult detail) {
          _append(
            'request(readPasteboard) → ${detail.granted}'
            '（未声明时不会弹框：${_describe(detail)}）',
            _kindOf(detail),
          );
        },
      );
    });
  }

  Future<void> _readClipboard() {
    return _run(() async {
      String? text;
      try {
        final ClipboardData? data =
            await Clipboard.getData(Clipboard.kTextPlain);
        text = data?.text;
      } on MissingPluginException {
        _append('读剪贴板 → 通道不可用（非 OHOS 平台 / 测试环境）', _LogKind.error);
        return;
      } on PlatformException catch (error) {
        _append('读剪贴板 → 失败：${error.code} ${error.message}', _LogKind.error);
        return;
      }
      if (text == null || text.isEmpty) {
        _append('读剪贴板 → 空（被拒绝：未声明 / 无 ACL）', _LogKind.warning);
        return;
      }
      final String preview =
          text.length <= 20 ? text : '${text.substring(0, 20)}…';
      _append('读剪贴板 → ${text.length} 字符：$preview', _LogKind.success);
    });
  }

  @override
  Widget build(BuildContext context) {
    final double width = MediaQuery.sizeOf(context).width;
    // 横屏 / 平板：左右分栏，左栏可滚、右栏结果独立滚。
    // 竖屏手机：控制项固定在上方（不滚动），结果区吃掉剩余高度。
    final bool wide = width >= 700;
    final double leftWidth = (width * 0.42).clamp(300.0, 430.0).toDouble();

    return Scaffold(
      appBar: AppBar(
        title: const Text('harmony_permission'),
        actions: <Widget>[
          if (!wide)
            IconButton(
              tooltip: 'ACL 演示与说明',
              icon: const Icon(Icons.info_outline),
              onPressed: _showDetails,
            ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: wide
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  SizedBox(width: leftWidth, child: _controlColumn(context)),
                  const VerticalDivider(width: 1),
                  Expanded(child: _resultPanel(context)),
                ],
              )
            : Column(
                children: <Widget>[
                  _controlHeader(context),
                  const Divider(height: 1),
                  Expanded(child: _resultPanel(context)),
                ],
              ),
      ),
    );
  }

  /// 权限列表：全量 267 条可按分类筛选 / 搜索，选中后回填到控制面板。
  Future<void> _browsePermissions() async {
    final OhosPermission? picked = await Navigator.of(context).push<OhosPermission>(
      MaterialPageRoute<OhosPermission>(
        builder: (BuildContext context) =>
            PermissionsBrowserPage(current: _selected),
      ),
    );
    if (picked != null && mounted) {
      setState(() => _selected = picked);
    }
  }

  /// 竖屏：把「ACL 演示 + 宿主说明」挪进底部弹窗，把高度留给结果区。
  Future<void> _showDetails() {
    final ThemeData theme = Theme.of(context);
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (BuildContext context) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.72,
        maxChildSize: 0.95,
        minChildSize: 0.35,
        builder: (BuildContext context, ScrollController controller) =>
            SingleChildScrollView(
          controller: controller,
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
          child: Column(
            children: <Widget>[
              _aclCard(theme),
              const SizedBox(height: 12),
              _notesCard(theme),
            ],
          ),
        ),
      ),
    );
  }

  /// 宽屏左栏：说明 + 控制项 + ACL 演示，整栏自己滚。
  Widget _controlColumn(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text('权限运行时申请通道', style: theme.textTheme.titleSmall),
          const SizedBox(height: 2),
          Text(
            '插件只做查询 / 申请，界面与「要不要申请」「什么时候申请」由宿主决定。',
            style: theme.textTheme.bodySmall
                ?.copyWith(color: theme.colorScheme.outline),
          ),
          const SizedBox(height: 12),
          _picker(theme),
          const SizedBox(height: 10),
          _metaCard(theme),
          const SizedBox(height: 12),
          _actionButtons(),
          const SizedBox(height: 16),
          _aclCard(theme),
          const SizedBox(height: 12),
          _notesCard(theme),
        ],
      ),
    );
  }

  /// 竖屏固定头部：只留选择器 + metadata + 按钮，保证结果区有足够高度。
  Widget _controlHeader(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          _picker(theme),
          const SizedBox(height: 8),
          _metaCard(theme),
          const SizedBox(height: 10),
          _actionButtons(),
        ],
      ),
    );
  }

  /// 下拉默认只给演示用的几项；从权限列表挑来的其它权限临时补进来，
  /// 否则 DropdownButton 会因为 items 里没有匹配值而断言失败。
  List<OhosPermission> get _pickerItems => <OhosPermission>[
        ..._candidates,
        if (!_candidates.contains(_selected)) _selected,
      ];

  /// 下拉旁边跟一个「权限列表」按钮：267 条里挑权限比在下拉里翻更直观。
  Widget _picker(ThemeData theme) {
    return Row(
      children: <Widget>[
        Expanded(
          child: DropdownButtonFormField<OhosPermission>(
            // 从权限列表回填是在外部改的 `_selected`，FormField 不会因 initialValue
            // 变化刷新自己的值，只能换 key 让它按新值重建。
            key: ValueKey<OhosPermission>(_selected),
            initialValue: _selected,
            isExpanded: true,
            decoration: const InputDecoration(
              labelText: '权限',
              border: OutlineInputBorder(),
              isDense: true,
            ),
            items: _pickerItems
                .map((OhosPermission permission) =>
                    DropdownMenuItem<OhosPermission>(
                      value: permission,
                      child: Text(permission.value,
                          overflow: TextOverflow.ellipsis),
                    ))
                .toList(),
            onChanged: _busy
                ? null
                : (OhosPermission? value) {
                    if (value != null) {
                      setState(() => _selected = value);
                    }
                  },
          ),
        ),
        const SizedBox(width: 8),
        OutlinedButton.icon(
          onPressed: _busy ? null : _browsePermissions,
          icon: const Icon(Icons.manage_search, size: 18),
          label: const Text('权限列表'),
          style: OutlinedButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            minimumSize: const Size(0, 48),
            visualDensity: VisualDensity.compact,
          ),
        ),
      ],
    );
  }

  /// 权限信息用和权限列表一样的标签，一行顶原来五行；标签装不下的细节靠说明补。
  Widget _metaCard(ThemeData theme) {
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            PermissionBadges(permission: _selected, showCategory: true),
            const SizedBox(height: 8),
            Text(_selected.description, style: theme.textTheme.bodySmall),
            // 徽标只标出"哪个版本起变了"，具体变了什么在这里补全。
            if (_selected.changeNote != null) ...<Widget>[
              const SizedBox(height: 4),
              Text(
                '变更：${_selected.changeNote}',
                style: theme.textTheme.labelSmall,
              ),
            ],
            // 最后一行交代这份数据的来路：分类页官方更新时间 + 本地快照同步时间。
            const SizedBox(height: 6),
            Text(
              '官方更新 ${permissionsDocUpdatedAt[_selected.category] ?? '—'}'
              ' · 同步于 ${permissionsGeneratedAt.split('T').first}',
              style: theme.textTheme.labelSmall
                  ?.copyWith(color: theme.colorScheme.outline),
            ),
          ],
        ),
      ),
    );
  }

  Widget _actionButtons() {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: <Widget>[
        FilledButton.tonal(
          onPressed: _busy ? null : _check,
          child: const Text('check（不弹窗）'),
        ),
        FilledButton(
          onPressed: _busy ? null : _request,
          child: const Text('request（弹窗）'),
        ),
        FilledButton.tonal(
          onPressed: _busy ? null : _ensure,
          child: const Text('ensure（先查后申）'),
        ),
      ],
    );
  }

  Widget _aclCard(ThemeData theme) {
    return Card(
      margin: EdgeInsets.zero,
      color: theme.colorScheme.surfaceContainerHighest,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text('ACL 受限权限演示：READ_PASTEBOARD', style: theme.textTheme.titleSmall),
            const SizedBox(height: 4),
            Text(
              'system_basic 级权限要求签名 Profile 带 acls。本示例故意没有在 module.json5 里声明它，'
              '也没有 ACL —— 预期：check 返回 false；request 不弹框（未声明）；读剪贴板拿到空内容。',
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: <Widget>[
                OutlinedButton(
                  onPressed: _busy ? null : _aclCheck,
                  child: const Text('check(READ_PASTEBOARD)'),
                ),
                OutlinedButton(
                  onPressed: _busy ? null : _aclRequest,
                  child: const Text('request(READ_PASTEBOARD)'),
                ),
                OutlinedButton(
                  onPressed: _busy ? null : _readClipboard,
                  child: const Text('直接读剪贴板'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _notesCard(ThemeData theme) {
    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      color: theme.colorScheme.surfaceContainerLow,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text('宿主还要做的两件事', style: theme.textTheme.titleSmall),
            const SizedBox(height: 4),
            Text(
              '1. 在 ohos/entry/src/main/module.json5 的 requestPermissions 里声明；'
              'user_grant 权限要带 reason 与 usedScene。\n'
              '2. ACL 受限权限（如 READ_PASTEBOARD）要求签名 Profile 带对应 acls，'
              '否则安装或申请会失败。\n'
              '本示例已声明 CAMERA / MICROPHONE / APPROXIMATELY_LOCATION；'
              'READ_PASTEBOARD 没有 ACL 时会失败，属于预期。',
              style: theme.textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }

  Widget _resultPanel(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 8, 6),
          child: Row(
            children: <Widget>[
              Text('结果', style: theme.textTheme.titleSmall),
              const SizedBox(width: 8),
              Text(
                '${_log.length} 条',
                style: theme.textTheme.bodySmall
                    ?.copyWith(color: theme.colorScheme.outline),
              ),
              const Spacer(),
              TextButton.icon(
                onPressed: (_log.isEmpty || _busy)
                    ? null
                    : () => setState(_log.clear),
                icon: const Icon(Icons.delete_outline, size: 18),
                label: const Text('清空'),
              ),
            ],
          ),
        ),
        const Divider(height: 1),
        Expanded(
          child: _log.isEmpty
              ? Center(
                  child: Text(
                    '还没有调用记录',
                    style: theme.textTheme.bodySmall
                        ?.copyWith(color: theme.colorScheme.outline),
                  ),
                )
              : SelectionArea(
                  child: Scrollbar(
                    controller: _logScroll,
                    thumbVisibility: true,
                    child: ListView.separated(
                      controller: _logScroll,
                      padding: const EdgeInsets.fromLTRB(12, 10, 18, 16),
                      itemCount: _log.length,
                      separatorBuilder: (BuildContext context, int index) =>
                          const SizedBox(height: 7),
                      itemBuilder: (BuildContext context, int index) =>
                          _logRow(theme, _log[index]),
                    ),
                  ),
                ),
        ),
      ],
    );
  }

  Widget _logRow(ThemeData theme, _LogEntry entry) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(entry.time, style: _mono.copyWith(color: theme.colorScheme.outline)),
        const SizedBox(width: 8),
        Container(
          margin: const EdgeInsets.only(top: 5),
          width: 6,
          height: 6,
          decoration: BoxDecoration(
            color: _kindColor(theme, entry.kind),
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(child: Text(entry.text, style: _mono)),
      ],
    );
  }

  Color _kindColor(ThemeData theme, _LogKind kind) {
    switch (kind) {
      case _LogKind.success:
        return const Color(0xFF2E7D32);
      case _LogKind.warning:
        return const Color(0xFFEF6C00);
      case _LogKind.error:
        return const Color(0xFFC62828);
      case _LogKind.info:
        return theme.colorScheme.outline;
    }
  }

}
