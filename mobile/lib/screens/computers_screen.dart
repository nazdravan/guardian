import 'package:flutter/material.dart';

import '../api/client.dart';
import '../state/fleet.dart';
import '../ui/common.dart';
import 'enroll_screen.dart';
import 'rooms_screen.dart';

/// Every computer (admins): search, online only, by room.
class ComputersScreen extends StatefulWidget {
  const ComputersScreen({super.key});

  @override
  State<ComputersScreen> createState() => _ComputersScreenState();
}

class _ComputersScreenState extends State<ComputersScreen> {
  final _q = TextEditingController();
  bool _onlineOnly = false;
  Int64? _room;

  @override
  void dispose() {
    _q.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final fleet = context.fleet;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Computers'),
        actions: [
          IconButton(
            tooltip: 'Add computers',
            icon: const Icon(Icons.add_link_rounded),
            onPressed: () =>
                Navigator.push(context, MaterialPageRoute(builder: (_) => const EnrollScreen())),
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: fleet,
        builder: (context, _) {
          if (!fleet.loaded) return const Center(child: CircularProgressIndicator());
          final q = _q.text.trim().toLowerCase();
          final all = fleet.computerList;
          final shown = all.where((c) {
            if (_onlineOnly && !c.online) return false;
            if (_room != null && c.roomId != _room) return false;
            if (q.isEmpty) return true;
            return Fleet.displayName(c).toLowerCase().contains(q) ||
                c.hostname.toLowerCase().contains(q) ||
                c.lanAddresses.any((a) => a.contains(q));
          }).toList();
          final online = all.where((c) => c.online).length;
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: TextField(
                  controller: _q,
                  decoration: InputDecoration(
                    isDense: true,
                    prefixIcon: const Icon(Icons.search_rounded),
                    hintText: 'Search by name or address',
                    suffixIcon: _q.text.isEmpty
                        ? null
                        : IconButton(
                            tooltip: 'Clear',
                            icon: const Icon(Icons.close_rounded),
                            onPressed: () => setState(_q.clear),
                          ),
                  ),
                  onChanged: (_) => setState(() {}),
                ),
              ),
              SizedBox(
                height: 52,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  children: [
                    FilterChip(
                      label: Text('Online ($online/${all.length})'),
                      selected: _onlineOnly,
                      onSelected: (v) => setState(() => _onlineOnly = v),
                    ),
                    const SizedBox(width: 8),
                    ChoiceChip(
                      label: const Text('All rooms'),
                      selected: _room == null,
                      onSelected: (_) => setState(() => _room = null),
                    ),
                    for (final r in [
                      ...fleet.roomList.map((r) => r.id),
                      if (fleet.hasUnassigned) Int64.ZERO,
                    ]) ...[
                      const SizedBox(width: 8),
                      ChoiceChip(
                        label: Text(fleet.roomName(r)),
                        selected: _room == r,
                        onSelected: (_) => setState(() => _room = r),
                      ),
                    ],
                  ],
                ),
              ),
              Expanded(
                child: all.isEmpty
                    ? EmptyState(
                        icon: Icons.computer_outlined,
                        title: 'No computers yet',
                        message:
                            'Install the agent on a student computer with a code from "Add computers".',
                        action: FilledButton.tonalIcon(
                          onPressed: () => Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => const EnrollScreen()),
                          ),
                          icon: const Icon(Icons.add_link_rounded),
                          label: const Text('Add computers'),
                        ),
                      )
                    : shown.isEmpty
                    ? const EmptyState(icon: Icons.search_off_rounded, title: 'No computer matches')
                    : RefreshIndicator(
                        onRefresh: () async => fleet.retryNow(),
                        child: ListView.builder(
                          padding: const EdgeInsets.only(bottom: 24),
                          itemCount: shown.length,
                          itemBuilder: (_, i) =>
                              ComputerTile(computer: shown[i], showRoom: _room == null),
                        ),
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}
