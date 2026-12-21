import 'dart:async';

import 'package:flutter/material.dart';

import '../api/client.dart';
import '../logic/rules.dart';
import '../ui/common.dart';

/// Asks, then shuts down every computer of [room] now (`Control.SendCommand`),
/// optionally keeping the room off (`Control.SetRoomPower`), and shows each
/// computer's answer.
Future<void> shutdownRoom(BuildContext context, Room room) async {
  final pcs = context.fleet.computersIn(room.id);
  final online = pcs.where((c) => c.online).length;
  final keepOff = await showDialog<bool>(
    context: context,
    builder: (_) => _AskDialog(room: room, online: online, total: pcs.length),
  );
  if (keepOff == null || !context.mounted) return;
  final fleet = context.fleet;
  final session = context.session;
  String? id;
  final sent = await run(context, () async {
    if (keepOff) {
      final r = await session.call(
        (a) => a.control.setRoomPower(
          SetRoomPowerRequest(roomId: room.id, powerOff: true),
          options: GuardianApi.unary,
        ),
      );
      fleet.putRoom(r);
    }
    final r = await session.call(
      (a) => a.control.sendCommand(
        SendCommandRequest(
          roomId: room.id,
          command: Command(shutdown: ShutdownCmd(countdownSeconds: 0)),
          ttlSeconds: shutdownTtlSeconds,
        ),
        options: GuardianApi.unary,
      ),
    );
    id = r.commandId;
  });
  if (!sent || id == null || !context.mounted) return;
  await showDialog<void>(
    context: context,
    builder: (_) => _ProgressDialog(room: room, commandId: id!),
  );
}

/// Lets the computers of a kept-off [room] start again.
Future<void> letRoomStart(BuildContext context, Room room) async {
  final fleet = context.fleet;
  await run(context, () async {
    final r = await context.session.call(
      (a) => a.control.setRoomPower(
        SetRoomPowerRequest(roomId: room.id, powerOff: false),
        options: GuardianApi.unary,
      ),
    );
    fleet.putRoom(r);
  }, done: '${room.name}: computers can start');
}

class _AskDialog extends StatefulWidget {
  const _AskDialog({required this.room, required this.online, required this.total});

  final Room room;
  final int online;
  final int total;

  @override
  State<_AskDialog> createState() => _AskDialogState();
}

class _AskDialogState extends State<_AskDialog> {
  bool _keepOff = false;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final offline = widget.total - widget.online;
    return AlertDialog(
      icon: Icon(Icons.power_settings_new_rounded, color: t.colorScheme.error),
      title: Text('Shut down ${widget.room.name}?'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${widget.online} online ${widget.online == 1 ? 'computer' : 'computers'} '
            'will power off now. Unsaved work on them is lost.'
            '${offline > 0 ? ' $offline offline: skipped.' : ''}',
          ),
          const SizedBox(height: 8),
          CheckboxListTile(
            value: _keepOff,
            onChanged: (v) => setState(() => _keepOff = v ?? false),
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            title: const Text('Keep them off'),
            subtitle: const Text(
              'A computer started later shuts down again as soon as it reaches the '
              'server, until you let them start. Without internet it runs.',
            ),
          ),
        ],
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: t.colorScheme.error,
            foregroundColor: t.colorScheme.onError,
          ),
          onPressed: widget.online == 0 && !_keepOff
              ? null
              : () => Navigator.pop(context, _keepOff),
          child: const Text('Shut down'),
        ),
      ],
    );
  }
}

/// Re-reads the command every second until no computer is still on its way
/// (at most [_pollFor]).
class _ProgressDialog extends StatefulWidget {
  const _ProgressDialog({required this.room, required this.commandId});

  final Room room;
  final String commandId;

  @override
  State<_ProgressDialog> createState() => _ProgressDialogState();
}

const _pollFor = Duration(seconds: 20);

class _ProgressDialogState extends State<_ProgressDialog> {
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
    final waiting = _results.isEmpty || _results.any((r) => !shutdownResult(r).done);
    if (waiting && DateTime.now().difference(_started) < _pollFor) {
      _timer = Timer(const Duration(seconds: 1), _poll);
    }
  }

  @override
  Widget build(BuildContext context) {
    final fleet = context.fleet;
    final t = Theme.of(context);
    final ok = _results.where((r) => shutdownResult(r).ok).length;
    final rows = [
      ..._results,
    ]..sort((a, b) => fleet.computerName(a.computerId).compareTo(fleet.computerName(b.computerId)));
    return AlertDialog(
      title: Text('Shutting down ${widget.room.name}'),
      content: SizedBox(
        width: double.maxFinite,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('$ok of ${_results.length} shutting down.', style: t.textTheme.titleSmall),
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
                      leading: Icon(switch (shutdownResult(r)) {
                        (ok: true, done: _, text: _) => Icons.power_settings_new_rounded,
                        (ok: false, done: false, text: _) => Icons.schedule_rounded,
                        _ => Icons.error_outline_rounded,
                      }, color: shutdownResult(r).ok ? t.colorScheme.primary : null),
                      title: Text(fleet.computerName(r.computerId)),
                      subtitle: Text(shutdownResult(r).text),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
      actions: [FilledButton(onPressed: () => Navigator.pop(context), child: const Text('Close'))],
    );
  }
}
