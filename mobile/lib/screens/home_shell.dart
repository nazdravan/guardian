import 'package:flutter/material.dart';

import '../l10n/l10n.dart';
import '../ui/common.dart';
import 'computers_screen.dart';
import 'kills_screen.dart';
import 'more_screen.dart';
import 'rooms_screen.dart';

/// The signed-in app: Rooms · Stopped programs · Computers (admins) · More.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final session = context.session;
    return ListenableBuilder(
      listenable: session,
      builder: (context, _) {
        final admin = session.isAdmin;
        final l = context.l;
        final tabs = <(NavigationDestination, Widget)>[
          (
            NavigationDestination(
              icon: const Icon(Icons.meeting_room_outlined),
              selectedIcon: const Icon(Icons.meeting_room_rounded),
              label: l.navRooms,
            ),
            const RoomsScreen(),
          ),
          (
            NavigationDestination(
              icon: const Icon(Icons.block_outlined),
              selectedIcon: const Icon(Icons.block_rounded),
              label: l.navStopped,
              tooltip: l.stoppedPrograms,
            ),
            const KillsScreen(),
          ),
          if (admin)
            (
              NavigationDestination(
                icon: const Icon(Icons.computer_outlined),
                selectedIcon: const Icon(Icons.computer_rounded),
                label: l.navComputers,
              ),
              const ComputersScreen(),
            ),
          (
            NavigationDestination(
              icon: const Icon(Icons.more_horiz_rounded),
              selectedIcon: const Icon(Icons.more_horiz_rounded),
              label: l.navMore,
            ),
            const MoreScreen(),
          ),
        ];
        final index = _tab.clamp(0, tabs.length - 1);
        return Scaffold(
          body: Column(
            children: [
              Expanded(
                child: KeyedSubtree(key: ValueKey(index), child: tabs[index].$2),
              ),
              const SafeArea(top: false, bottom: false, child: LinkBanner()),
            ],
          ),
          bottomNavigationBar: NavigationBar(
            selectedIndex: index,
            onDestinationSelected: (i) => setState(() => _tab = i),
            destinations: [for (final t in tabs) t.$1],
          ),
        );
      },
    );
  }
}
