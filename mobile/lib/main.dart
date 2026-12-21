import 'package:flutter/material.dart';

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
      child: MaterialApp(
        title: 'Guardian',
        debugShowCheckedModeBanner: false,
        theme: buildTheme(Brightness.light),
        darkTheme: buildTheme(Brightness.dark),
        home: ListenableBuilder(
          listenable: widget.session,
          builder: (context, _) => switch (widget.session.phase) {
            Phase.starting => const Scaffold(body: Center(child: CircularProgressIndicator())),
            Phase.server || Phase.login => const ConnectScreen(),
            Phase.ready => const HomeShell(),
          },
        ),
      ),
    );
  }
}
