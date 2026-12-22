import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../api/client.dart';
import '../l10n/l10n.dart';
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
    final l = context.l;
    if (!info.reported && !info.pending && _draft.isNotEmpty) {
      final ok = await confirm(
        context,
        title: l.replaceUnseenTitle,
        message: l.replaceUnseenMessage,
        yes: l.replace,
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
    }, done: l.saved);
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
    final l = context.l;
    return PopScope(
      canPop: !_dirty,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final nav = Navigator.of(context);
        final leave = await confirm(
          context,
          title: l.discardTitle,
          message: l.discardWhitelist,
          yes: l.discard,
          danger: true,
        );
        if (leave) nav.pop();
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            l.whitelistOf(fleet.computerName(widget.computerId)),
            overflow: TextOverflow.ellipsis,
          ),
          actions: [
            IconButton(
              tooltip: l.refresh,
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
                          child: Text(l.undoChanges),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: FilledButton(onPressed: _saving ? null : _save, child: Text(l.save)),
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
                      title: l.whitelistLoadFailed,
                      message: _error,
                      action: FilledButton.tonal(onPressed: _load, child: Text(l.tryAgain)),
                    ))
            : ListView(
                padding: const EdgeInsets.only(bottom: 24),
                children: [
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(
                      l.whitelistIntro,
                      style: t.textTheme.bodyMedium?.copyWith(
                        color: t.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                  ..._status(l, info, t),
                  const SizedBox(height: 8),
                  AppListEditor(
                    apps: _draft,
                    enabled: !_saving,
                    emptyText: l.whitelistEmpty,
                    onChanged: (v) => setState(() => _draft = v),
                  ),
                ],
              ),
      ),
    );
  }

  List<Widget> _status(AppLocalizations l, LocalWhitelistInfo info, ThemeData t) {
    final now = DateTime.now();
    final out = <Widget>[];
    void add(IconData icon, String text, Color color) =>
        out.add(Banner2(icon: icon, text: text, color: color));
    if (info.reported) {
      add(
        Icons.check_circle_outline_rounded,
        l.whitelistReported(info.apps.length, ago(l, info.reportedAtUnix.toInt(), now)),
        t.colorScheme.primary,
      );
    } else {
      add(Icons.help_outline_rounded, l.whitelistNotReportedYet, t.colorScheme.outline);
    }
    if (info.pending) {
      add(
        Icons.hourglass_top_rounded,
        info.online
            ? (info.editableNow ? l.whitelistWaiting : l.whitelistAgentOldLater)
            : l.whitelistOffline,
        Colors.orange.shade700,
      );
    } else if (info.online && !info.editableNow) {
      add(Icons.update_rounded, l.whitelistAgentOld, Colors.orange.shade700);
    }
    if (info.error.isNotEmpty) {
      add(Icons.error_outline_rounded, l.whitelistError(info.error), t.colorScheme.error);
    }
    if (_error != null) add(Icons.cloud_off_rounded, _error!, t.colorScheme.error);
    return [for (final w in out) Padding(padding: const EdgeInsets.only(bottom: 2), child: w)];
  }
}
