import 'package:flutter/material.dart';

import '../api/client.dart';
import '../l10n/l10n.dart';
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
    final l = context.l;
    return Scaffold(
      appBar: AppBar(
        title: Text(l.navRooms),
        actions: [
          if (session.isAdmin)
            IconButton(
              tooltip: l.addComputers,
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
              label: Text(l.newRoom),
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
              title: l.noRoomsYet,
              message: session.isAdmin ? l.noRoomsAdmin : l.noRoomsTeacher,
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
    final l = context.l;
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
                      label: Text(l.keptOff),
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
                    pcs.isEmpty ? l.noComputers : l.onlineOf(online, pcs.length),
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
                      label: Text(l.switchProfile),
                    ),
                  ],
                ),
              ] else ...[
                const SizedBox(height: 4),
                Text(l.unassignedHelp, style: t.textTheme.bodySmall),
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
  final l = context.l;
  final picked = await showModalBottomSheet<Profile>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (ctx) => _ProfilePicker(
      title: l.profileFor(room.name),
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
      title: l.freeTitle,
      message: l.freeMessage(n, room.name),
      yes: l.switchTo(picked.name),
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
    final l = context.l;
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
                            ? modeLabel(l, p.mode)
                            : '${modeLabel(l, p.mode)} · ${programs(l, p.apps.length)}',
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
  final l = context.l;
  final name = await promptText(
    context,
    title: l.newRoom,
    label: l.name,
    ok: l.create,
    validate: (v) => _roomNameError(l, v),
  );
  if (name == null || !context.mounted) return;
  final fleet = context.fleet;
  await run(context, () async {
    final r = await context.session.call(
      (a) => a.admin.createRoom(CreateRoomRequest(name: name), options: GuardianApi.unary),
    );
    fleet.putRoom(r);
  }, done: l.roomCreated(name));
}

String? _roomNameError(AppLocalizations l, String v) {
  final n = v.trim().length;
  if (n == 0) return l.typeName;
  if (n > 64) return l.atMostChars(64);
  return null;
}

/// One room: its profile, its computers, and (admins) rename / delete.
class RoomScreen extends StatelessWidget {
  const RoomScreen({super.key, required this.roomId});

  final Int64 roomId;

  Future<void> _rename(BuildContext context, Room room) async {
    final l = context.l;
    final name = await promptText(
      context,
      title: l.renameRoom,
      label: l.name,
      initial: room.name,
      validate: (v) => _roomNameError(l, v),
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
    }, done: l.renamed);
  }

  Future<void> _delete(BuildContext context, Room room) async {
    final l = context.l;
    final ok = await confirm(
      context,
      title: l.deleteNamed(room.name),
      message: l.deleteRoomMessage,
      yes: l.delete,
      danger: true,
    );
    if (!ok || !context.mounted) return;
    final nav = Navigator.of(context);
    final done = await run(context, () async {
      await context.session.call(
        (a) => a.admin.deleteRoom(IdRequest(id: room.id), options: GuardianApi.unary),
      );
    }, done: l.deletedNamed(room.name));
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
        final l = context.l;
        return Scaffold(
          appBar: AppBar(
            title: Text(fleet.roomName(roomId)),
            actions: [
              if (admin && room != null)
                PopupMenuButton<String>(
                  onSelected: (v) =>
                      v == 'rename' ? _rename(context, room) : _delete(context, room),
                  itemBuilder: (_) => [
                    PopupMenuItem(value: 'rename', child: Text(l.rename)),
                    PopupMenuItem(value: 'delete', child: Text(l.deleteRoom)),
                  ],
                ),
            ],
          ),
          body: gone
              ? EmptyState(icon: Icons.meeting_room_outlined, title: l.roomGone)
              : ListView(
                  padding: const EdgeInsets.only(bottom: 24),
                  children: [
                    if (room != null && room.powerOff)
                      Banner2(
                        icon: Icons.power_off_rounded,
                        color: t.colorScheme.error,
                        text: l.keptOffBanner,
                        action: TextButton(
                          onPressed: () => letRoomStart(context, room),
                          child: Text(l.letThemStart),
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
                                Text(l.activeProfile, style: t.textTheme.labelLarge),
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
                                      label: Text(l.switchProfile),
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
                                    pcs.isEmpty ? l.noComputers : l.onlineOf(online, pcs.length),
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
                                    label: Text(l.stoppedPrograms),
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
                                      label: Text(l.addComputers),
                                    ),
                                  if (room != null && pcs.isNotEmpty)
                                    OutlinedButton.icon(
                                      onPressed: () => openLink(context, room),
                                      icon: const Icon(Icons.open_in_browser_rounded),
                                      label: Text(l.openLink),
                                    ),
                                  if (room != null && pcs.isNotEmpty)
                                    OutlinedButton.icon(
                                      onPressed: () => collectWorks(context, room),
                                      icon: const Icon(Icons.cloud_upload_rounded),
                                      label: Text(l.collectWorks),
                                    ),
                                  if (room != null && pcs.isNotEmpty)
                                    OutlinedButton.icon(
                                      style: OutlinedButton.styleFrom(
                                        foregroundColor: t.colorScheme.error,
                                      ),
                                      onPressed: () => shutdownRoom(context, room),
                                      icon: const Icon(Icons.power_settings_new_rounded),
                                      label: Text(l.shutDownAll),
                                    ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    if (pcs.isEmpty)
                      EmptyState(
                        icon: Icons.computer_outlined,
                        title: l.noComputersHere,
                        message: l.noComputersHereHelp,
                      )
                    else ...[
                      SectionTitle(l.navComputers),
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
    final l = context.l;
    final profile = fleet.profileName(c.effectiveProfileId);
    final parts = <String>[
      computerStatus(l, c, now),
      if (showRoom) fleet.roomName(c.roomId),
      c.exceptionProfileId != 0 ? l.profileException(profile) : profile,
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
