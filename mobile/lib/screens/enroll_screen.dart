import 'package:flutter/material.dart';

import '../api/client.dart';
import '../l10n/l10n.dart';
import '../logic/rules.dart';
import '../logic/time.dart';
import '../ui/common.dart';

/// A code for student computers and the exact install commands (admins).
class EnrollScreen extends StatefulWidget {
  const EnrollScreen({super.key, this.roomId});

  final Int64? roomId;

  @override
  State<EnrollScreen> createState() => _EnrollScreenState();
}

class _EnrollScreenState extends State<EnrollScreen> {
  late Int64 _room = widget.roomId ?? Int64.ZERO;
  bool _wholeRoom = true;
  bool _busy = false;
  EnrollCode? _code;

  // Like the console: a room code (50 uses, 1 day) or one computer (15 min).
  static const _roomUses = 50;
  static const _roomTtl = 86400;
  static const _oneTtl = 900;

  @override
  void initState() {
    super.initState();
    final fleet = context.fleet;
    if (_room == 0 && fleet.rooms.length == 1) _room = fleet.rooms.keys.first;
  }

  Future<void> _create() async {
    setState(() => _busy = true);
    final session = context.session;
    await run(context, () async {
      final c = await session.call(
        (a) => a.admin.createEnrollCode(
          CreateEnrollCodeRequest(
            kind: EnrollCodeKind.ENROLL_AGENT,
            roomId: _room,
            maxUses: _wholeRoom ? _roomUses : 1,
            ttlSeconds: _wholeRoom ? _roomTtl : _oneTtl,
          ),
          options: GuardianApi.unary,
        ),
      );
      if (mounted) setState(() => _code = c);
    });
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final fleet = context.fleet;
    final session = context.session;
    final t = Theme.of(context);
    final code = _code;
    final target = session.address?.agentUrl ?? '';
    final pin = session.pin;
    final l = context.l;
    return Scaffold(
      appBar: AppBar(title: Text(l.addComputers)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            l.enrollIntro,
            style: t.textTheme.bodyMedium?.copyWith(color: t.colorScheme.onSurfaceVariant),
          ),
          const SizedBox(height: 20),
          DropdownButtonFormField<Int64>(
            initialValue: _room,
            decoration: InputDecoration(
              labelText: l.room,
              prefixIcon: const Icon(Icons.meeting_room_outlined),
            ),
            items: [
              DropdownMenuItem(value: Int64.ZERO, child: Text(l.noRoom)),
              for (final r in fleet.roomList) DropdownMenuItem(value: r.id, child: Text(r.name)),
            ],
            onChanged: _busy
                ? null
                : (v) => setState(() {
                    _room = v ?? Int64.ZERO;
                    _code = null;
                  }),
          ),
          const SizedBox(height: 16),
          SegmentedButton<bool>(
            segments: [
              ButtonSegment(
                value: true,
                icon: const Icon(Icons.groups_rounded),
                label: Text(l.wholeRoom),
              ),
              ButtonSegment(
                value: false,
                icon: const Icon(Icons.computer_rounded),
                label: Text(l.oneComputer),
              ),
            ],
            selected: {_wholeRoom},
            onSelectionChanged: _busy
                ? null
                : (s) => setState(() {
                    _wholeRoom = s.first;
                    _code = null;
                  }),
          ),
          const SizedBox(height: 8),
          Text(
            _wholeRoom
                ? l.codeForRoom(_roomUses, formatDuration(l, _roomTtl))
                : l.codeForOne(formatDuration(l, _oneTtl)),
            style: t.textTheme.bodySmall,
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: _busy ? null : _create,
            style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(48)),
            icon: const Icon(Icons.vpn_key_rounded),
            label: Text(code == null ? l.createCode : l.createAnotherCode),
          ),
          if (code != null) ...[
            const SizedBox(height: 24),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Text(l.code, style: t.textTheme.labelLarge),
                    const SizedBox(height: 4),
                    SelectableText(
                      code.code,
                      style: t.textTheme.headlineSmall?.copyWith(
                        fontFamily: 'monospace',
                        fontWeight: FontWeight.w700,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      l.codeSummary(
                        fleet.roomName(code.roomId),
                        code.maxUses,
                        formatKillTime(l, code.expiresAtUnix.toInt(), DateTime.now()),
                      ),
                      style: t.textTheme.bodySmall,
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            // Downloaded from GitHub: nothing to unpack on the student computer.
            CopyBox(label: l.windowsOnline, text: windowsOnlineCommand(target, pin, code.code)),
            const SizedBox(height: 16),
            CopyBox(label: l.linuxOnline, text: linuxOnlineCommand(target, pin, code.code)),
            const SizedBox(height: 8),
            ExpansionTile(
              tilePadding: EdgeInsets.zero,
              childrenPadding: const EdgeInsets.only(bottom: 8),
              title: Text(l.fromArchive),
              children: [
                CopyBox(label: l.windowsFolder, text: windowsEnrollCommand(target, pin, code.code)),
                const SizedBox(height: 16),
                CopyBox(label: l.linuxFolder, text: linuxEnrollCommand(target, pin, code.code)),
              ],
            ),
            if (pin != null) ...[
              const SizedBox(height: 16),
              CopyBox(label: l.certSha256, text: pin),
            ],
          ],
        ],
      ),
    );
  }
}
