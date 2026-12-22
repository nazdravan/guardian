import 'package:flutter/material.dart';

import '../api/client.dart';
import '../l10n/l10n.dart';
import '../logic/rules.dart';
import '../ui/common.dart';

/// Accounts (admins): role, rooms of a teacher, disable, reset password.
class UsersScreen extends StatefulWidget {
  const UsersScreen({super.key});

  @override
  State<UsersScreen> createState() => _UsersScreenState();
}

class _UsersScreenState extends State<UsersScreen> {
  List<User>? _users;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final session = context.session;
    try {
      final r = await session.call((a) => a.admin.listUsers(Empty(), options: GuardianApi.unary));
      final list = r.users.toList()
        ..sort((a, b) {
          if (a.active != b.active) return a.active ? -1 : 1;
          return a.login.compareTo(b.login);
        });
      if (!mounted) return;
      setState(() {
        _users = list;
        _error = null;
      });
    } catch (e) {
      if (mounted) setState(() => _error = describeError(e, api: session.api));
    }
  }

  Future<void> _create() async {
    final created = await showDialog<bool>(
      context: context,
      builder: (_) => const _NewUserDialog(),
    );
    if (created == true) _load();
  }

  @override
  Widget build(BuildContext context) {
    final fleet = context.fleet;
    final me = context.session.user?.id;
    final users = _users;
    final l = context.l;
    return Scaffold(
      appBar: AppBar(title: Text(l.users)),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _create,
        icon: const Icon(Icons.person_add_alt_1_rounded),
        label: Text(l.newUser),
      ),
      body: users == null
          ? (_error == null
                ? const Center(child: CircularProgressIndicator())
                : EmptyState(
                    icon: Icons.error_outline_rounded,
                    title: l.usersLoadFailed,
                    message: _error,
                    action: FilledButton.tonal(onPressed: _load, child: Text(l.tryAgain)),
                  ))
          : RefreshIndicator(
              onRefresh: _load,
              child: ListView(
                padding: const EdgeInsets.only(bottom: 96),
                children: [
                  for (final u in users)
                    ListTile(
                      enabled: true,
                      leading: CircleAvatar(
                        child: Icon(
                          u.role == Role.ROLE_ADMIN
                              ? Icons.admin_panel_settings_rounded
                              : Icons.school_rounded,
                        ),
                      ),
                      title: Text(
                        u.id == me ? l.you(u.login) : u.login,
                        style: u.active
                            ? null
                            : const TextStyle(decoration: TextDecoration.lineThrough),
                      ),
                      subtitle: Text(
                        [
                          u.role == Role.ROLE_ADMIN ? l.administrator : l.teacher,
                          if (!u.active) l.disabledMark,
                          if (u.role == Role.ROLE_TEACHER)
                            u.roomIds.isEmpty
                                ? l.noRoomsMark
                                : u.roomIds.map(fleet.roomName).join(', '),
                        ].join(' · '),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () async {
                        await Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => UserScreen(user: u)),
                        );
                        _load();
                      },
                    ),
                ],
              ),
            ),
    );
  }
}

class _NewUserDialog extends StatefulWidget {
  const _NewUserDialog();

  @override
  State<_NewUserDialog> createState() => _NewUserDialogState();
}

class _NewUserDialogState extends State<_NewUserDialog> {
  final _login = TextEditingController();
  final _password = TextEditingController();
  Role _role = Role.ROLE_TEACHER;
  String? _loginErr, _passErr;
  bool _busy = false;

  @override
  void dispose() {
    _login.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final l = context.l;
    setState(() {
      _loginErr = loginError(l, _login.text);
      _passErr = passwordError(l, _password.text);
    });
    if (_loginErr != null || _passErr != null) return;
    setState(() => _busy = true);
    final nav = Navigator.of(context);
    final ok = await run(context, () async {
      await context.session.call(
        (a) => a.admin.createUser(
          CreateUserRequest(login: _login.text.trim(), password: _password.text, role: _role),
          options: GuardianApi.unary,
        ),
      );
    }, done: l.userCreated(_login.text.trim()));
    if (!mounted) return;
    setState(() => _busy = false);
    if (ok) nav.pop(true);
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(context.l.newUser),
    content: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _login,
            autofocus: true,
            autocorrect: false,
            decoration: InputDecoration(
              labelText: context.l.login,
              errorText: _loginErr,
              errorMaxLines: 2,
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _password,
            obscureText: true,
            decoration: InputDecoration(
              labelText: context.l.password,
              errorText: _passErr,
              helperText: context.l.atLeastChars(8),
            ),
          ),
          const SizedBox(height: 16),
          SegmentedButton<Role>(
            segments: [
              ButtonSegment(value: Role.ROLE_TEACHER, label: Text(context.l.teacher)),
              ButtonSegment(value: Role.ROLE_ADMIN, label: Text(context.l.admin)),
            ],
            selected: {_role},
            onSelectionChanged: (s) => setState(() => _role = s.first),
          ),
        ],
      ),
    ),
    actions: [
      TextButton(
        onPressed: _busy ? null : () => Navigator.pop(context),
        child: Text(context.l.cancel),
      ),
      FilledButton(onPressed: _busy ? null : _submit, child: Text(context.l.create)),
    ],
  );
}

/// One account.
class UserScreen extends StatefulWidget {
  const UserScreen({super.key, required this.user});

  final User user;

  @override
  State<UserScreen> createState() => _UserScreenState();
}

class _UserScreenState extends State<UserScreen> {
  late User _u = widget.user;
  bool _busy = false;

  Future<void> _update(UpdateUserRequest req, String done) async {
    setState(() => _busy = true);
    await run(context, () async {
      final u = await context.session.call(
        (a) => a.admin.updateUser(req, options: GuardianApi.unary),
      );
      if (mounted) setState(() => _u = u);
    }, done: done);
    if (mounted) setState(() => _busy = false);
  }

  Future<void> _setRooms(Set<Int64> rooms) async {
    setState(() => _busy = true);
    await run(context, () async {
      final u = await context.session.call(
        (a) => a.admin.setUserRooms(
          SetUserRoomsRequest(userId: _u.id, roomIds: rooms),
          options: GuardianApi.unary,
        ),
      );
      if (mounted) setState(() => _u = u);
    });
    if (mounted) setState(() => _busy = false);
  }

  Future<void> _toggleActive() async {
    final l = context.l;
    if (_u.active) {
      final ok = await confirm(
        context,
        title: l.disableTitle(_u.login),
        message: l.disableMessage,
        yes: l.disable,
        danger: true,
      );
      if (!ok) return;
    }
    await _update(
      UpdateUserRequest(id: _u.id, active: !_u.active),
      _u.active ? l.disabled : l.enabled,
    );
  }

  Future<void> _resetPassword() async {
    final l = context.l;
    final p = await promptText(
      context,
      title: l.newPasswordFor(_u.login),
      label: l.newPassword,
      ok: l.setPassword,
      obscure: true,
      validate: (v) => passwordError(l, v),
    );
    if (p == null || !mounted) return;
    await _update(UpdateUserRequest(id: _u.id, newPassword: p), l.passwordChanged);
  }

  @override
  Widget build(BuildContext context) {
    final fleet = context.fleet;
    final t = Theme.of(context);
    final me = context.session.user?.id == _u.id;
    final rooms = fleet.roomList;
    final l = context.l;
    return Scaffold(
      appBar: AppBar(title: Text(_u.login)),
      body: AbsorbPointer(
        absorbing: _busy,
        child: ListView(
          padding: const EdgeInsets.only(bottom: 24),
          children: [
            if (_busy) const LinearProgressIndicator(minHeight: 2),
            SectionTitle(l.role),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: SegmentedButton<Role>(
                segments: [
                  ButtonSegment(
                    value: Role.ROLE_TEACHER,
                    icon: const Icon(Icons.school_rounded),
                    label: Text(l.teacher),
                  ),
                  ButtonSegment(
                    value: Role.ROLE_ADMIN,
                    icon: const Icon(Icons.admin_panel_settings_rounded),
                    label: Text(l.administrator),
                  ),
                ],
                selected: {_u.role},
                onSelectionChanged: (s) =>
                    _update(UpdateUserRequest(id: _u.id, role: s.first), l.roleChanged),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: Text(
                _u.role == Role.ROLE_ADMIN ? l.adminHelp : l.teacherHelp,
                style: t.textTheme.bodySmall,
              ),
            ),
            if (_u.role == Role.ROLE_TEACHER) ...[
              SectionTitle(l.navRooms),
              if (rooms.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Text(l.noRoomsYetDot),
                )
              else
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final r in rooms)
                        FilterChip(
                          label: Text(r.name),
                          selected: _u.roomIds.contains(r.id),
                          onSelected: (on) {
                            final next = {..._u.roomIds};
                            on ? next.add(r.id) : next.remove(r.id);
                            _setRooms(next);
                          },
                        ),
                    ],
                  ),
                ),
            ],
            SectionTitle(l.account),
            SwitchListTile(
              secondary: const Icon(Icons.person_rounded),
              title: Text(l.canSignIn),
              subtitle: Text(_u.active ? l.active : l.disabled),
              value: _u.active,
              onChanged: me && _u.active ? null : (_) => _toggleActive(),
            ),
            ListTile(
              leading: const Icon(Icons.password_rounded),
              title: Text(l.resetPassword),
              subtitle: Text(me ? l.resetPasswordSelf : l.resetPasswordHelp),
              enabled: !me,
              onTap: _resetPassword,
            ),
          ],
        ),
      ),
    );
  }
}
