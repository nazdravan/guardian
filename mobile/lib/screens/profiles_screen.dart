import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../api/client.dart';
import '../state/fleet.dart';
import '../ui/app_list_editor.dart';
import '../ui/common.dart';

/// Profiles (admins): what each one does and who uses it.
class ProfilesScreen extends StatefulWidget {
  const ProfilesScreen({super.key});

  @override
  State<ProfilesScreen> createState() => _ProfilesScreenState();
}

class _ProfilesScreenState extends State<ProfilesScreen> {
  Int64 _default = Int64.ZERO;
  String? _error;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  Future<void> _reload() async {
    final fleet = context.fleet;
    final session = context.session;
    try {
      await fleet.reloadProfiles();
      final s = await session.call((a) => a.admin.getSettings(Empty(), options: GuardianApi.unary));
      if (mounted) setState(() => _default = s.defaultProfileId);
    } catch (e) {
      if (mounted) setState(() => _error = describeError(e, api: session.api));
    }
  }

  List<String> _uses(Fleet fleet, Profile p) {
    final out = <String>[
      if (p.id == _default) 'school default',
      ...fleet.roomList.where((r) => r.activeProfileId == p.id).map((r) => r.name),
    ];
    final ex = fleet.computers.values.where((c) => c.exceptionProfileId == p.id).length;
    if (ex > 0) out.add(ex == 1 ? '1 exception' : '$ex exceptions');
    return out;
  }

  Future<void> _open(Profile? p) async {
    await Navigator.push(context, MaterialPageRoute(builder: (_) => ProfileEditScreen(profile: p)));
    if (mounted) _reload();
  }

  @override
  Widget build(BuildContext context) {
    final fleet = context.fleet;
    return Scaffold(
      appBar: AppBar(title: const Text('Profiles')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _open(null),
        icon: const Icon(Icons.add_rounded),
        label: const Text('New profile'),
      ),
      body: ListenableBuilder(
        listenable: fleet,
        builder: (context, _) {
          final list = fleet.profileList;
          return RefreshIndicator(
            onRefresh: _reload,
            child: ListView(
              padding: const EdgeInsets.only(bottom: 96),
              children: [
                if (_error != null)
                  Banner2(
                    icon: Icons.error_outline_rounded,
                    text: _error!,
                    color: Theme.of(context).colorScheme.error,
                  ),
                for (final p in list)
                  ListTile(
                    leading: CircleAvatar(
                      backgroundColor: modeColor(context, p.mode).withValues(alpha: 0.15),
                      child: Icon(modeIcon(p.mode), color: modeColor(context, p.mode)),
                    ),
                    title: Text(p.name),
                    subtitle: Text(
                      (p.mode == Mode.MODE_FREE
                              ? modeLabel(p.mode)
                              : '${modeShort(p.mode)} · ${programs(p.apps.length)}') +
                          (_uses(fleet, p).isEmpty
                              ? '\nNot used'
                              : '\nUsed by ${_uses(fleet, p).join(', ')}'),
                    ),
                    isThreeLine: true,
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => _open(p),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// Creates or edits one profile.
class ProfileEditScreen extends StatefulWidget {
  const ProfileEditScreen({super.key, this.profile});

  final Profile? profile;

  @override
  State<ProfileEditScreen> createState() => _ProfileEditScreenState();
}

class _ProfileEditScreenState extends State<ProfileEditScreen> {
  late final _name = TextEditingController(text: widget.profile?.name ?? '');
  late Mode _mode = widget.profile?.mode ?? Mode.MODE_BLACKLIST;
  late List<String> _apps = List.of(widget.profile?.apps ?? const <String>[])..sort();
  bool _busy = false;
  String? _nameError;

  bool get _isNew => widget.profile == null;

  bool get _dirty {
    final p = widget.profile;
    if (p == null) return _name.text.trim().isNotEmpty || _apps.isNotEmpty;
    return _name.text.trim() != p.name ||
        _mode != p.mode ||
        !listEquals(_apps, List.of(p.apps)..sort());
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final name = _name.text.trim();
    if (name.isEmpty || name.length > 64) {
      setState(() => _nameError = name.isEmpty ? 'Type a name' : 'At most 64 characters');
      return;
    }
    final fleet = context.fleet;
    final session = context.session;
    final nav = Navigator.of(context);
    setState(() => _busy = true);
    final msg = Profile(id: widget.profile?.id ?? Int64.ZERO, name: name, mode: _mode, apps: _apps);
    final ok = await run(context, () async {
      final saved = await session.call(
        (a) => _isNew
            ? a.admin.createProfile(msg, options: GuardianApi.unary)
            : a.admin.updateProfile(msg, options: GuardianApi.unary),
      );
      fleet.putProfile(saved);
    }, done: _isNew ? 'Profile $name created' : 'Saved; computers using it get it now');
    if (!mounted) return;
    setState(() => _busy = false);
    if (ok) nav.pop();
  }

  Future<void> _delete() async {
    final p = widget.profile!;
    final ok = await confirm(
      context,
      title: 'Delete ${p.name}?',
      message: 'A profile used by a room, a computer or as the school default cannot be deleted.',
      yes: 'Delete',
      danger: true,
    );
    if (!ok || !mounted) return;
    final session = context.session;
    final fleet = context.fleet;
    final nav = Navigator.of(context);
    final done = await run(context, () async {
      await session.call(
        (a) => a.admin.deleteProfile(IdRequest(id: p.id), options: GuardianApi.unary),
      );
      fleet.profiles.remove(p.id);
    }, done: '${p.name} deleted');
    if (done) nav.pop();
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return PopScope(
      canPop: !_dirty || _busy,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final nav = Navigator.of(context);
        final leave = await confirm(
          context,
          title: 'Discard changes?',
          message: 'The profile was not saved.',
          yes: 'Discard',
          danger: true,
        );
        if (leave) nav.pop();
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(_isNew ? 'New profile' : widget.profile!.name),
          actions: [
            if (!_isNew)
              IconButton(
                tooltip: 'Delete',
                icon: const Icon(Icons.delete_outline_rounded),
                onPressed: _busy ? null : _delete,
              ),
          ],
        ),
        bottomNavigationBar: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: FilledButton(
              onPressed: _busy || !_dirty ? null : _save,
              style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(48)),
              child: Text(_isNew ? 'Create' : 'Save'),
            ),
          ),
        ),
        body: ListView(
          padding: const EdgeInsets.only(bottom: 24),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              child: TextField(
                controller: _name,
                enabled: !_busy,
                decoration: InputDecoration(labelText: 'Name', errorText: _nameError),
                onChanged: (_) => setState(() => _nameError = null),
              ),
            ),
            const SectionTitle('What it does'),
            RadioGroup<Mode>(
              groupValue: _mode,
              onChanged: (v) {
                if (!_busy && v != null) setState(() => _mode = v);
              },
              child: Column(
                children: [
                  for (final m in const [Mode.MODE_BLACKLIST, Mode.MODE_WHITELIST, Mode.MODE_FREE])
                    RadioListTile<Mode>(
                      value: m,
                      enabled: !_busy,
                      secondary: Icon(modeIcon(m), color: modeColor(context, m)),
                      title: Text(modeLabel(m)),
                      subtitle: Text(switch (m) {
                        Mode.MODE_BLACKLIST => 'Everything runs except the programs below.',
                        Mode.MODE_WHITELIST => 'Only the programs below (and the system) run.',
                        _ => 'Nothing is stopped.',
                      }),
                    ),
                ],
              ),
            ),
            if (_mode != Mode.MODE_FREE) ...[
              const SectionTitle('Programs'),
              AppListEditor(
                apps: _apps,
                enabled: !_busy,
                emptyText: _mode == Mode.MODE_WHITELIST
                    ? 'Empty: only system programs will run.'
                    : 'Empty: nothing is blocked yet.',
                onChanged: (v) => setState(() => _apps = v),
              ),
            ] else if (_apps.isNotEmpty)
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  'The ${_apps.length} listed programs are kept but not used while the profile is free.',
                  style: t.textTheme.bodySmall,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
