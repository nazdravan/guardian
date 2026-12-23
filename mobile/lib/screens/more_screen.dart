import 'dart:async';

import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../api/client.dart';
import '../l10n/l10n.dart';
import '../logic/rules.dart';
import '../logic/time.dart';
import '../ui/common.dart';
import '../ui/language.dart';
import 'enroll_screen.dart';
import 'profiles_screen.dart';
import 'users_screen.dart';

/// The app's version, asked once (rebuilds, e.g. a language change, reuse it);
/// empty when the platform cannot tell.
final Future<String> _appVersion = PackageInfo.fromPlatform().then(
  (i) => i.version,
  onError: (Object _) => '',
);

/// Account, administration and the connection.
class MoreScreen extends StatelessWidget {
  const MoreScreen({super.key});

  Future<void> _changePassword(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => const _ChangePasswordDialog(),
    );
    if (ok == true && context.mounted) {
      toast(context, context.l.passwordChangedOthers);
    }
  }

  Future<void> _logout(BuildContext context) async {
    final l = context.l;
    final ok = await confirm(
      context,
      title: l.signOutTitle,
      message: l.signOutMessage,
      yes: l.signOut,
    );
    if (ok && context.mounted) await context.session.logout();
  }

  Future<void> _changeServer(BuildContext context) async {
    final l = context.l;
    final ok = await confirm(
      context,
      title: l.changeServerTitle,
      message: l.changeServerMessage,
      yes: l.changeServer,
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
    final l = context.l;
    return Scaffold(
      appBar: AppBar(title: Text(l.navMore)),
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
                  '${admin ? l.administrator : l.teacher} · ${session.address?.url ?? ''}',
                ),
              ),
            ),
          ),
          if (admin) ...[
            SectionTitle(l.administration),
            ListTile(
              leading: const Icon(Icons.tune_rounded),
              title: Text(l.profiles),
              subtitle: Text(l.profilesHelp),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => _push(context, const ProfilesScreen()),
            ),
            ListTile(
              leading: const Icon(Icons.group_rounded),
              title: Text(l.users),
              subtitle: Text(l.usersHelp),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => _push(context, const UsersScreen()),
            ),
            ListTile(
              leading: const Icon(Icons.add_link_rounded),
              title: Text(l.addComputers),
              subtitle: Text(l.addComputersHelp),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => _push(context, const EnrollScreen()),
            ),
            ListTile(
              leading: const Icon(Icons.wifi_tethering_rounded),
              title: Text(l.consoles),
              subtitle: Text(l.consolesHelp),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => _push(context, const ConsolesScreen()),
            ),
            ListTile(
              leading: const Icon(Icons.settings_rounded),
              title: Text(l.serverSettings),
              subtitle: Text(l.serverSettingsHelp),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => _push(context, const ServerSettingsScreen()),
            ),
          ],
          SectionTitle(l.account),
          ListTile(
            leading: const Icon(Icons.password_rounded),
            title: Text(l.changePassword),
            onTap: () => _changePassword(context),
          ),
          ListTile(
            leading: const Icon(Icons.logout_rounded),
            title: Text(l.signOut),
            onTap: () => _logout(context),
          ),
          SectionTitle(l.app),
          ListTile(
            leading: const Icon(Icons.translate_rounded),
            title: Text(l.languageTitle),
            subtitle: Text(languageName(l, session.language)),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => pickLanguage(context),
          ),
          SectionTitle(l.connection),
          ListTile(
            leading: const Icon(Icons.dns_rounded),
            title: Text(l.serverAddress),
            subtitle: Text(session.address?.url ?? ''),
            trailing: IconButton(
              tooltip: l.copyServerAddress,
              icon: const Icon(Icons.copy_rounded, size: 20),
              onPressed: () => copyText(context, session.address?.url ?? ''),
            ),
          ),
          if (session.pin case final pin?)
            ListTile(
              leading: const Icon(Icons.verified_user_outlined),
              title: Text(l.certSha256),
              subtitle: Text(
                groupPin(pin),
                style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
              ),
              trailing: IconButton(
                tooltip: l.copyCertificate,
                icon: const Icon(Icons.copy_rounded, size: 20),
                onPressed: () => copyText(context, pin),
              ),
            )
          else
            ListTile(
              leading: const Icon(Icons.verified_user_outlined),
              title: Text(l.certTrustedByPhone),
            ),
          ListTile(
            leading: const Icon(Icons.swap_horiz_rounded),
            title: Text(l.changeServer),
            onTap: () => _changeServer(context),
          ),
          FutureBuilder(
            future: _appVersion,
            builder: (context, snap) => ListTile(
              leading: const Icon(Icons.info_outline_rounded),
              title: Text(l.aboutApp),
              subtitle: Text(snap.data?.isNotEmpty ?? false ? l.version(snap.data!) : ''),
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
    final l = context.l;
    var err = passwordError(l, _new.text);
    if (err == null && _new.text != _new2.text) err = l.newPasswordsDiffer;
    if (_old.text.isEmpty) err = l.typeCurrentPassword;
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
            ? l.currentPasswordWrong
            : describeError(e, api: session.api);
      });
    }
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(context.l.changePassword),
    content: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _old,
            obscureText: true,
            autofocus: true,
            decoration: InputDecoration(labelText: context.l.currentPassword),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _new,
            obscureText: true,
            decoration: InputDecoration(
              labelText: context.l.newPassword,
              helperText: context.l.atLeastChars(8),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _new2,
            obscureText: true,
            decoration: InputDecoration(labelText: context.l.newPasswordAgain),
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
        child: Text(context.l.cancel),
      ),
      FilledButton(onPressed: _busy ? null : _submit, child: Text(context.l.change)),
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
  Timer? _poll;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _poll?.cancel();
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
      _followServer();
    } catch (e) {
      if (mounted) setState(() => _error = describeError(e, api: session.api));
    }
  }

  Future<void> _save() async {
    final days = int.tryParse(_days.text.trim());
    if (days == null || days < 1 || days > 3650) {
      setState(() => _daysError = context.l.daysRange);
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
    }, done: context.l.saved);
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
    final l = context.l;
    await run(context, () async {
      final u = await context.session.call(
        (a) => a.admin.setAgentUpdate(
          SetAgentUpdateRequest(version: version),
          options: GuardianApi.unary,
        ),
      );
      if (mounted) setState(() => _update = u);
    }, done: version.isEmpty ? l.updatesStopped : l.updatingTo(version));
  }

  static const _updating = {
    ServerUpdateState.SERVER_UPDATE_REQUESTED,
    ServerUpdateState.SERVER_UPDATE_DOWNLOADING,
    ServerUpdateState.SERVER_UPDATE_STARTING,
  };

  /// While the server updates itself, asks how it goes every 3 s. It restarts
  /// meanwhile, so a failed question is only asked again.
  void _followServer() {
    _poll?.cancel();
    _poll = null;
    if (!mounted || !_updating.contains(_update?.server.state)) return;
    _poll = Timer(const Duration(seconds: 3), () async {
      final session = context.session;
      try {
        final u = await session.call(
          (a) => a.admin.getAgentUpdate(Empty(), options: GuardianApi.unary),
        );
        if (mounted) setState(() => _update = u);
      } catch (_) {}
      _followServer();
    });
  }

  Future<void> _updateServer(String version) async {
    final l = context.l;
    final ok = await confirm(
      context,
      title: '${l.updateServerTo(version)}?',
      message: l.updateServerMessage,
      yes: l.updateAction,
    );
    if (!ok || !mounted) return;
    await run(context, () async {
      final u = await context.session.call(
        (a) =>
            a.admin.updateServer(UpdateServerRequest(version: version), options: GuardianApi.unary),
      );
      if (mounted) setState(() => _update = u);
    });
    _followServer();
  }

  Widget _server(BuildContext context, AgentUpdateInfo u) {
    final t = Theme.of(context);
    final l = context.l;
    final s = u.server;
    final busy = _updating.contains(s.state);
    final newer = newerVersion(s.latest, s.version);
    final error = TextStyle(color: t.colorScheme.error);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l.serverCard, style: t.textTheme.titleMedium),
            const SizedBox(height: 8),
            if (s.version.isNotEmpty) Text(l.serverVersion(s.version)),
            if (newer)
              Text(l.serverAvailable(s.latest))
            else if (s.latest.isNotEmpty)
              Text(l.serverNewest),
            // An old result matters only until that version runs.
            switch (s.state) {
              ServerUpdateState.SERVER_UPDATE_REQUESTED => Text(l.serverUpdateRequested(s.target)),
              ServerUpdateState.SERVER_UPDATE_DOWNLOADING => Text(
                l.serverUpdateDownloading(s.target),
              ),
              ServerUpdateState.SERVER_UPDATE_STARTING => Text(l.serverUpdateStarting(s.target)),
              ServerUpdateState.SERVER_UPDATE_DONE when s.target == s.version => Text(
                l.serverUpdateDone(s.target),
              ),
              ServerUpdateState.SERVER_UPDATE_FAILED when newerVersion(s.target, s.version) => Text(
                l.serverUpdateFailed(s.target, s.error),
                style: error,
              ),
              ServerUpdateState.SERVER_UPDATE_ROLLED_BACK when newerVersion(s.target, s.version) =>
                Text(l.serverUpdateRolledBack(s.target, s.error), style: error),
              _ => const SizedBox.shrink(),
            },
            if (busy) ...[const SizedBox(height: 12), const LinearProgressIndicator()],
            if (!s.supported) ...[
              const SizedBox(height: 8),
              Text(l.serverManual),
              const SizedBox(height: 12),
              CopyBox(label: l.serverCommand, text: serverInstallCommand()),
            ] else if (newer && !busy) ...[
              const SizedBox(height: 12),
              FilledButton.icon(
                onPressed: () => _updateServer(s.latest),
                icon: const Icon(Icons.system_update_alt_rounded),
                label: Text(l.updateServerTo(s.latest)),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _updates(BuildContext context) {
    final t = Theme.of(context);
    final l = context.l;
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
            Text(l.agentUpdates, style: t.textTheme.titleMedium),
            const SizedBox(height: 8),
            if (versions.isNotEmpty)
              Text(
                l.agentsVersions(
                  versions.entries.map((e) => l.versionOn(e.key, e.value)).join(', '),
                ),
              ),
            if (u != null) ...[
              Text(u.latest.isEmpty ? l.newestReleaseNone : l.newestRelease(u.latest)),
              if (u.checkError.isNotEmpty)
                Text(u.checkError, style: TextStyle(color: t.colorScheme.error)),
              if (u.target.isNotEmpty) Text(l.agentsAskedToRun(u.target)),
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
                      label: Text(l.updateAllTo(u.latest)),
                    ),
                  OutlinedButton(onPressed: _checkUpdate, child: Text(l.checkNow)),
                  if (u.target.isNotEmpty)
                    OutlinedButton(onPressed: () => _setUpdate(''), child: Text(l.stopUpdating)),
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
    final l = context.l;
    return Scaffold(
      appBar: AppBar(title: Text(l.serverSettings)),
      body: s == null
          ? (_error == null
                ? const Center(child: CircularProgressIndicator())
                : EmptyState(
                    icon: Icons.error_outline_rounded,
                    title: l.settingsLoadFailed,
                    message: _error,
                    action: FilledButton.tonal(onPressed: _load, child: Text(l.tryAgain)),
                  ))
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                DropdownButtonFormField<Int64>(
                  initialValue: fleet.profiles.containsKey(_default) ? _default : null,
                  decoration: InputDecoration(
                    labelText: l.schoolDefaultProfile,
                    prefixIcon: const Icon(Icons.school_rounded),
                  ),
                  items: [
                    for (final p in fleet.profileList)
                      DropdownMenuItem(
                        value: p.id,
                        child: Text('${p.name} · ${modeShort(l, p.mode)}'),
                      ),
                  ],
                  onChanged: _busy ? null : (v) => setState(() => _default = v ?? _default),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 6, 12, 20),
                  child: Text(l.schoolDefaultHelp, style: t.textTheme.bodySmall),
                ),
                TextField(
                  controller: _days,
                  enabled: !_busy,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: l.keepHistory,
                    prefixIcon: const Icon(Icons.history_rounded),
                    helperText: l.keepHistoryHelp,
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
                  child: Text(l.save),
                ),
                const SizedBox(height: 24),
                if (_update case final u?) ...[_server(context, u), const SizedBox(height: 12)],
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
    final l = context.l;
    final ok = await confirm(
      context,
      title: l.revokeTitle(c.name),
      message: l.revokeConsoleMessage,
      yes: l.revoke,
      danger: true,
    );
    if (!ok || !mounted) return;
    final done = await run(context, () async {
      await context.session.call(
        (a) => a.admin.revokeConsole(IdRequest(id: c.id), options: GuardianApi.unary),
      );
    }, done: l.revoked(c.name));
    if (done) _load();
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final list = _list;
    final now = DateTime.now();
    final l = context.l;
    return Scaffold(
      appBar: AppBar(title: Text(l.consoles)),
      body: RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          padding: const EdgeInsets.only(bottom: 24),
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                l.consolesIntro,
                style: t.textTheme.bodyMedium?.copyWith(color: t.colorScheme.onSurfaceVariant),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: FilledButton.tonalIcon(
                onPressed: _newCode,
                icon: const Icon(Icons.vpn_key_rounded),
                label: Text(l.createConsoleCode),
              ),
            ),
            if (_code != null)
              Padding(
                padding: const EdgeInsets.all(16),
                child: CopyBox(
                  label: l.consoleCodeUntil(formatKillTime(l, _code!.expiresAtUnix.toInt(), now)),
                  text: _code!.code,
                ),
              ),
            SectionTitle(l.enrolled),
            if (_error != null)
              Banner2(icon: Icons.error_outline_rounded, text: _error!, color: t.colorScheme.error),
            if (list == null && _error == null)
              const Padding(
                padding: EdgeInsets.all(24),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (list != null && list.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(l.noConsoles),
              )
            else if (list != null)
              for (final c in list)
                ListTile(
                  leading: const Icon(Icons.desktop_windows_outlined),
                  title: Text(c.name.isEmpty ? l.consoleNumber('${c.id}') : c.name),
                  subtitle: Text(l.enrolledAgo(ago(l, c.createdAtUnix.toInt(), now))),
                  trailing: IconButton(
                    tooltip: l.revoke,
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
