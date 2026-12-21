import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../api/client.dart';
import '../logic/rules.dart';
import '../logic/time.dart';
import '../ui/app_list_editor.dart';
import '../ui/common.dart';

/// A computer's local `whitelist.txt`: programs allowed there on top of the
/// profile's list, while it runs a profile that allows only listed programs.
class WhitelistScreen extends StatefulWidget {
  const WhitelistScreen({super.key, required this.computerId});

  final Int64 computerId;

  @override
  State<WhitelistScreen> createState() => _WhitelistScreenState();
}

class _WhitelistScreenState extends State<WhitelistScreen> {
  LocalWhitelistInfo? _info;
  List<String> _draft = const [];
  bool _saving = false;
  String? _error;
  Timer? _timer;

  List<String> get _base => _info == null ? const [] : whitelistNames(_info!);
  bool get _dirty => _info != null && !listEquals(_draft, _base);

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _schedule() {
    _timer?.cancel();
    final pending = _info?.pending ?? false;
    _timer = Timer(Duration(seconds: pending ? 3 : 30), () {
      if (WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed) {
        _load();
      } else {
        _schedule();
      }
    });
  }

  Future<void> _load() async {
    final session = context.session;
    try {
      final info = await session.call(
        (a) => a.admin.getLocalWhitelist(
          ComputerIdRequest(id: widget.computerId),
          options: GuardianApi.unary,
        ),
      );
      if (!mounted) return;
      final wasDirty = _dirty;
      setState(() {
        _info = info;
        _error = null;
        if (!wasDirty) _draft = List.of(whitelistNames(info));
      });
    } catch (e) {
      if (mounted) setState(() => _error = describeError(e, api: session.api));
    }
    if (mounted) _schedule();
  }

  Future<void> _save() async {
    final info = _info;
    if (info == null) return;
    if (!info.reported && !info.pending && _draft.isNotEmpty) {
      final ok = await confirm(
        context,
        title: 'Replace an unseen list?',
        message:
            'This computer has not reported its whitelist yet. Saving replaces '
            'whatever its whitelist.txt holds now.',
        yes: 'Replace',
      );
      if (!ok || !mounted) return;
    }
    setState(() => _saving = true);
    final session = context.session;
    final ok = await run(context, () async {
      final r = await session.call(
        (a) => a.admin.setLocalWhitelist(
          SetLocalWhitelistRequest(computerId: widget.computerId, apps: _draft),
          options: GuardianApi.unary,
        ),
      );
      if (!mounted) return;
      setState(() {
        _info = r;
        _draft = List.of(whitelistNames(r));
      });
    }, done: 'Saved');
    if (mounted) {
      setState(() => _saving = false);
      if (ok) _schedule();
    }
  }

  @override
  Widget build(BuildContext context) {
    final fleet = context.fleet;
    final t = Theme.of(context);
    final info = _info;
    return PopScope(
      canPop: !_dirty,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final nav = Navigator.of(context);
        final leave = await confirm(
          context,
          title: 'Discard changes?',
          message: 'The whitelist was not saved.',
          yes: 'Discard',
          danger: true,
        );
        if (leave) nav.pop();
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            'Whitelist · ${fleet.computerName(widget.computerId)}',
            overflow: TextOverflow.ellipsis,
          ),
          actions: [
            IconButton(
              tooltip: 'Refresh',
              icon: const Icon(Icons.refresh_rounded),
              onPressed: _load,
            ),
          ],
        ),
        bottomNavigationBar: _dirty
            ? SafeArea(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: _saving ? null : () => setState(() => _draft = List.of(_base)),
                          child: const Text('Undo changes'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: FilledButton(
                          onPressed: _saving ? null : _save,
                          child: const Text('Save'),
                        ),
                      ),
                    ],
                  ),
                ),
              )
            : null,
        body: info == null
            ? (_error == null
                  ? const Center(child: CircularProgressIndicator())
                  : EmptyState(
                      icon: Icons.error_outline_rounded,
                      title: 'Could not load the whitelist',
                      message: _error,
                      action: FilledButton.tonal(onPressed: _load, child: const Text('Try again')),
                    ))
            : ListView(
                padding: const EdgeInsets.only(bottom: 24),
                children: [
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(
                      'Programs allowed on this computer on top of its profile\'s '
                      'list, while it runs a profile that allows only listed '
                      'programs. A program on a blocked list is still stopped.',
                      style: t.textTheme.bodyMedium?.copyWith(
                        color: t.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                  ..._status(info, t),
                  const SizedBox(height: 8),
                  AppListEditor(
                    apps: _draft,
                    enabled: !_saving,
                    emptyText: 'The whitelist is empty.',
                    onChanged: (v) => setState(() => _draft = v),
                  ),
                ],
              ),
      ),
    );
  }

  List<Widget> _status(LocalWhitelistInfo info, ThemeData t) {
    final now = DateTime.now();
    final out = <Widget>[];
    void add(IconData icon, String text, Color color) =>
        out.add(Banner2(icon: icon, text: text, color: color));
    if (info.reported) {
      add(
        Icons.check_circle_outline_rounded,
        'The computer reported ${info.apps.length} program${info.apps.length == 1 ? '' : 's'} '
        '${ago(info.reportedAtUnix.toInt(), now)}.',
        t.colorScheme.primary,
      );
    } else {
      add(
        Icons.help_outline_rounded,
        'The computer has not reported its whitelist yet.',
        t.colorScheme.outline,
      );
    }
    if (info.pending) {
      add(
        Icons.hourglass_top_rounded,
        info.online
            ? (info.editableNow
                  ? 'Waiting for the computer to apply the change…'
                  : 'Its agent is too old to change the whitelist; it applies after an update.')
            : 'The computer is offline; it applies the change when it connects.',
        Colors.orange.shade700,
      );
    } else if (info.online && !info.editableNow) {
      add(
        Icons.update_rounded,
        'Its agent is too old to change the whitelist from here.',
        Colors.orange.shade700,
      );
    }
    if (info.error.isNotEmpty) {
      add(
        Icons.error_outline_rounded,
        'The computer could not apply the last change: ${info.error}',
        t.colorScheme.error,
      );
    }
    if (_error != null) add(Icons.cloud_off_rounded, _error!, t.colorScheme.error);
    return [for (final w in out) Padding(padding: const EdgeInsets.only(bottom: 2), child: w)];
  }
}
