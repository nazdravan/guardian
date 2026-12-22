import 'package:flutter/material.dart';

import '../l10n/l10n.dart';
import '../logic/rules.dart';

/// Edits a list of program names: an "add" field (several names at once,
/// separated by commas or new lines), a filter, and a removable row per name.
class AppListEditor extends StatefulWidget {
  const AppListEditor({
    super.key,
    required this.apps,
    required this.onChanged,
    this.enabled = true,
    this.emptyText,
  });

  final List<String> apps;
  final ValueChanged<List<String>> onChanged;
  final bool enabled;

  /// Shown when the list is empty; "No programs yet." when null.
  final String? emptyText;

  @override
  State<AppListEditor> createState() => _AppListEditorState();
}

class _AppListEditorState extends State<AppListEditor> {
  final _add = TextEditingController();
  final _filter = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _add.dispose();
    _filter.dispose();
    super.dispose();
  }

  void _submit() {
    final parts = _add.text
        .split(RegExp(r'[,;\n]'))
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();
    if (parts.isEmpty) return;
    final bad = parts.where((p) => parseAppName(p) == null).toList();
    if (bad.isNotEmpty) {
      setState(() => _error = '"${bad.first}": ${appNameError(context.l, bad.first)}');
      return;
    }
    // Only the new names are normalized: the existing ones stay as they are.
    final next = {...widget.apps, ...parts.map((p) => parseAppName(p)!)}.toList()..sort();
    widget.onChanged(next);
    setState(() {
      _error = null;
      _add.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final l = context.l;
    final q = _filter.text.trim().toLowerCase();
    final shown = q.isEmpty ? widget.apps : widget.apps.where((a) => a.contains(q)).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: TextField(
            controller: _add,
            enabled: widget.enabled,
            autocorrect: false,
            textInputAction: TextInputAction.done,
            decoration: InputDecoration(
              labelText: l.addPrograms,
              hintText: 'chrome.exe, steam.exe',
              helperText: l.addProgramsHelp,
              errorText: _error,
              suffixIcon: IconButton(
                tooltip: l.add,
                icon: const Icon(Icons.add_circle_rounded),
                onPressed: widget.enabled ? _submit : null,
              ),
            ),
            onChanged: (_) {
              if (_error != null) setState(() => _error = null);
            },
            onSubmitted: (_) => _submit(),
          ),
        ),
        if (widget.apps.length > 8)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: TextField(
              controller: _filter,
              decoration: InputDecoration(
                isDense: true,
                prefixIcon: const Icon(Icons.search_rounded),
                hintText: l.searchList,
              ),
              onChanged: (_) => setState(() {}),
            ),
          ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
          child: Text(l.programCount(widget.apps.length), style: t.textTheme.labelLarge),
        ),
        if (widget.apps.isEmpty)
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              widget.emptyText ?? l.noProgramsYet,
              style: t.textTheme.bodyMedium?.copyWith(color: t.colorScheme.onSurfaceVariant),
            ),
          ),
        for (final a in shown)
          ListTile(
            dense: true,
            leading: const Icon(Icons.apps_rounded, size: 20),
            title: Text(a, style: const TextStyle(fontFamily: 'monospace')),
            trailing: IconButton(
              tooltip: l.removeNamed(a),
              icon: const Icon(Icons.close_rounded),
              onPressed: widget.enabled
                  ? () => widget.onChanged(widget.apps.where((x) => x != a).toList())
                  : null,
            ),
          ),
      ],
    );
  }
}
