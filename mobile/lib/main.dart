import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'l10n/l10n.dart';

import 'screens/connect_screen.dart';
import 'screens/home_shell.dart';
import 'state/fleet.dart';
import 'state/session.dart';
import 'ui/common.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final session = Session();
  final fleet = Fleet(session);
  session.start();
  runApp(GuardianApp(session: session, fleet: fleet));
}

class GuardianApp extends StatefulWidget {
  const GuardianApp({super.key, required this.session, required this.fleet});

  final Session session;
  final Fleet fleet;

  @override
  State<GuardianApp> createState() => _GuardianAppState();
}

class _GuardianAppState extends State<GuardianApp> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Back in front: do not wait for the backoff.
    if (state == AppLifecycleState.resumed) widget.fleet.retryNow();
  }

  @override
  Widget build(BuildContext context) {
    return AppScope(
      session: widget.session,
      fleet: widget.fleet,
      child: ListenableBuilder(
        listenable: widget.session,
        builder: (context, _) {
          final language = widget.session.language;
          return MaterialApp(
            onGenerateTitle: (context) => context.l.appTitle,
            debugShowCheckedModeBanner: false,
            theme: buildTheme(Brightness.light),
            darkTheme: buildTheme(Brightness.dark),
            // null = the phone's language (English when it is not one of ours).
            locale: language == null ? null : Locale(language),
            // English first: a phone in another language falls back to it.
            supportedLocales: [
              const Locale('en'),
              for (final l in AppLocalizations.supportedLocales)
                if (l.languageCode != 'en') l,
            ],
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            builder: (context, child) {
              // Runs before the screens rebuild: messages made outside a
              // widget use the language on screen too.
              setCurrentL10n(context.l);
              return child ?? const SizedBox.shrink();
            },
            // Its own builder: the navigator builds `home` once, so the
            // phase must switch inside it.
            home: ListenableBuilder(
              listenable: widget.session,
              builder: (context, _) => switch (widget.session.phase) {
                Phase.starting => const Scaffold(body: Center(child: CircularProgressIndicator())),
                Phase.server || Phase.login => const ConnectScreen(),
                Phase.ready => const HomeShell(),
              },
            ),
          );
        },
      ),
    );
  }
}
