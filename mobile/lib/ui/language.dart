import 'package:flutter/material.dart';

import '../l10n/l10n.dart';
import 'common.dart';

/// The name of the chosen language, or "Phone language".
String languageName(AppLocalizations l, String? code) {
  for (final (c, name) in languages) {
    if (c == code) return name;
  }
  return l.languagePhone;
}

/// Asks for the app's language: the phone's, or one of [languages]. The choice
/// is kept on the phone.
Future<void> pickLanguage(BuildContext context) async {
  final session = context.session;
  // '' = the phone's language (a dialog result of null means cancelled).
  final picked = await showDialog<String>(
    context: context,
    builder: (ctx) {
      final l = ctx.l;
      final current = session.language ?? '';
      return SimpleDialog(
        title: Text(l.languageTitle),
        children: [
          RadioGroup<String>(
            groupValue: current,
            onChanged: (v) => Navigator.pop(ctx, v),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                RadioListTile<String>(value: '', title: Text(l.languagePhone)),
                for (final (code, name) in languages)
                  RadioListTile<String>(value: code, title: Text(name)),
              ],
            ),
          ),
        ],
      );
    },
  );
  if (picked == null) return;
  await session.setLanguage(picked.isEmpty ? null : picked);
}

/// A small "language" button for screens without a menu (sign-in).
class LanguageButton extends StatelessWidget {
  const LanguageButton({super.key});

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: context.l.languageTitle,
    icon: const Icon(Icons.translate_rounded),
    onPressed: () => pickLanguage(context),
  );
}
