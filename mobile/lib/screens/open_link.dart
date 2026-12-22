import 'dart:async';

import 'package:flutter/material.dart';

import '../api/client.dart';
import '../l10n/l10n.dart';
import '../logic/rules.dart';
import '../ui/common.dart';

/// Asks for a web address and opens it in the default browser of every
/// computer of [room] (`Control.SendCommand` with `site_open`), then shows each
/// computer's answer.
Future<void> openLink(BuildContext context, Room room) async {
  final url = await showDialog<String>(
    context: context,
    builder: (_) => _AskDialog(room: room),
  );
  if (url == null || !context.mounted) return;
  final session = context.session;
  String? id;
  final sent = await run(context, () async {
    final r = await session.call(
      (a) => a.control.sendCommand(
        SendCommandRequest(
          roomId: room.id,
          command: Command(siteOpen: SiteOpenCmd(url: url)),
          ttlSeconds: openLinkTtlSeconds,
        ),
        options: GuardianApi.unary,
      ),
    );
    id = r.commandId;
  });
  if (!sent || id == null || !context.mounted) return;
  await showDialog<void>(
    context: context,
    builder: (_) => _ResultDialog(room: room, url: url, commandId: id!),
  );
}

class _AskDialog extends StatefulWidget {
  const _AskDialog({required this.room});

  final Room room;

  @override
  State<_AskDialog> createState() => _AskDialogState();
}

class _AskDialogState extends State<_AskDialog> {
  final _text = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _open() {
    final r = normalizeUrl(context.l, _text.text);
    if (r.url == null) {
      setState(() => _error = r.error);
      return;
    }
    Navigator.pop(context, r.url);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return AlertDialog(
      title: Text(l.openLinkOn(widget.room.name)),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l.openLinkHelp),
          const SizedBox(height: 12),
          TextField(
            controller: _text,
            autofocus: true,
            keyboardType: TextInputType.url,
            autocorrect: false,
            textInputAction: TextInputAction.go,
            onSubmitted: (_) => _open(),
            onChanged: (_) {
              if (_error != null) setState(() => _error = null);
            },
            decoration: InputDecoration(
              labelText: l.link,
              hintText: 'https://…',
              errorText: _error,
              prefixIcon: const Icon(Icons.link_rounded),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(l.cancel)),
        FilledButton(onPressed: _open, child: Text(l.open)),
      ],
    );
  }
}

class _ResultDialog extends StatefulWidget {
  const _ResultDialog({required this.room, required this.url, required this.commandId});

  final Room room;
  final String url;
  final String commandId;

  @override
  State<_ResultDialog> createState() => _ResultDialogState();
}

class _ResultDialogState extends State<_ResultDialog> {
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

  bool get _busy => _results.isEmpty || _results.any((r) => !openLinkResult(context.l, r).done);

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
    if (_busy && DateTime.now().difference(_started) < const Duration(seconds: 15)) {
      _timer = Timer(const Duration(milliseconds: 700), _poll);
    }
  }

  @override
  Widget build(BuildContext context) {
    final fleet = context.fleet;
    final t = Theme.of(context);
    final l = context.l;
    final ok = _results.where((r) => openLinkResult(context.l, r).ok).length;
    final rows = [
      ..._results,
    ]..sort((a, b) => fleet.computerName(a.computerId).compareTo(fleet.computerName(b.computerId)));
    return AlertDialog(
      title: Text(l.linkOn(widget.room.name)),
      content: SizedBox(
        width: double.maxFinite,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.url,
              style: t.textTheme.bodySmall,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 8),
            Text(l.openedOnOf(ok, _results.length), style: t.textTheme.titleSmall),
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
                      leading: Icon(
                        openLinkResult(context.l, r).ok
                            ? Icons.open_in_browser_rounded
                            : Icons.error_outline_rounded,
                        color: openLinkResult(context.l, r).ok ? t.colorScheme.primary : null,
                      ),
                      title: Text(fleet.computerName(r.computerId)),
                      subtitle: Text(openLinkResult(context.l, r).text),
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
