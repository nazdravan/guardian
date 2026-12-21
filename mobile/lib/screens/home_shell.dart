import 'package:flutter/material.dart';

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
        final tabs = <(NavigationDestination, Widget)>[
          (
            const NavigationDestination(
              icon: Icon(Icons.meeting_room_outlined),
              selectedIcon: Icon(Icons.meeting_room_rounded),
              label: 'Rooms',
            ),
            const RoomsScreen(),
          ),
          (
            const NavigationDestination(
              icon: Icon(Icons.block_outlined),
              selectedIcon: Icon(Icons.block_rounded),
              label: 'Stopped',
              tooltip: 'Stopped programs',
            ),
            const KillsScreen(),
          ),
          if (admin)
            (
              const NavigationDestination(
                icon: Icon(Icons.computer_outlined),
                selectedIcon: Icon(Icons.computer_rounded),
                label: 'Computers',
              ),
              const ComputersScreen(),
            ),
          (
            const NavigationDestination(
              icon: Icon(Icons.more_horiz_rounded),
              selectedIcon: Icon(Icons.more_horiz_rounded),
              label: 'More',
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
