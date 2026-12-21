import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../api/client.dart';
import '../state/fleet.dart';
import '../state/session.dart';

/// Gives every screen the [Session] and the [Fleet].
class AppScope extends InheritedWidget {
  const AppScope({super.key, required this.session, required this.fleet, required super.child});

  final Session session;
  final Fleet fleet;

  static AppScope of(BuildContext context) {
    // The session and the fleet live as long as the app: widgets listen to
    // them (ListenableBuilder), not to this scope, so it is safe from initState.
    final s = context.getInheritedWidgetOfExactType<AppScope>();
    assert(s != null, 'No AppScope above this widget');
    return s!;
  }

  @override
  bool updateShouldNotify(AppScope old) => old.session != session || old.fleet != fleet;
}

extension Scope on BuildContext {
  Session get session => AppScope.of(this).session;
  Fleet get fleet => AppScope.of(this).fleet;
}

/// Brand green of the landing page.
const brandGreen = Color(0xFF4ADE80);

ThemeData buildTheme(Brightness b) {
  final scheme = ColorScheme.fromSeed(seedColor: const Color(0xFF16A34A), brightness: b);
  return ThemeData(
    colorScheme: scheme,
    useMaterial3: true,
    visualDensity: VisualDensity.standard,
    snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
    cardTheme: CardThemeData(
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: scheme.outlineVariant),
      ),
    ),
    inputDecorationTheme: const InputDecorationTheme(border: OutlineInputBorder()),
    listTileTheme: const ListTileThemeData(contentPadding: EdgeInsets.symmetric(horizontal: 16)),
  );
}

// ---- Profile modes ----

/// "1 program", "3 programs".
String programs(int n) => n == 1 ? '1 program' : '$n programs';

String modeLabel(Mode m) => switch (m) {
  Mode.MODE_FREE => 'Free',
  Mode.MODE_BLACKLIST => 'Blocks listed programs',
  Mode.MODE_WHITELIST => 'Allows only listed programs',
  _ => 'Unknown',
};

String modeShort(Mode m) => switch (m) {
  Mode.MODE_FREE => 'Free',
  Mode.MODE_BLACKLIST => 'Blocked list',
  Mode.MODE_WHITELIST => 'Allowed list',
  _ => '?',
};

IconData modeIcon(Mode m) => switch (m) {
  Mode.MODE_FREE => Icons.lock_open_rounded,
  Mode.MODE_BLACKLIST => Icons.block_rounded,
  Mode.MODE_WHITELIST => Icons.verified_user_rounded,
  _ => Icons.help_outline_rounded,
};

Color modeColor(BuildContext context, Mode m) {
  final s = Theme.of(context).colorScheme;
  return switch (m) {
    Mode.MODE_FREE => Colors.orange.shade700,
    Mode.MODE_BLACKLIST => s.error,
    Mode.MODE_WHITELIST => s.primary,
    _ => s.outline,
  };
}

/// A small pill: the profile's name with its mode's icon.
class ProfileChip extends StatelessWidget {
  const ProfileChip({super.key, required this.profile, this.fallback});

  final Profile? profile;
  final String? fallback;

  @override
  Widget build(BuildContext context) {
    final p = profile;
    final mode = p?.mode ?? Mode.MODE_UNSPECIFIED;
    final color = modeColor(context, mode);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(modeIcon(mode), size: 16, color: color),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              p?.name ?? fallback ?? 'None',
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: color, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}

class StatusDot extends StatelessWidget {
  const StatusDot({super.key, required this.online, this.size = 10});

  final bool online;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: online ? const Color(0xFF22C55E) : Theme.of(context).disabledColor,
    ),
  );
}

/// "Online" / "Offline · 5 min ago".
String computerStatus(Computer c, DateTime now) {
  if (c.online) return 'Online';
  final s = now.millisecondsSinceEpoch ~/ 1000 - c.lastSeenUnix.toInt();
  if (c.lastSeenUnix == 0) return 'Never connected';
  if (s < 60) return 'Offline · just now';
  if (s < 3600) return 'Offline · ${s ~/ 60} min ago';
  if (s < 86400) return 'Offline · ${s ~/ 3600} h ago';
  final d = s ~/ 86400;
  return 'Offline · ${d == 1 ? '1 day' : '$d days'} ago';
}

IconData osIcon(String os) {
  final o = os.toLowerCase();
  if (o.contains('windows')) return Icons.desktop_windows_rounded;
  if (o.contains('linux')) return Icons.computer_rounded;
  return Icons.devices_other_rounded;
}

/// A centred message for empty lists and errors.
class EmptyState extends StatelessWidget {
  const EmptyState({super.key, required this.icon, required this.title, this.message, this.action});

  final IconData icon;
  final String title;
  final String? message;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 56, color: t.colorScheme.outline),
            const SizedBox(height: 16),
            Text(title, style: t.textTheme.titleMedium, textAlign: TextAlign.center),
            if (message != null) ...[
              const SizedBox(height: 8),
              Text(
                message!,
                style: t.textTheme.bodyMedium?.copyWith(color: t.colorScheme.onSurfaceVariant),
                textAlign: TextAlign.center,
              ),
            ],
            if (action != null) ...[const SizedBox(height: 20), action!],
          ],
        ),
      ),
    );
  }
}

/// A coloured strip with an icon and a message.
class Banner2 extends StatelessWidget {
  const Banner2({super.key, required this.icon, required this.text, this.color, this.action});

  final IconData icon;
  final String text;
  final Color? color;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final c = color ?? Theme.of(context).colorScheme.tertiary;
    return Material(
      color: c.withValues(alpha: 0.14),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
        child: Row(
          children: [
            Icon(icon, size: 20, color: c),
            const SizedBox(width: 12),
            Expanded(child: Text(text)),
            ?action,
          ],
        ),
      ),
    );
  }
}

/// The Watch connection state, above every tab.
class LinkBanner extends StatelessWidget {
  const LinkBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final fleet = context.fleet;
    return ListenableBuilder(
      listenable: fleet,
      builder: (context, _) {
        if (fleet.link == Link.live || fleet.link == Link.off) {
          return const SizedBox.shrink();
        }
        if (fleet.link == Link.connecting && fleet.attempt == 0) {
          return const LinearProgressIndicator(minHeight: 2);
        }
        final what = fleet.loaded
            ? 'Reconnecting… (attempt ${fleet.attempt}). Showing the last state.'
            : 'Connecting… (attempt ${fleet.attempt})';
        return Banner2(
          icon: Icons.cloud_off_rounded,
          color: Theme.of(context).colorScheme.error,
          text: fleet.error == null ? what : '$what\n${fleet.error}',
          action: TextButton(onPressed: fleet.retryNow, child: const Text('Retry')),
        );
      },
    );
  }
}

// ---- Feedback ----

void toast(BuildContext context, String text, {bool error = false}) {
  final m = ScaffoldMessenger.maybeOf(context);
  if (m == null) return;
  m.hideCurrentSnackBar();
  m.showSnackBar(
    SnackBar(
      content: Text(text),
      backgroundColor: error ? Theme.of(context).colorScheme.error : null,
      duration: Duration(seconds: error ? 5 : 3),
    ),
  );
}

/// Runs [f]; shows [done] on success and the server's words on failure.
/// Returns whether it worked.
Future<bool> run(BuildContext context, Future<void> Function() f, {String? done}) async {
  try {
    await f();
    if (done != null && context.mounted) toast(context, done);
    return true;
  } catch (e) {
    if (context.mounted) {
      toast(context, describeError(e, api: context.session.api), error: true);
    }
    return false;
  }
}

/// A yes/no question; **No** is the safe answer.
Future<bool> confirm(
  BuildContext context, {
  required String title,
  required String message,
  required String yes,
  bool danger = false,
}) async {
  final r = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('No')),
        FilledButton(
          style: danger
              ? FilledButton.styleFrom(
                  backgroundColor: Theme.of(ctx).colorScheme.error,
                  foregroundColor: Theme.of(ctx).colorScheme.onError,
                )
              : null,
          onPressed: () => Navigator.pop(ctx, true),
          child: Text(yes),
        ),
      ],
    ),
  );
  return r ?? false;
}

/// Asks for one line of text; `null` when cancelled.
Future<String?> promptText(
  BuildContext context, {
  required String title,
  required String label,
  String initial = '',
  String ok = 'Save',
  String? Function(String)? validate,
  bool obscure = false,
}) {
  return showDialog<String>(
    context: context,
    builder: (ctx) => _PromptDialog(title, label, initial, ok, validate, obscure),
  );
}

class _PromptDialog extends StatefulWidget {
  const _PromptDialog(this.title, this.label, this.initial, this.ok, this.validate, this.obscure);

  final String title;
  final String label;
  final String initial;
  final String ok;
  final String? Function(String)? validate;
  final bool obscure;

  @override
  State<_PromptDialog> createState() => _PromptDialogState();
}

class _PromptDialogState extends State<_PromptDialog> {
  late final _c = TextEditingController(text: widget.initial);
  String? _error;

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  void _submit() {
    final e = widget.validate?.call(_c.text);
    if (e != null) {
      setState(() => _error = e);
      return;
    }
    Navigator.pop(context, _c.text.trim());
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(widget.title),
    content: TextField(
      controller: _c,
      autofocus: true,
      obscureText: widget.obscure,
      decoration: InputDecoration(labelText: widget.label, errorText: _error),
      onChanged: (_) {
        if (_error != null) setState(() => _error = null);
      },
      onSubmitted: (_) => _submit(),
    ),
    actions: [
      TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
      FilledButton(onPressed: _submit, child: Text(widget.ok)),
    ],
  );
}

/// A read-only line that can be copied.
class CopyBox extends StatelessWidget {
  const CopyBox({super.key, required this.label, required this.text});

  final String label;
  final String text;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: t.textTheme.labelLarge),
        const SizedBox(height: 6),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(12, 10, 4, 10),
          decoration: BoxDecoration(
            color: t.colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: SelectableText(
                  text,
                  style: const TextStyle(fontFamily: 'monospace', fontSize: 13),
                ),
              ),
              IconButton(
                tooltip: 'Copy',
                icon: const Icon(Icons.copy_rounded, size: 20),
                onPressed: () async {
                  await Clipboard.setData(ClipboardData(text: text));
                  if (context.mounted) toast(context, 'Copied');
                },
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// A section heading inside a list.
class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {super.key, this.trailing});

  final String text;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
      child: Row(
        children: [
          Expanded(
            child: Text(
              text,
              style: t.textTheme.titleSmall?.copyWith(
                color: t.colorScheme.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}
