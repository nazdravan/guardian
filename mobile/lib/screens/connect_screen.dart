import 'package:flutter/material.dart';

import '../api/client.dart';
import '../api/tls.dart';
import '../l10n/l10n.dart';
import '../logic/rules.dart';
import '../state/session.dart';
import '../ui/common.dart';
import '../ui/language.dart';

/// Choosing the server (and trusting its certificate), then signing in.
class ConnectScreen extends StatelessWidget {
  const ConnectScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.session;
    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            // Listens itself: home builds a const ConnectScreen for both the
            // server and the login phase, so a phase change alone would not
            // rebuild this screen.
            Center(
              child: ListenableBuilder(listenable: s, builder: (context, _) => _body(s)),
            ),
            // Before sign-in More is out of reach: the language is chosen here.
            const Positioned(top: 4, right: 4, child: LanguageButton()),
          ],
        ),
      ),
    );
  }

  Widget _body(Session s) => Center(
    child: SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const _Header(),
            const SizedBox(height: 32),
            if (s.phase == Phase.server) const _ServerForm() else const _LoginForm(),
          ],
        ),
      ),
    ),
  );
}

class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return Column(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: Image.asset('assets/icon/ic_launcher.webp', width: 80, height: 80),
        ),
        const SizedBox(height: 16),
        Text(
          context.l.appTitle,
          style: t.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 4),
        Text(
          context.l.connectTagline,
          style: t.textTheme.bodyMedium?.copyWith(color: t.colorScheme.onSurfaceVariant),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

class _ServerForm extends StatefulWidget {
  const _ServerForm();

  @override
  State<_ServerForm> createState() => _ServerFormState();
}

class _ServerFormState extends State<_ServerForm> {
  late final _address = TextEditingController(text: context.session.address?.url ?? '');
  late final _pin = TextEditingController(text: context.session.pin ?? '');
  bool _busy = false;
  bool _showPin = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _showPin = _pin.text.isNotEmpty;
  }

  @override
  void dispose() {
    _address.dispose();
    _pin.dispose();
    super.dispose();
  }

  Future<void> _continue() async {
    final a = ServerAddress.parse(_address.text);
    if (a == null) {
      setState(
        () => _error = _address.text.trim().toLowerCase().startsWith('http://')
            ? context.l.connectHttpsOnly
            : context.l.connectAddressHint,
      );
      return;
    }
    String? pin;
    if (_pin.text.trim().isNotEmpty) {
      pin = normalizePin(_pin.text);
      if (pin == null) {
        setState(() => _error = context.l.connectPinFormat);
        return;
      }
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    final session = context.session;
    try {
      final probe = await probeCertificate(a.host, a.port);
      if (!mounted) return;
      if (pin != null) {
        if (probe.sha256 != pin) {
          setState(() => _error = context.l.connectOtherCert(groupPin(probe.sha256)));
          return;
        }
        await session.setServer(a, pin);
      } else if (probe.trustedBySystem) {
        await session.setServer(a, null);
      } else {
        final ok = await _trust(a, probe.sha256);
        if (ok) await session.setServer(a, probe.sha256);
      }
    } catch (e) {
      if (mounted) setState(() => _error = describeError(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<bool> _trust(ServerAddress a, String sha) async {
    final r = await showDialog<bool>(
      context: context,
      builder: (ctx) {
        final t = Theme.of(ctx);
        final l = ctx.l;
        return AlertDialog(
          icon: const Icon(Icons.fingerprint_rounded),
          title: Text(l.trustTitle),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l.trustOwnCert(a.url)),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: t.colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: SelectableText(
                  groupPin(sha),
                  style: const TextStyle(fontFamily: 'monospace', fontSize: 13),
                ),
              ),
              const SizedBox(height: 12),
              Text(l.trustCompare, style: t.textTheme.bodySmall),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l.cancel)),
            FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(l.trust)),
          ],
        );
      },
    );
    return r ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final l = context.l;
    return AutofillGroup(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l.connectTitle, style: t.textTheme.titleLarge),
          const SizedBox(height: 16),
          TextField(
            controller: _address,
            enabled: !_busy,
            keyboardType: TextInputType.url,
            autocorrect: false,
            decoration: InputDecoration(
              labelText: l.serverAddress,
              hintText: l.serverAddressExample,
              prefixIcon: const Icon(Icons.dns_rounded),
              helperText: l.serverPortDefault,
            ),
            onSubmitted: (_) => _continue(),
          ),
          const SizedBox(height: 8),
          if (!_showPin)
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: () => setState(() => _showPin = true),
                icon: const Icon(Icons.fingerprint_rounded),
                label: Text(l.havePin),
              ),
            )
          else ...[
            const SizedBox(height: 8),
            TextField(
              controller: _pin,
              enabled: !_busy,
              autocorrect: false,
              decoration: InputDecoration(
                labelText: l.pinOptional,
                prefixIcon: const Icon(Icons.fingerprint_rounded),
                helperText: l.pinOptionalHelp,
              ),
            ),
          ],
          if (_error != null) ...[
            const SizedBox(height: 16),
            Text(_error!, style: TextStyle(color: t.colorScheme.error)),
          ],
          const SizedBox(height: 24),
          FilledButton(
            onPressed: _busy ? null : _continue,
            style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
            child: _busy
                ? const SizedBox.square(
                    dimension: 22,
                    child: CircularProgressIndicator(strokeWidth: 2.5),
                  )
                : Text(l.continueButton),
          ),
        ],
      ),
    );
  }
}

class _LoginForm extends StatefulWidget {
  const _LoginForm();

  @override
  State<_LoginForm> createState() => _LoginFormState();
}

class _LoginFormState extends State<_LoginForm> {
  late final _login = TextEditingController(text: context.session.lastLogin);
  final _password = TextEditingController();
  final _password2 = TextEditingController();
  final _code = TextEditingController();
  bool _busy = false;
  bool _first = false;
  bool _hide = true;
  String? _error;

  @override
  void dispose() {
    _login.dispose();
    _password.dispose();
    _password2.dispose();
    _code.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final session = context.session;
    final l = context.l;
    String? err;
    if (_login.text.trim().isEmpty) err = l.typeLogin;
    if (_password.text.isEmpty) err ??= l.typePassword;
    if (_first) {
      if (_code.text.trim().isEmpty) err = l.typeBootstrapCode;
      err ??= loginError(l, _login.text);
      err ??= passwordError(l, _password.text);
      if (err == null && _password.text != _password2.text) {
        err = l.passwordsDiffer;
      }
    }
    if (err != null) {
      setState(() => _error = err);
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      if (_first) {
        await session.init(_code.text, _login.text, _password.text);
      } else {
        await session.login(_login.text, _password.text);
      }
    } catch (e) {
      if (!mounted) return;
      var msg = describeError(e, api: session.api);
      if (e is GrpcError && e.code == StatusCode.unauthenticated) {
        msg = _first ? l.bootstrapCodeWrong : l.wrongLogin;
      }
      setState(() => _error = msg);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final session = context.session;
    final l = context.l;
    return AutofillGroup(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (session.notice != null) ...[
            Card(
              color: t.colorScheme.errorContainer,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    Icon(Icons.info_outline_rounded, color: t.colorScheme.onErrorContainer),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        session.notice!,
                        style: TextStyle(color: t.colorScheme.onErrorContainer),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
          ],
          Card(
            child: ListTile(
              leading: Icon(
                session.pin == null ? Icons.lock_rounded : Icons.fingerprint_rounded,
                color: t.colorScheme.primary,
              ),
              title: Text(session.address?.url ?? ''),
              subtitle: Text(
                session.pin == null
                    ? l.certTrustedByPhone
                    : l.fingerprintShort(session.pin!.substring(0, 16)),
              ),
              trailing: TextButton(
                onPressed: _busy ? null : session.changeServer,
                child: Text(l.change),
              ),
            ),
          ),
          const SizedBox(height: 24),
          Text(_first ? l.createAdmin : l.signIn, style: t.textTheme.titleLarge),
          if (_first) ...[
            const SizedBox(height: 4),
            Text(l.createAdminHelp, style: t.textTheme.bodySmall),
            const SizedBox(height: 16),
            TextField(
              controller: _code,
              enabled: !_busy,
              autocorrect: false,
              decoration: InputDecoration(
                labelText: l.bootstrapCode,
                prefixIcon: const Icon(Icons.key_rounded),
              ),
            ),
          ],
          const SizedBox(height: 16),
          TextField(
            controller: _login,
            enabled: !_busy,
            autocorrect: false,
            autofillHints: const [AutofillHints.username],
            textInputAction: TextInputAction.next,
            decoration: InputDecoration(
              labelText: l.login,
              prefixIcon: const Icon(Icons.person_rounded),
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _password,
            enabled: !_busy,
            obscureText: _hide,
            autofillHints: [_first ? AutofillHints.newPassword : AutofillHints.password],
            textInputAction: _first ? TextInputAction.next : TextInputAction.done,
            decoration: InputDecoration(
              labelText: l.password,
              prefixIcon: const Icon(Icons.password_rounded),
              suffixIcon: IconButton(
                tooltip: _hide ? l.showPassword : l.hidePassword,
                icon: Icon(_hide ? Icons.visibility_rounded : Icons.visibility_off_rounded),
                onPressed: () => setState(() => _hide = !_hide),
              ),
            ),
            onSubmitted: (_) => _first ? null : _submit(),
          ),
          if (_first) ...[
            const SizedBox(height: 16),
            TextField(
              controller: _password2,
              enabled: !_busy,
              obscureText: _hide,
              decoration: InputDecoration(
                labelText: l.passwordAgain,
                prefixIcon: const Icon(Icons.password_rounded),
                helperText: l.atLeastChars(8),
              ),
              onSubmitted: (_) => _submit(),
            ),
          ],
          if (_error != null) ...[
            const SizedBox(height: 16),
            Text(_error!, style: TextStyle(color: t.colorScheme.error)),
          ],
          const SizedBox(height: 24),
          FilledButton(
            onPressed: _busy ? null : _submit,
            style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
            child: _busy
                ? const SizedBox.square(
                    dimension: 22,
                    child: CircularProgressIndicator(strokeWidth: 2.5),
                  )
                : Text(_first ? l.createAndSignIn : l.signIn),
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: _busy
                ? null
                : () => setState(() {
                    _first = !_first;
                    _error = null;
                  }),
            child: Text(_first ? l.haveAccount : l.newServer),
          ),
        ],
      ),
    );
  }
}
