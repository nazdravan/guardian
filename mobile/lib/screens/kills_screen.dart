import 'dart:async';

import 'package:flutter/material.dart';

import '../api/client.dart';
import '../logic/rules.dart';
import '../logic/time.dart';
import '../state/fleet.dart';
import '../ui/common.dart';

/// Programs the agents closed, newest first, grouped by day; admins can allow
/// one on its computer (local whitelist) or in its profile.
class KillsScreen extends StatefulWidget {
  const KillsScreen({
    super.key,
    this.roomId,
    this.computerId,
    this.unassigned = false,
    this.standalone = false,
  });

  final Int64? roomId;
  final Int64? computerId;

  /// Only computers without a room (the server has no such filter: every
  /// computer is asked for and the others are dropped).
  final bool unassigned;

  /// Pushed from a room or a computer (has a back button).
  final bool standalone;

  @override
  State<KillsScreen> createState() => _KillsScreenState();
}

/// Room filter values: a room id, or one of these.
final _allRooms = Int64(-1);
final _noRoom = Int64.ZERO;

class _KillsScreenState extends State<KillsScreen> {
  late Int64 _room = widget.unassigned ? _noRoom : (widget.roomId ?? _allRooms);
  late Int64 _computer = widget.computerId ?? Int64.ZERO;
  Period _period = Period.today;

  List<Kill> _kills = const [];
  bool _loading = true;
  String? _error;
  Timer? _timer;
  int _seq = 0;

  /// Programs allowed from here: "computer|name".
  final Set<String> _allowed = {};

  static const _limit = 2000;

  @override
  void initState() {
    super.initState();
    _load();
    _timer = Timer.periodic(const Duration(seconds: 30), (_) {
      if (WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed) {
        _load(quiet: true);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _load({bool quiet = false}) async {
    final seq = ++_seq;
    if (!quiet) {
      setState(() {
        _loading = true;
        _error = null;
      });
    }
    final session = context.session;
    final fleet = context.fleet;
    try {
      final r = await session.call(
        (a) => a.control.listKills(
          ListKillsRequest(
            computerId: _computer,
            roomId: _room > 0 ? _room : Int64.ZERO,
            sinceUnix: Int64(_period.since(DateTime.now())),
            limit: _limit,
          ),
          options: GuardianApi.unary,
        ),
      );
      if (!mounted || seq != _seq) return;
      var kills = r.kills.toList();
      if (_room == _noRoom && _computer == 0) {
        kills = kills.where((k) => fleet.computers[k.computerId]?.roomId == 0).toList();
      }
      setState(() {
        _kills = kills;
        _loading = false;
        _error = null;
      });
    } catch (e) {
      if (!mounted || seq != _seq) return;
      setState(() {
        _loading = false;
        _error = describeError(e, api: session.api);
      });
    }
  }

  String _roomLabel(Fleet fleet, Int64 id) {
    if (id == _allRooms) return 'All rooms';
    return fleet.roomName(id);
  }

  Future<void> _chooseRoom(Fleet fleet, bool admin) async {
    final items = <(Int64, String)>[
      (_allRooms, 'All rooms'),
      for (final r in fleet.roomList) (r.id, r.name),
      if (admin) (_noRoom, 'Not in a room'),
    ];
    final v = await _pick('Room', items, _room);
    if (v == null || v == _room) return;
    setState(() {
      _room = v;
      final c = fleet.computers[_computer];
      if (c != null && v != _allRooms && c.roomId != v) _computer = Int64.ZERO;
    });
    _load();
  }

  Future<void> _chooseComputer(Fleet fleet) async {
    final pcs = fleet.computerList.where((c) => _room == _allRooms || c.roomId == _room).toList()
      ..sort(
        (a, b) => Fleet.displayName(a).toLowerCase().compareTo(Fleet.displayName(b).toLowerCase()),
      );
    final v = await _pick('Computer', [
      (Int64.ZERO, 'All computers'),
      for (final c in pcs) (c.id, Fleet.displayName(c)),
    ], _computer);
    if (v == null || v == _computer) return;
    setState(() => _computer = v);
    _load();
  }

  Future<void> _choosePeriod() async {
    final v = await _pick('Period', [
      for (final p in Period.values) (Int64(p.index), p.label),
    ], Int64(_period.index));
    if (v == null) return;
    setState(() => _period = Period.values[v.toInt()]);
    _load();
  }

  Future<Int64?> _pick(String title, List<(Int64, String)> items, Int64 current) {
    return showModalBottomSheet<Int64>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (ctx) => SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(ctx).height * 0.7),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
                child: Text(title, style: Theme.of(ctx).textTheme.titleLarge),
              ),
              Flexible(
                child: ListView(
                  shrinkWrap: true,
                  children: [
                    for (final (id, label) in items)
                      ListTile(
                        title: Text(label),
                        selected: id == current,
                        trailing: id == current ? const Icon(Icons.check_rounded) : null,
                        onTap: () => Navigator.pop(ctx, id),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _rowActions(Kill k) async {
    final fleet = context.fleet;
    final admin = context.session.isAdmin;
    final c = fleet.computers[k.computerId];
    final profile = c == null ? null : fleet.profile(c.effectiveProfileId);
    final inProfile = profile != null && profilePlan(profile, k.name) is ProfileAlready;
    final inWhitelist = _allowed.contains('${k.computerId}|${k.name}');
    final name = fleet.computerName(k.computerId);
    final action = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (ctx) {
        final t = Theme.of(ctx);
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(k.name, style: t.textTheme.titleLarge),
                    Text(
                      '$name · ${k.user.isEmpty ? 'unknown user' : k.user} · '
                      '${formatKillTime(k.minuteUnix.toInt(), DateTime.now())} · '
                      '${k.count == 1 ? 'closed once' : 'closed ${k.count} times'}',
                      style: t.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              if (admin) ...[
                ListTile(
                  leading: const Icon(Icons.playlist_add_check_rounded),
                  title: Text(inWhitelist ? 'In the whitelist of $name' : 'Allow on $name'),
                  subtitle: const Text(
                    'Adds it to this computer\'s local whitelist. Helps only '
                    'while it runs a profile that allows listed programs.',
                  ),
                  enabled: !inWhitelist,
                  onTap: () => Navigator.pop(ctx, 'local'),
                ),
                if (profile != null && profile.mode == Mode.MODE_WHITELIST)
                  ListTile(
                    leading: const Icon(Icons.verified_user_outlined),
                    title: Text(
                      inProfile ? 'In profile ${profile.name}' : 'Allow in profile ${profile.name}',
                    ),
                    subtitle: Text(_profileUse(fleet, profile)),
                    enabled: !inProfile,
                    onTap: () => Navigator.pop(ctx, 'profile'),
                  )
                else if (profile != null)
                  ListTile(
                    leading: const Icon(Icons.info_outline_rounded),
                    title: Text('${profile.name}: ${modeShort(profile.mode).toLowerCase()}'),
                    subtitle: Text(
                      profile.mode == Mode.MODE_BLACKLIST
                          ? 'It was stopped because it is on the blocked list. Remove it from the profile to allow it.'
                          : 'This profile runs anything.',
                    ),
                    enabled: false,
                  ),
              ],
              if (_computer != k.computerId)
                ListTile(
                  leading: const Icon(Icons.filter_alt_outlined),
                  title: Text('Only $name'),
                  onTap: () => Navigator.pop(ctx, 'filter'),
                ),
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    );
    if (!mounted || action == null) return;
    switch (action) {
      case 'filter':
        setState(() => _computer = k.computerId);
        _load();
      case 'local':
        await _allowLocal(k);
      case 'profile':
        if (profile != null) await _allowInProfile(k, profile.id);
    }
  }

  String _profileUse(Fleet fleet, Profile p) {
    final rooms = fleet.roomList
        .where((r) => r.activeProfileId == p.id)
        .map((r) => r.name)
        .toList();
    final base = 'Every computer using ${p.name} gets it';
    return rooms.isEmpty ? '$base.' : '$base (now: ${rooms.join(', ')}).';
  }

  Future<void> _allowLocal(Kill k) async {
    final session = context.session;
    final name = context.fleet.computerName(k.computerId);
    String? done;
    final ok = await run(context, () async {
      final info = await session.call(
        (a) => a.admin.getLocalWhitelist(
          ComputerIdRequest(id: k.computerId),
          options: GuardianApi.unary,
        ),
      );
      switch (allowPlan(info, k.name)) {
        case AllowBadName():
          throw '"${k.name}" is not a name a whitelist can hold.';
        case AllowNotReported():
          throw '$name has not reported its whitelist yet (agent too old or '
              'never connected), so it cannot be changed safely.';
        case AllowAlready():
          done = '${k.name} is already in the whitelist of $name';
        case AllowSet(:final apps):
          final r = await session.call(
            (a) => a.admin.setLocalWhitelist(
              SetLocalWhitelistRequest(computerId: k.computerId, apps: apps),
              options: GuardianApi.unary,
            ),
          );
          done = r.editableNow
              ? '${k.name} allowed on $name'
              : '${k.name} allowed on $name; it applies when the computer connects';
      }
    });
    if (!mounted || !ok) return;
    setState(() => _allowed.add('${k.computerId}|${k.name}'));
    toast(context, done!);
  }

  Future<void> _allowInProfile(Kill k, Int64 profileId) async {
    final session = context.session;
    final fleet = context.fleet;
    String? done;
    final ok = await run(context, () async {
      // Fresh from the server, so an edit made meanwhile is kept.
      final list = await session.call(
        (a) => a.admin.listProfiles(Empty(), options: GuardianApi.unary),
      );
      final p = list.profiles.where((p) => p.id == profileId).firstOrNull;
      if (p == null) throw 'The profile no longer exists.';
      switch (profilePlan(p, k.name)) {
        case ProfileBadName():
          throw '"${k.name}" is not a name a profile can hold.';
        case ProfileNotWhitelist():
          throw '${p.name} no longer allows only listed programs.';
        case ProfileAlready():
          fleet.putProfile(p);
          done = '${k.name} is already in ${p.name}';
        case ProfileSet(:final apps):
          final saved = await session.call(
            (a) => a.admin.updateProfile(
              Profile(id: p.id, name: p.name, mode: p.mode, apps: apps),
              options: GuardianApi.unary,
            ),
          );
          fleet.putProfile(saved);
          done = '${k.name} allowed in ${p.name}';
      }
    });
    if (ok && mounted) toast(context, done!);
  }

  @override
  Widget build(BuildContext context) {
    final fleet = context.fleet;
    final admin = context.session.isAdmin;
    final t = Theme.of(context);
    final fixedComputer = widget.computerId != null;
    final title = fixedComputer
        ? 'Stopped on ${fleet.computerName(widget.computerId!)}'
        : (widget.standalone ? 'Stopped · ${_roomLabel(fleet, _room)}' : 'Stopped programs');
    return Scaffold(
      appBar: AppBar(
        title: Text(title, overflow: TextOverflow.ellipsis),
        automaticallyImplyLeading: widget.standalone,
        actions: [
          IconButton(
            tooltip: 'Refresh',
            icon: const Icon(Icons.refresh_rounded),
            onPressed: _loading ? null : _load,
          ),
        ],
      ),
      body: Column(
        children: [
          SizedBox(
            height: 52,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              children: [
                if (!fixedComputer && !widget.standalone) ...[
                  _FilterChip(
                    icon: Icons.meeting_room_outlined,
                    label: _roomLabel(fleet, _room),
                    active: _room != _allRooms,
                    onTap: () => _chooseRoom(fleet, admin),
                  ),
                  const SizedBox(width: 8),
                ],
                if (!fixedComputer) ...[
                  _FilterChip(
                    icon: Icons.computer_outlined,
                    label: _computer == 0 ? 'All computers' : fleet.computerName(_computer),
                    active: _computer != 0,
                    onTap: () => _chooseComputer(fleet),
                  ),
                  const SizedBox(width: 8),
                ],
                _FilterChip(
                  icon: Icons.schedule_rounded,
                  label: _period.label,
                  active: _period != Period.today,
                  onTap: _choosePeriod,
                ),
              ],
            ),
          ),
          Expanded(child: _body(fleet, t)),
        ],
      ),
    );
  }

  Widget _body(Fleet fleet, ThemeData t) {
    if (_loading && _kills.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null && _kills.isEmpty) {
      return EmptyState(
        icon: Icons.error_outline_rounded,
        title: 'Could not load the list',
        message: _error,
        action: FilledButton.tonal(onPressed: _load, child: const Text('Try again')),
      );
    }
    if (_kills.isEmpty) {
      return RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          children: [
            const SizedBox(height: 80),
            EmptyState(
              icon: Icons.check_circle_outline_rounded,
              title: 'Nothing was stopped',
              message: '${_period.label}: no program was closed here.',
            ),
          ],
        ),
      );
    }
    final now = DateTime.now();
    final items = <Widget>[];
    int? day;
    for (final k in _kills) {
      final d = dayKey(k.minuteUnix.toInt());
      if (d != day) {
        day = d;
        items.add(SectionTitle(formatDay(k.minuteUnix.toInt(), now)));
      }
      items.add(
        _KillTile(
          kill: k,
          computer: fleet.computerName(k.computerId),
          allowed: _allowed.contains('${k.computerId}|${k.name}'),
          onTap: () => _rowActions(k),
        ),
      );
    }
    if (_kills.length >= _limit) {
      items.add(
        Padding(
          padding: const EdgeInsets.all(16),
          child: Text('Only the newest $_limit rows are shown.', style: t.textTheme.bodySmall),
        ),
      );
    }
    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(padding: const EdgeInsets.only(bottom: 24), children: items),
    );
  }
}

class _KillTile extends StatelessWidget {
  const _KillTile({
    required this.kill,
    required this.computer,
    required this.allowed,
    required this.onTap,
  });

  final Kill kill;
  final String computer;
  final bool allowed;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final k = kill;
    return ListTile(
      onTap: onTap,
      leading: SizedBox(
        width: 48,
        child: Text(
          formatClock(k.minuteUnix.toInt()),
          style: t.textTheme.bodyMedium?.copyWith(
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ),
      minLeadingWidth: 48,
      title: Text(
        k.name,
        style: const TextStyle(fontWeight: FontWeight.w600),
        overflow: TextOverflow.ellipsis,
      ),
      subtitle: Text(
        '$computer · ${k.user.isEmpty ? '—' : k.user}${allowed ? ' · allowed' : ''}',
        overflow: TextOverflow.ellipsis,
      ),
      trailing: k.count > 1
          ? Tooltip(
              message: 'Starts closed (closes less than 3 s apart count once)',
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: t.colorScheme.errorContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '×${k.count}',
                  style: TextStyle(
                    color: t.colorScheme.onErrorContainer,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            )
          : null,
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.icon,
    required this.label,
    required this.active,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => FilterChip(
    avatar: Icon(icon, size: 18),
    label: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 160),
          child: Text(label, overflow: TextOverflow.ellipsis),
        ),
        const Icon(Icons.arrow_drop_down_rounded, size: 20),
      ],
    ),
    selected: active,
    showCheckmark: false,
    onSelected: (_) => onTap(),
  );
}
