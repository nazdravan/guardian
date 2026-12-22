import 'dart:async';

import 'package:flutter/material.dart';

import '../api/client.dart';
import '../l10n/l10n.dart';
import '../logic/rules.dart';
import '../ui/common.dart';

/// Uploads the Documents folder of every computer of [room] to the works
/// storage (`Control.SendCommand` with `collect_works`) and follows each
/// computer's answer.
Future<void> collectWorks(BuildContext context, Room room) async {
  final session = context.session;
  String? id;
  final sent = await run(context, () async {
    final r = await session.call(
      (a) => a.control.sendCommand(
        SendCommandRequest(
          roomId: room.id,
          command: Command(collectWorks: CollectWorksCmd()),
          ttlSeconds: collectTtlSeconds,
        ),
        options: GuardianApi.unary,
      ),
    );
    id = r.commandId;
  });
  if (!sent || id == null || !context.mounted) return;
  await showDialog<void>(
    context: context,
    builder: (_) => _CollectDialog(room: room, commandId: id!),
  );
}

class _CollectDialog extends StatefulWidget {
  const _CollectDialog({required this.room, required this.commandId});

  final Room room;
  final String commandId;

  @override
  State<_CollectDialog> createState() => _CollectDialogState();
}

class _CollectDialogState extends State<_CollectDialog> {
  List<ComputerResult> _results = [];
  String? _error;
  Timer? _timer;
  final _started = DateTime.now();

  @override
  void initState() {
    super.initState();
    _poll();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  bool get _busy => _results.isEmpty || _results.any((r) => !collectResult(context.l, r).done);

  Future<void> _poll() async {
    try {
      final st = await context.session.call(
        (a) => a.control.getCommand(
          GetCommandRequest(commandId: widget.commandId),
          options: GuardianApi.unary,
        ),
      );
      if (!mounted) return;
      setState(() {
        _results = st.results;
        _error = null;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = describeError(e, api: context.session.api));
    }
    final limit = const Duration(seconds: collectTtlSeconds);
    if (_busy && DateTime.now().difference(_started) < limit) {
      _timer = Timer(const Duration(seconds: 2), _poll);
    }
  }

  @override
  Widget build(BuildContext context) {
    final fleet = context.fleet;
    final t = Theme.of(context);
    final l = context.l;
    final res = _results.map((r) => collectResult(l, r)).toList();
    final ok = res.where((r) => r.ok).length;
    final files = res.fold<int>(0, (n, r) => n + r.files);
    final rows = [
      ..._results,
    ]..sort((a, b) => fleet.computerName(a.computerId).compareTo(fleet.computerName(b.computerId)));
    return AlertDialog(
      title: Text(l.worksOf(widget.room.name)),
      content: SizedBox(
        width: double.maxFinite,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l.uploadedOf(ok, _results.length, files), style: t.textTheme.titleSmall),
            if (_busy) ...[const SizedBox(height: 8), const LinearProgressIndicator()],
            if (_error != null) ...[
              const SizedBox(height: 8),
              Text(_error!, style: TextStyle(color: t.colorScheme.error)),
            ],
            const SizedBox(height: 8),
            Flexible(
              child: ListView(
                shrinkWrap: true,
                children: [
                  for (final r in rows)
                    ListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(switch (collectResult(context.l, r)) {
                        (ok: true, done: _, text: _, files: _) => Icons.cloud_done_rounded,
                        (ok: false, done: false, text: _, files: _) => Icons.cloud_upload_rounded,
                        _ => Icons.error_outline_rounded,
                      }, color: collectResult(context.l, r).ok ? t.colorScheme.primary : null),
                      title: Text(fleet.computerName(r.computerId)),
                      subtitle: Text(collectResult(context.l, r).text),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
      actions: [FilledButton(onPressed: () => Navigator.pop(context), child: Text(l.close))],
    );
  }
}
