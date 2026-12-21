import 'package:flutter/material.dart';

import '../api/client.dart';
import '../state/fleet.dart';
import '../ui/common.dart';
import 'collect.dart';
import 'open_link.dart';
import 'computer_screen.dart';
import 'enroll_screen.dart';
import 'kills_screen.dart';
import 'shutdown.dart';

/// Every room the user may see, with its active profile and who is online.
class RoomsScreen extends StatelessWidget {
  const RoomsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final fleet = context.fleet;
    final session = context.session;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Rooms'),
        actions: [
          if (session.isAdmin)
            IconButton(
              tooltip: 'Add computers',
              icon: const Icon(Icons.add_link_rounded),
              onPressed: () =>
                  Navigator.push(context, MaterialPageRoute(builder: (_) => const EnrollScreen())),
            ),
        ],
      ),
      floatingActionButton: session.isAdmin
          ? FloatingActionButton.extended(
              onPressed: () => createRoom(context),
              icon: const Icon(Icons.add_rounded),
              label: const Text('New room'),
            )
          : null,
      body: ListenableBuilder(
        listenable: fleet,
        builder: (context, _) {
          if (!fleet.loaded) {
            return const Center(child: CircularProgressIndicator());
          }
          final rooms = fleet.roomList;
          final unassigned = session.isAdmin && fleet.hasUnassigned;
          if (rooms.isEmpty && !unassigned) {
            return EmptyState(
              icon: Icons.meeting_room_outlined,
              title: 'No rooms yet',
              message: session.isAdmin
                  ? 'Create a room, then add its computers with a room code.'
                  : 'Ask an administrator to give you a room.',
            );
          }
          return RefreshIndicator(
            onRefresh: () async {
              fleet.retryNow();
              await fleet.reloadProfiles();
            },
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
              children: [
                for (final r in rooms) ...[RoomCard(roomId: r.id), const SizedBox(height: 12)],
                if (unassigned) RoomCard(roomId: Int64.ZERO),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// A room: name, n/m online, the active profile (tap to switch).
class RoomCard extends StatelessWidget {
  const RoomCard({super.key, required this.roomId});

  /// 0 = computers without a room.
  final Int64 roomId;

  @override
  Widget build(BuildContext context) {
    final fleet = context.fleet;
    final t = Theme.of(context);
    final room = fleet.rooms[roomId];
    final pcs = fleet.computersIn(roomId);
    final online = pcs.where((c) => c.online).length;
    final profile = room == null ? null : fleet.profile(room.activeProfileId);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () =>
            Navigator.push(context, MaterialPageRoute(builder: (_) => RoomScreen(roomId: roomId))),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 8, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      fleet.roomName(roomId),
                      style: t.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (room != null && room.powerOff)
                    Chip(
                      avatar: Icon(Icons.power_off_rounded, size: 16, color: t.colorScheme.error),
                      label: const Text('Kept off'),
                      visualDensity: VisualDensity.compact,
                    ),
                  const Icon(Icons.chevron_right_rounded),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  StatusDot(online: online > 0),
                  const SizedBox(width: 8),
                  Text(
                    pcs.isEmpty ? 'No computers' : '$online of ${pcs.length} online',
                    style: t.textTheme.bodyMedium,
                  ),
                ],
              ),
              if (pcs.isNotEmpty) ...[
                const SizedBox(height: 8),
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: online / pcs.length,
                      minHeight: 6,
                      backgroundColor: t.colorScheme.surfaceContainerHighest,
                    ),
                  ),
                ),
              ],
              if (room != null) ...[
                const SizedBox(height: 12),
                Row(
                  children: [
                    Flexible(child: ProfileChip(profile: profile)),
                    const SizedBox(width: 4),
                    TextButton.icon(
                      onPressed: () => switchRoomProfile(context, room),
                      icon: const Icon(Icons.swap_horiz_rounded, size: 18),
                      label: const Text('Switch'),
                    ),
                  ],
                ),
              ] else ...[
                const SizedBox(height: 4),
                Text(
                  'They follow the school default profile or their own exception.',
                  style: t.textTheme.bodySmall,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// The profile picker of a room; a free profile asks first.
Future<void> switchRoomProfile(BuildContext context, Room room) async {
  final fleet = context.fleet;
  final session = context.session;
  final picked = await showModalBottomSheet<Profile>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (ctx) => _ProfilePicker(
      title: 'Profile for ${room.name}',
      current: room.activeProfileId,
      profiles: fleet.profileList,
    ),
  );
  if (picked == null || picked.id == room.activeProfileId || !context.mounted) {
    return;
  }
  if (picked.mode == Mode.MODE_FREE) {
    final n = fleet.computersIn(room.id).length;
    final ok = await confirm(
      context,
      title: 'Let them run anything?',
      message: 'All $n computers in ${room.name} will run any program. Continue?',
      yes: 'Switch to ${picked.name}',
    );
    if (!ok || !context.mounted) return;
  }
  await run(context, () async {
    final r = await session.call(
      (a) => a.control.setRoomProfile(
        SetRoomProfileRequest(roomId: room.id, profileId: picked.id),
        options: GuardianApi.unary,
      ),
    );
    fleet.putRoom(r);
  }, done: '${room.name}: ${picked.name}');
}

class _ProfilePicker extends StatelessWidget {
  const _ProfilePicker({required this.title, required this.current, required this.profiles});

  final String title;
  final Int64 current;
  final List<Profile> profiles;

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
              child: Text(title, style: t.textTheme.titleLarge),
            ),
            Flexible(
              child: ListView(
                shrinkWrap: true,
                children: [
                  for (final p in profiles)
                    ListTile(
                      leading: CircleAvatar(
                        backgroundColor: modeColor(context, p.mode).withValues(alpha: 0.15),
                        child: Icon(modeIcon(p.mode), color: modeColor(context, p.mode)),
                      ),
                      title: Text(p.name),
                      subtitle: Text(
                        p.mode == Mode.MODE_FREE
                            ? modeLabel(p.mode)
                            : '${modeLabel(p.mode)} · ${programs(p.apps.length)}',
                      ),
                      trailing: p.id == current
                          ? Icon(Icons.check_circle_rounded, color: t.colorScheme.primary)
                          : null,
                      selected: p.id == current,
                      onTap: () => Navigator.pop(context, p),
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

Future<void> createRoom(BuildContext context) async {
  final name = await promptText(
    context,
    title: 'New room',
    label: 'Name',
    ok: 'Create',
    validate: _roomNameError,
  );
  if (name == null || !context.mounted) return;
  final fleet = context.fleet;
  await run(context, () async {
    final r = await context.session.call(
      (a) => a.admin.createRoom(CreateRoomRequest(name: name), options: GuardianApi.unary),
    );
    fleet.putRoom(r);
  }, done: 'Room $name created');
}

String? _roomNameError(String v) {
  final n = v.trim().length;
  if (n == 0) return 'Type a name';
  if (n > 64) return 'At most 64 characters';
  return null;
}

/// One room: its profile, its computers, and (admins) rename / delete.
class RoomScreen extends StatelessWidget {
  const RoomScreen({super.key, required this.roomId});

  final Int64 roomId;

  Future<void> _rename(BuildContext context, Room room) async {
    final name = await promptText(
      context,
      title: 'Rename room',
      label: 'Name',
      initial: room.name,
      validate: _roomNameError,
    );
    if (name == null || name == room.name || !context.mounted) return;
    final fleet = context.fleet;
    await run(context, () async {
      final r = await context.session.call(
        (a) => a.admin.renameRoom(
          RenameRoomRequest(id: room.id, name: name),
          options: GuardianApi.unary,
        ),
      );
      fleet.putRoom(r);
    }, done: 'Renamed');
  }

  Future<void> _delete(BuildContext context, Room room) async {
    final ok = await confirm(
      context,
      title: 'Delete ${room.name}?',
      message:
          'Its computers keep running, without a room: they follow the school '
          'default profile until you put them in another room.',
      yes: 'Delete',
      danger: true,
    );
    if (!ok || !context.mounted) return;
    final nav = Navigator.of(context);
    final done = await run(context, () async {
      await context.session.call(
        (a) => a.admin.deleteRoom(IdRequest(id: room.id), options: GuardianApi.unary),
      );
    }, done: '${room.name} deleted');
    if (done) nav.pop();
  }

  @override
  Widget build(BuildContext context) {
    final fleet = context.fleet;
    final admin = context.session.isAdmin;
    return ListenableBuilder(
      listenable: fleet,
      builder: (context, _) {
        final room = fleet.rooms[roomId];
        final gone = roomId != 0 && room == null;
        final pcs = fleet.computersIn(roomId);
        final online = pcs.where((c) => c.online).length;
        final t = Theme.of(context);
        return Scaffold(
          appBar: AppBar(
            title: Text(fleet.roomName(roomId)),
            actions: [
              if (admin && room != null)
                PopupMenuButton<String>(
                  onSelected: (v) =>
                      v == 'rename' ? _rename(context, room) : _delete(context, room),
                  itemBuilder: (_) => const [
                    PopupMenuItem(value: 'rename', child: Text('Rename')),
                    PopupMenuItem(value: 'delete', child: Text('Delete room')),
                  ],
                ),
            ],
          ),
          body: gone
              ? const EmptyState(
                  icon: Icons.meeting_room_outlined,
                  title: 'This room no longer exists',
                )
              : ListView(
                  padding: const EdgeInsets.only(bottom: 24),
                  children: [
                    if (room != null && room.powerOff)
                      Banner2(
                        icon: Icons.power_off_rounded,
                        color: t.colorScheme.error,
                        text:
                            'Kept off: a computer started here shuts down as soon as it '
                            'reaches the server.',
                        action: TextButton(
                          onPressed: () => letRoomStart(context, room),
                          child: const Text('Let them start'),
                        ),
                      ),
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (room != null) ...[
                                Text('Active profile', style: t.textTheme.labelLarge),
                                const SizedBox(height: 8),
                                Row(
                                  children: [
                                    Expanded(
                                      child: Align(
                                        alignment: Alignment.centerLeft,
                                        child: ProfileChip(
                                          profile: fleet.profile(room.activeProfileId),
                                        ),
                                      ),
                                    ),
                                    FilledButton.tonalIcon(
                                      onPressed: () => switchRoomProfile(context, room),
                                      icon: const Icon(Icons.swap_horiz_rounded),
                                      label: const Text('Switch'),
                                    ),
                                  ],
                                ),
                                const Divider(height: 28),
                              ],
                              Row(
                                children: [
                                  StatusDot(online: online > 0),
                                  const SizedBox(width: 8),
                                  Text(
                                    pcs.isEmpty
                                        ? 'No computers'
                                        : '$online of ${pcs.length} online',
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: [
                                  OutlinedButton.icon(
                                    onPressed: () => Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => KillsScreen(
                                          roomId: roomId,
                                          unassigned: roomId == 0,
                                          standalone: true,
                                        ),
                                      ),
                                    ),
                                    icon: const Icon(Icons.block_rounded),
                                    label: const Text('Stopped programs'),
                                  ),
                                  if (admin && room != null)
                                    OutlinedButton.icon(
                                      onPressed: () => Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) => EnrollScreen(roomId: room.id),
                                        ),
                                      ),
                                      icon: const Icon(Icons.add_link_rounded),
                                      label: const Text('Add computers'),
                                    ),
                                  if (room != null && pcs.isNotEmpty)
                                    OutlinedButton.icon(
                                      onPressed: () => openLink(context, room),
                                      icon: const Icon(Icons.open_in_browser_rounded),
                                      label: const Text('Open link'),
                                    ),
                                  if (room != null && pcs.isNotEmpty)
                                    OutlinedButton.icon(
                                      onPressed: () => collectWorks(context, room),
                                      icon: const Icon(Icons.cloud_upload_rounded),
                                      label: const Text('Collect works'),
                                    ),
                                  if (room != null && pcs.isNotEmpty)
                                    OutlinedButton.icon(
                                      style: OutlinedButton.styleFrom(
                                        foregroundColor: t.colorScheme.error,
                                      ),
                                      onPressed: () => shutdownRoom(context, room),
                                      icon: const Icon(Icons.power_settings_new_rounded),
                                      label: const Text('Shut down all'),
                                    ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    if (pcs.isEmpty)
                      const EmptyState(
                        icon: Icons.computer_outlined,
                        title: 'No computers here yet',
                        message: 'Computers join with a room code from "Add computers".',
                      )
                    else ...[
                      const SectionTitle('Computers'),
                      for (final c in pcs) ComputerTile(computer: c),
                    ],
                  ],
                ),
        );
      },
    );
  }
}

/// A computer in a list: status, name, its effective profile.
class ComputerTile extends StatelessWidget {
  const ComputerTile({super.key, required this.computer, this.showRoom = false});

  final Computer computer;
  final bool showRoom;

  @override
  Widget build(BuildContext context) {
    final fleet = context.fleet;
    final c = computer;
    final now = DateTime.now();
    final parts = <String>[
      computerStatus(c, now),
      if (showRoom) fleet.roomName(c.roomId),
      fleet.profileName(c.effectiveProfileId) + (c.exceptionProfileId != 0 ? ' (exception)' : ''),
    ];
    return ListTile(
      leading: Stack(
        clipBehavior: Clip.none,
        children: [
          Icon(osIcon(c.os), size: 32),
          Positioned(right: -2, bottom: -2, child: StatusDot(online: c.online, size: 12)),
        ],
      ),
      title: Text(Fleet.displayName(c), overflow: TextOverflow.ellipsis),
      subtitle: Text(parts.join(' · '), maxLines: 2, overflow: TextOverflow.ellipsis),
      trailing: const Icon(Icons.chevron_right_rounded),
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => ComputerScreen(computerId: c.id)),
      ),
    );
  }
}
