import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../api/client.dart';
import '../l10n/l10n.dart';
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

  List<String> _uses(AppLocalizations l, Fleet fleet, Profile p) {
    final out = <String>[
      if (p.id == _default) l.schoolDefault,
      ...fleet.roomList.where((r) => r.activeProfileId == p.id).map((r) => r.name),
    ];
    final ex = fleet.computers.values.where((c) => c.exceptionProfileId == p.id).length;
    if (ex > 0) out.add(l.exceptionCount(ex));
    return out;
  }

  Future<void> _open(Profile? p) async {
    await Navigator.push(context, MaterialPageRoute(builder: (_) => ProfileEditScreen(profile: p)));
    if (mounted) _reload();
  }

  @override
  Widget build(BuildContext context) {
    final fleet = context.fleet;
    final l = context.l;
    return Scaffold(
      appBar: AppBar(title: Text(l.profiles)),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _open(null),
        icon: const Icon(Icons.add_rounded),
        label: Text(l.newProfile),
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
                      '${p.mode == Mode.MODE_FREE ? modeLabel(l, p.mode) : '${modeShort(l, p.mode)} · ${programs(l, p.apps.length)}'}'
                      '\n${_uses(l, fleet, p).isEmpty ? l.notUsed : l.usedBy(_uses(l, fleet, p).join(', '))}',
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
    final l = context.l;
    if (name.isEmpty || name.length > 64) {
      setState(() => _nameError = name.isEmpty ? l.typeName : l.atMostChars(64));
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
    }, done: _isNew ? l.profileCreated(name) : l.profileSaved);
    if (!mounted) return;
    setState(() => _busy = false);
    if (ok) nav.pop();
  }

  Future<void> _delete() async {
    final p = widget.profile!;
    final l = context.l;
    final ok = await confirm(
      context,
      title: l.deleteNamed(p.name),
      message: l.deleteProfileMessage,
      yes: l.delete,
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
    }, done: l.deletedNamed(p.name));
    if (done) nav.pop();
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final l = context.l;
    return PopScope(
      canPop: !_dirty || _busy,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final nav = Navigator.of(context);
        final leave = await confirm(
          context,
          title: l.discardTitle,
          message: l.discardProfile,
          yes: l.discard,
          danger: true,
        );
        if (leave) nav.pop();
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(_isNew ? l.newProfile : widget.profile!.name),
          actions: [
            if (!_isNew)
              IconButton(
                tooltip: l.delete,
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
              child: Text(_isNew ? l.create : l.save),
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
                decoration: InputDecoration(labelText: l.name, errorText: _nameError),
                onChanged: (_) => setState(() => _nameError = null),
              ),
            ),
            SectionTitle(l.whatItDoes),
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
                      title: Text(modeLabel(l, m)),
                      subtitle: Text(switch (m) {
                        Mode.MODE_BLACKLIST => l.modeBlacklistHelp,
                        Mode.MODE_WHITELIST => l.modeWhitelistHelp,
                        _ => l.modeFreeHelp,
                      }),
                    ),
                ],
              ),
            ),
            if (_mode != Mode.MODE_FREE) ...[
              SectionTitle(l.programsTitle),
              AppListEditor(
                apps: _apps,
                enabled: !_busy,
                emptyText: _mode == Mode.MODE_WHITELIST ? l.emptyWhitelist : l.emptyBlacklist,
                onChanged: (v) => setState(() => _apps = v),
              ),
            ] else if (_apps.isNotEmpty)
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(l.keptWhileFree(_apps.length), style: t.textTheme.bodySmall),
              ),
          ],
        ),
      ),
    );
  }
}
