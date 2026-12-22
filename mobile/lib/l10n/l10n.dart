// The app's languages. Texts live in lib/l10n/app_<lang>.arb (English is the
// template and the fallback); `flutter gen-l10n` writes lib/l10n/gen/.

import 'package:flutter/widgets.dart';

import 'gen/app_localizations.dart';

export 'gen/app_localizations.dart';

/// The languages offered in More → Language, in that order, with their own
/// names (shown untranslated, so anyone can find theirs).
const languages = <(String code, String name)>[
  ('en', 'English'),
  ('ro', 'Română'),
  ('ru', 'Русский'),
  ('es', 'Español'),
  ('de', 'Deutsch'),
];

/// The texts of [code], or English for an unknown code.
AppLocalizations l10nFor(String code) {
  final known = AppLocalizations.supportedLocales.any((l) => l.languageCode == code);
  return lookupAppLocalizations(Locale(known ? code : 'en'));
}

AppLocalizations _current = lookupAppLocalizations(const Locale('en'));

/// The texts of the language on screen, for messages made outside a widget
/// (an error turned into words when it happens). Screens use [L10nContext.l],
/// which also rebuilds them when the language changes.
AppLocalizations get currentL10n => _current;

/// Called by the app whenever the language on screen is resolved.
void setCurrentL10n(AppLocalizations l) => _current = l;

extension L10nContext on BuildContext {
  /// The texts of the language on screen.
  AppLocalizations get l => AppLocalizations.of(this);
}
