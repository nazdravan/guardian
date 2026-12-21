import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../api/client.dart';
import '../logic/rules.dart';
import '../logic/time.dart';
import '../ui/common.dart';
import 'enroll_screen.dart';
import 'profiles_screen.dart';
import 'users_screen.dart';

/// Account, administration and the connection.
class MoreScreen extends StatelessWidget {
  const MoreScreen({super.key});

  Future<void> _changePassword(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => const _ChangePasswordDialog(),
    );
    if (ok == true && context.mounted) {
      toast(context, 'Password changed; your other sessions were signed out');
    }
  }

  Future<void> _logout(BuildContext context) async {
    final ok = await confirm(
      context,
      title: 'Sign out?',
      message: 'You will need your password to sign in again.',
      yes: 'Sign out',
    );
    if (ok && context.mounted) await context.session.logout();
  }

  Future<void> _changeServer(BuildContext context) async {
    final ok = await confirm(
      context,
      title: 'Change server?',
      message: 'You are signed out of this server.',
      yes: 'Change server',
    );
    if (!ok || !context.mounted) return;
    final s = context.session;
    await s.logout();
    await s.changeServer();
  }

  void _push(BuildContext context, Widget w) =>
      Navigator.push(context, MaterialPageRoute(builder: (_) => w));

  @override
  Widget build(BuildContext context) {
    final session = context.session;
    final t = Theme.of(context);
    final u = session.user;
    final admin = session.isAdmin;
    return Scaffold(
      appBar: AppBar(title: const Text('More')),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Card(
              child: ListTile(
                contentPadding: const EdgeInsets.all(16),
                leading: CircleAvatar(
                  radius: 24,
                  backgroundColor: t.colorScheme.primaryContainer,
                  child: Text(
                    (u?.login.isNotEmpty ?? false) ? u!.login[0].toUpperCase() : '?',
                    style: TextStyle(fontSize: 20, color: t.colorScheme.onPrimaryContainer),
                  ),
                ),
                title: Text(u?.login ?? '', style: t.textTheme.titleMedium),
                subtitle: Text(
                  '${admin ? 'Administrator' : 'Teacher'} · ${session.address?.url ?? ''}',
                ),
              ),
            ),
          ),
          if (admin) ...[
            const SectionTitle('Administration'),
            ListTile(
              leading: const Icon(Icons.tune_rounded),
              title: const Text('Profiles'),
              subtitle: const Text('What each profile blocks or allows'),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => _push(context, const ProfilesScreen()),
            ),
            ListTile(
              leading: const Icon(Icons.group_rounded),
              title: const Text('Users'),
              subtitle: const Text('Teachers, administrators and their rooms'),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => _push(context, const UsersScreen()),
            ),
            ListTile(
              leading: const Icon(Icons.add_link_rounded),
              title: const Text('Add computers'),
              subtitle: const Text('Enrollment codes and install commands'),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => _push(context, const EnrollScreen()),
            ),
            ListTile(
              leading: const Icon(Icons.wifi_tethering_rounded),
              title: const Text('Consoles'),
              subtitle: const Text('Consoles allowed to work without the server'),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => _push(context, const ConsolesScreen()),
            ),
            ListTile(
              leading: const Icon(Icons.settings_rounded),
              title: const Text('Server settings'),
              subtitle: const Text('School default profile, history kept, agent updates'),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => _push(context, const ServerSettingsScreen()),
            ),
          ],
          const SectionTitle('Account'),
          ListTile(
            leading: const Icon(Icons.password_rounded),
            title: const Text('Change password'),
            onTap: () => _changePassword(context),
          ),
          ListTile(
            leading: const Icon(Icons.logout_rounded),
            title: const Text('Sign out'),
            onTap: () => _logout(context),
          ),
          const SectionTitle('Connection'),
          ListTile(
            leading: const Icon(Icons.dns_rounded),
            title: Text(session.address?.url ?? ''),
            subtitle: Text(
              session.pin == null
                  ? 'Certificate trusted by the phone'
                  : 'Certificate SHA-256\n${groupPin(session.pin!)}',
              style: session.pin == null
                  ? null
                  : const TextStyle(fontFamily: 'monospace', fontSize: 12),
            ),
            isThreeLine: session.pin != null,
          ),
          ListTile(
            leading: const Icon(Icons.swap_horiz_rounded),
            title: const Text('Change server'),
            onTap: () => _changeServer(context),
          ),
          FutureBuilder(
            future: PackageInfo.fromPlatform(),
            builder: (context, snap) => ListTile(
              leading: const Icon(Icons.info_outline_rounded),
              title: const Text('Guardian for Android'),
              subtitle: Text(snap.hasData ? 'Version ${snap.data!.version}' : ''),
            ),
          ),
        ],
      ),
    );
  }
}

class _ChangePasswordDialog extends StatefulWidget {
  const _ChangePasswordDialog();

  @override
  State<_ChangePasswordDialog> createState() => _ChangePasswordDialogState();
}

class _ChangePasswordDialogState extends State<_ChangePasswordDialog> {
  final _old = TextEditingController();
  final _new = TextEditingController();
  final _new2 = TextEditingController();
  String? _error;
  bool _busy = false;

  @override
  void dispose() {
    _old.dispose();
    _new.dispose();
    _new2.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    var err = passwordError(_new.text);
    if (err == null && _new.text != _new2.text) err = 'The new passwords are not the same.';
    if (_old.text.isEmpty) err = 'Type your current password.';
    if (err != null) {
      setState(() => _error = err);
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    final session = context.session;
    try {
      await session.changePassword(_old.text, _new.text);
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = e is GrpcError && e.code == StatusCode.permissionDenied
            ? 'The current password is wrong.'
            : describeError(e, api: session.api);
      });
    }
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Change password'),
    content: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _old,
            obscureText: true,
            autofocus: true,
            decoration: const InputDecoration(labelText: 'Current password'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _new,
            obscureText: true,
            decoration: const InputDecoration(
              labelText: 'New password',
              helperText: 'At least 8 characters',
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _new2,
            obscureText: true,
            decoration: const InputDecoration(labelText: 'New password again'),
            onSubmitted: (_) => _submit(),
          ),
          if (_error != null) ...[
            const SizedBox(height: 12),
            Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
          ],
        ],
      ),
    ),
    actions: [
      TextButton(
        onPressed: _busy ? null : () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
      FilledButton(onPressed: _busy ? null : _submit, child: const Text('Change')),
    ],
  );
}

/// School default profile and how long history is kept (admins).
class ServerSettingsScreen extends StatefulWidget {
  const ServerSettingsScreen({super.key});

  @override
  State<ServerSettingsScreen> createState() => _ServerSettingsScreenState();
}

class _ServerSettingsScreenState extends State<ServerSettingsScreen> {
  Settings? _s;
  AgentUpdateInfo? _update;
  Int64 _default = Int64.ZERO;
  final _days = TextEditingController();
  String? _error;
  String? _daysError;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _days.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final session = context.session;
    final fleet = context.fleet;
    try {
      await fleet.reloadProfiles();
      final s = await session.call((a) => a.admin.getSettings(Empty(), options: GuardianApi.unary));
      final u = await session.call(
        (a) => a.admin.getAgentUpdate(Empty(), options: GuardianApi.unary),
      );
      if (!mounted) return;
      setState(() {
        _s = s;
        _update = u;
        _default = s.defaultProfileId;
        _days.text = '${s.retentionDays}';
        _error = null;
      });
    } catch (e) {
      if (mounted) setState(() => _error = describeError(e, api: session.api));
    }
  }

  Future<void> _save() async {
    final days = int.tryParse(_days.text.trim());
    if (days == null || days < 1 || days > 3650) {
      setState(() => _daysError = '1–3650 days');
      return;
    }
    setState(() => _busy = true);
    await run(context, () async {
      final s = await context.session.call(
        (a) => a.admin.updateSettings(
          Settings(defaultProfileId: _default, retentionDays: days),
          options: GuardianApi.unary,
        ),
      );
      if (mounted) setState(() => _s = s);
    }, done: 'Saved');
    if (mounted) setState(() => _busy = false);
  }

  Future<void> _checkUpdate() async {
    await run(context, () async {
      final u = await context.session.call(
        (a) => a.admin.checkAgentUpdate(Empty(), options: GuardianApi.unary),
      );
      if (mounted) setState(() => _update = u);
      if (u.checkError.isNotEmpty) throw Exception(u.checkError);
    });
  }

  Future<void> _setUpdate(String version) async {
    await run(
      context,
      () async {
        final u = await context.session.call(
          (a) => a.admin.setAgentUpdate(
            SetAgentUpdateRequest(version: version),
            options: GuardianApi.unary,
          ),
        );
        if (mounted) setState(() => _update = u);
      },
      done: version.isEmpty
          ? 'Agents are no longer asked to update'
          : 'Agents are updating to $version',
    );
  }

  Widget _updates(BuildContext context) {
    final t = Theme.of(context);
    final u = _update;
    final pcs = context.fleet.computers.values.toList();
    final versions = <String, int>{};
    for (final c in pcs) {
      final v = c.agentVersion.isEmpty ? '?' : c.agentVersion;
      versions[v] = (versions[v] ?? 0) + 1;
    }
    final failed = pcs.where((c) => c.updateError.isNotEmpty).toList();
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Agent updates', style: t.textTheme.titleMedium),
            const SizedBox(height: 8),
            if (versions.isNotEmpty)
              Text('Agents: ${versions.entries.map((e) => '${e.key} on ${e.value}').join(', ')}'),
            if (u != null) ...[
              Text(
                u.latest.isEmpty
                    ? 'Newest release on GitHub: none with signed agent files yet'
                    : 'Newest release on GitHub: ${u.latest}',
              ),
              if (u.checkError.isNotEmpty)
                Text(u.checkError, style: TextStyle(color: t.colorScheme.error)),
              if (u.target.isNotEmpty)
                Text(
                  'Agents are asked to run ${u.target}: online ones update now, the others when they connect.',
                ),
              for (final c in failed)
                Text(
                  '${c.name.isEmpty ? c.hostname : c.name}: ${c.updateError}',
                  style: TextStyle(color: t.colorScheme.error),
                ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  if (u.latest.isNotEmpty && u.latest != u.target)
                    FilledButton.icon(
                      onPressed: () => _setUpdate(u.latest),
                      icon: const Icon(Icons.system_update_alt_rounded),
                      label: Text('Update all agents to ${u.latest}'),
                    ),
                  OutlinedButton(onPressed: _checkUpdate, child: const Text('Check now')),
                  if (u.target.isNotEmpty)
                    OutlinedButton(
                      onPressed: () => _setUpdate(''),
                      child: const Text('Stop updating'),
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final fleet = context.fleet;
    final t = Theme.of(context);
    final s = _s;
    return Scaffold(
      appBar: AppBar(title: const Text('Server settings')),
      body: s == null
          ? (_error == null
                ? const Center(child: CircularProgressIndicator())
                : EmptyState(
                    icon: Icons.error_outline_rounded,
                    title: 'Could not load the settings',
                    message: _error,
                    action: FilledButton.tonal(onPressed: _load, child: const Text('Try again')),
                  ))
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                DropdownButtonFormField<Int64>(
                  initialValue: fleet.profiles.containsKey(_default) ? _default : null,
                  decoration: const InputDecoration(
                    labelText: 'School default profile',
                    prefixIcon: Icon(Icons.school_rounded),
                  ),
                  items: [
                    for (final p in fleet.profileList)
                      DropdownMenuItem(
                        value: p.id,
                        child: Text('${p.name} · ${modeShort(p.mode)}'),
                      ),
                  ],
                  onChanged: _busy ? null : (v) => setState(() => _default = v ?? _default),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 6, 12, 20),
                  child: Text(
                    'For computers without a room and rooms without a profile.',
                    style: t.textTheme.bodySmall,
                  ),
                ),
                TextField(
                  controller: _days,
                  enabled: !_busy,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: 'Keep history (days)',
                    prefixIcon: const Icon(Icons.history_rounded),
                    helperText:
                        'Stopped programs, commands and the audit log older than this are deleted',
                    helperMaxLines: 2,
                    errorText: _daysError,
                  ),
                  onChanged: (_) => setState(() => _daysError = null),
                ),
                const SizedBox(height: 24),
                FilledButton(
                  onPressed:
                      _busy ||
                          (_default == s.defaultProfileId &&
                              _days.text.trim() == '${s.retentionDays}')
                      ? null
                      : _save,
                  style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(48)),
                  child: const Text('Save'),
                ),
                const SizedBox(height: 24),
                _updates(context),
              ],
            ),
    );
  }
}

/// Consoles enrolled for local fallback mode (admins).
class ConsolesScreen extends StatefulWidget {
  const ConsolesScreen({super.key});

  @override
  State<ConsolesScreen> createState() => _ConsolesScreenState();
}

class _ConsolesScreenState extends State<ConsolesScreen> {
  List<Console>? _list;
  String? _error;
  EnrollCode? _code;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final session = context.session;
    try {
      final r = await session.call(
        (a) => a.admin.listConsoles(Empty(), options: GuardianApi.unary),
      );
      if (!mounted) return;
      setState(() {
        _list = r.consoles.toList()
          ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
        _error = null;
      });
    } catch (e) {
      if (mounted) setState(() => _error = describeError(e, api: session.api));
    }
  }

  Future<void> _newCode() async {
    await run(context, () async {
      final c = await context.session.call(
        (a) => a.admin.createEnrollCode(
          CreateEnrollCodeRequest(kind: EnrollCodeKind.ENROLL_CONSOLE, maxUses: 1, ttlSeconds: 900),
          options: GuardianApi.unary,
        ),
      );
      if (mounted) setState(() => _code = c);
    });
  }

  Future<void> _revoke(Console c) async {
    final ok = await confirm(
      context,
      title: 'Revoke ${c.name}?',
      message: 'This console can no longer switch rooms while the server is down.',
      yes: 'Revoke',
      danger: true,
    );
    if (!ok || !mounted) return;
    final done = await run(context, () async {
      await context.session.call(
        (a) => a.admin.revokeConsole(IdRequest(id: c.id), options: GuardianApi.unary),
      );
    }, done: '${c.name} revoked');
    if (done) _load();
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final list = _list;
    final now = DateTime.now();
    return Scaffold(
      appBar: AppBar(title: const Text('Consoles')),
      body: RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          padding: const EdgeInsets.only(bottom: 24),
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                'An enrolled Guardian console can still switch room profiles over '
                'the school network while the server is down (local fallback '
                'mode). Enroll one from the console\'s "Local fallback…" window '
                'with a console code.',
                style: t.textTheme.bodyMedium?.copyWith(color: t.colorScheme.onSurfaceVariant),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: FilledButton.tonalIcon(
                onPressed: _newCode,
                icon: const Icon(Icons.vpn_key_rounded),
                label: const Text('Create console code'),
              ),
            ),
            if (_code != null)
              Padding(
                padding: const EdgeInsets.all(16),
                child: CopyBox(
                  label:
                      'Console code · until ${formatKillTime(_code!.expiresAtUnix.toInt(), now)}',
                  text: _code!.code,
                ),
              ),
            const SectionTitle('Enrolled'),
            if (_error != null)
              Banner2(icon: Icons.error_outline_rounded, text: _error!, color: t.colorScheme.error),
            if (list == null && _error == null)
              const Padding(
                padding: EdgeInsets.all(24),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (list != null && list.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: Text('No console is enrolled.'),
              )
            else if (list != null)
              for (final c in list)
                ListTile(
                  leading: const Icon(Icons.desktop_windows_outlined),
                  title: Text(c.name.isEmpty ? 'Console #${c.id}' : c.name),
                  subtitle: Text('Enrolled ${ago(c.createdAtUnix.toInt(), now)}'),
                  trailing: IconButton(
                    tooltip: 'Revoke',
                    icon: const Icon(Icons.delete_outline_rounded),
                    onPressed: () => _revoke(c),
                  ),
                ),
          ],
        ),
      ),
    );
  }
}
