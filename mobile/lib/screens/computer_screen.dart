import 'package:flutter/material.dart';

import '../api/client.dart';
import '../logic/time.dart';
import '../state/fleet.dart';
import '../ui/common.dart';
import 'kills_screen.dart';
import 'whitelist_screen.dart';

/// One computer: status, what it runs, and (admins) its room, exception,
/// whitelist, name and revocation.
class ComputerScreen extends StatelessWidget {
  const ComputerScreen({super.key, required this.computerId});

  final Int64 computerId;

  Future<void> _update(BuildContext context, UpdateComputerRequest req, String done) async {
    final fleet = context.fleet;
    await run(context, () async {
      final c = await context.session.call(
        (a) => a.admin.updateComputer(req, options: GuardianApi.unary),
      );
      fleet.putComputer(c);
    }, done: done);
  }

  Future<void> _rename(BuildContext context, Computer c) async {
    final name = await promptText(
      context,
      title: 'Rename computer',
      label: 'Name',
      initial: c.name,
      validate: (v) => v.trim().isEmpty
          ? 'Type a name'
          : (v.trim().length > 64 ? 'At most 64 characters' : null),
    );
    if (name == null || name == c.name || !context.mounted) return;
    await _update(context, UpdateComputerRequest(id: c.id, name: name), 'Renamed');
  }

  Future<void> _pickRoom(BuildContext context, Computer c) async {
    final fleet = context.fleet;
    final picked = await showModalBottomSheet<Int64>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (ctx) => _Picker(
        title: 'Room of ${Fleet.displayName(c)}',
        items: [
          (Int64.ZERO, 'Not in a room', Icons.do_not_disturb_on_outlined),
          for (final r in fleet.roomList) (r.id, r.name, Icons.meeting_room_outlined),
        ],
        current: c.roomId,
      ),
    );
    if (picked == null || picked == c.roomId || !context.mounted) return;
    await _update(
      context,
      UpdateComputerRequest(id: c.id, roomId: picked),
      'Moved to ${fleet.roomName(picked)}',
    );
  }

  Future<void> _pickException(BuildContext context, Computer c) async {
    final fleet = context.fleet;
    await fleet.reloadProfiles().catchError((_) {});
    if (!context.mounted) return;
    final picked = await showModalBottomSheet<Int64>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (ctx) => _Picker(
        title: 'Exception profile',
        subtitle: 'This computer follows it whatever its room runs.',
        items: [
          (Int64.ZERO, 'No exception (follow the room)', Icons.do_not_disturb_on_outlined),
          for (final p in fleet.profileList) (p.id, p.name, modeIcon(p.mode)),
        ],
        current: c.exceptionProfileId,
      ),
    );
    if (picked == null || picked == c.exceptionProfileId || !context.mounted) return;
    await _update(
      context,
      UpdateComputerRequest(id: c.id, exceptionProfileId: picked),
      picked == 0 ? 'Exception removed' : 'Exception: ${fleet.profileName(picked)}',
    );
  }

  Future<void> _revoke(BuildContext context, Computer c) async {
    final ok = await confirm(
      context,
      title: 'Revoke ${Fleet.displayName(c)}?',
      message:
          'The server forgets this computer and refuses its key. To bring it '
          'back, enroll it again with a new code.',
      yes: 'Revoke',
      danger: true,
    );
    if (!ok || !context.mounted) return;
    final nav = Navigator.of(context);
    final done = await run(context, () async {
      await context.session.call(
        (a) => a.admin.revokeComputer(ComputerIdRequest(id: c.id), options: GuardianApi.unary),
      );
    }, done: '${Fleet.displayName(c)} revoked');
    if (done) nav.pop();
  }

  @override
  Widget build(BuildContext context) {
    final fleet = context.fleet;
    final admin = context.session.isAdmin;
    return ListenableBuilder(
      listenable: fleet,
      builder: (context, _) {
        final c = fleet.computers[computerId];
        if (c == null) {
          return Scaffold(
            appBar: AppBar(),
            body: const EmptyState(
              icon: Icons.computer_outlined,
              title: 'This computer is no longer here',
            ),
          );
        }
        final t = Theme.of(context);
        final now = DateTime.now();
        final effective = fleet.profile(c.effectiveProfileId);
        return Scaffold(
          appBar: AppBar(
            title: Text(Fleet.displayName(c)),
            actions: [
              if (admin)
                PopupMenuButton<String>(
                  onSelected: (v) => v == 'rename' ? _rename(context, c) : _revoke(context, c),
                  itemBuilder: (_) => const [
                    PopupMenuItem(value: 'rename', child: Text('Rename')),
                    PopupMenuItem(value: 'revoke', child: Text('Revoke…')),
                  ],
                ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.only(bottom: 24),
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        Icon(osIcon(c.os), size: 44, color: t.colorScheme.primary),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  StatusDot(online: c.online),
                                  const SizedBox(width: 8),
                                  Flexible(
                                    child: Text(
                                      computerStatus(c, now),
                                      style: t.textTheme.titleMedium,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              ProfileChip(
                                profile: effective,
                                fallback: fleet.profileName(c.effectiveProfileId),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    FilledButton.tonalIcon(
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => KillsScreen(computerId: c.id, standalone: true),
                        ),
                      ),
                      icon: const Icon(Icons.block_rounded),
                      label: const Text('Stopped programs'),
                    ),
                    if (admin)
                      FilledButton.tonalIcon(
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => WhitelistScreen(computerId: c.id)),
                        ),
                        icon: const Icon(Icons.playlist_add_check_rounded),
                        label: const Text('Local whitelist'),
                      ),
                  ],
                ),
              ),
              const SectionTitle('Policy'),
              ListTile(
                leading: const Icon(Icons.meeting_room_outlined),
                title: const Text('Room'),
                subtitle: Text(fleet.roomName(c.roomId)),
                trailing: admin ? const Icon(Icons.edit_outlined) : null,
                onTap: admin ? () => _pickRoom(context, c) : null,
              ),
              ListTile(
                leading: const Icon(Icons.star_outline_rounded),
                title: const Text('Exception profile'),
                subtitle: Text(
                  c.exceptionProfileId == 0
                      ? 'None — follows the room'
                      : fleet.profileName(c.exceptionProfileId),
                ),
                trailing: admin ? const Icon(Icons.edit_outlined) : null,
                onTap: admin ? () => _pickException(context, c) : null,
              ),
              ListTile(
                leading: Icon(modeIcon(effective?.mode ?? Mode.MODE_UNSPECIFIED)),
                title: const Text('Runs now'),
                subtitle: Text(
                  effective == null
                      ? fleet.profileName(c.effectiveProfileId)
                      : '${effective.name} · ${modeLabel(effective.mode)}',
                ),
              ),
              const SectionTitle('Details'),
              _Info('Name on the computer', c.hostname.isEmpty ? '—' : c.hostname),
              _Info('System', c.os.isEmpty ? '—' : c.os),
              _Info('Agent version', c.agentVersion.isEmpty ? '—' : c.agentVersion),
              _Info('Addresses', c.lanAddresses.isEmpty ? '—' : c.lanAddresses.join(', ')),
              _Info('Last seen', c.online ? 'Now' : ago(c.lastSeenUnix.toInt(), now)),
              _Info('Id', '${c.id}'),
            ],
          ),
        );
      },
    );
  }
}

class _Info extends StatelessWidget {
  const _Info(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => ListTile(
    dense: true,
    title: Text(label),
    subtitle: SelectableText(value, style: Theme.of(context).textTheme.bodyMedium),
  );
}

class _Picker extends StatelessWidget {
  const _Picker({required this.title, required this.items, required this.current, this.subtitle});

  final String title;
  final String? subtitle;
  final List<(Int64, String, IconData)> items;
  final Int64 current;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.75),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: t.textTheme.titleLarge),
                  if (subtitle != null) Text(subtitle!, style: t.textTheme.bodySmall),
                ],
              ),
            ),
            Flexible(
              child: ListView(
                shrinkWrap: true,
                children: [
                  for (final (id, name, icon) in items)
                    ListTile(
                      leading: Icon(icon),
                      title: Text(name),
                      selected: id == current,
                      trailing: id == current
                          ? Icon(Icons.check_circle_rounded, color: t.colorScheme.primary)
                          : null,
                      onTap: () => Navigator.pop(context, id),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
