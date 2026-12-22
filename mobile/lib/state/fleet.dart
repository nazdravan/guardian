import 'dart:async';

import 'package:flutter/foundation.dart';

import '../api/client.dart';
import '../l10n/l10n.dart';
import 'session.dart';

enum Link {
  /// No session.
  off,

  /// First connection.
  connecting,

  /// Watch is streaming.
  live,

  /// Lost; the last state is still shown.
  reconnecting,
}

/// Rooms, computers and profiles, kept live by `Watch.Watch` (a snapshot, then
/// changes). Reconnects with backoff 1 s → 30 s and keeps the last state.
class Fleet extends ChangeNotifier {
  Fleet(this.session) {
    session.addListener(_onSession);
    _onSession();
  }

  final Session session;

  Link link = Link.off;
  int attempt = 0;
  String? error;
  bool loaded = false;

  final Map<Int64, Room> rooms = {};
  final Map<Int64, Computer> computers = {};
  final Map<Int64, Profile> profiles = {};

  StreamSubscription<WatchEvent>? _sub;
  Timer? _retry;
  int _generation = 0;
  Phase? _phase;

  void _onSession() {
    if (session.phase == _phase) return;
    _phase = session.phase;
    if (session.phase == Phase.ready) {
      _clear();
      _connect();
    } else {
      _stop();
      _clear();
      link = Link.off;
      notifyListeners();
    }
  }

  void _clear() {
    rooms.clear();
    computers.clear();
    profiles.clear();
    loaded = false;
    attempt = 0;
    error = null;
  }

  void _stop() {
    _generation++;
    _retry?.cancel();
    _retry = null;
    unawaited(_sub?.cancel());
    _sub = null;
  }

  void _connect() {
    _stop();
    final api = session.api;
    if (api == null || session.phase != Phase.ready) return;
    final gen = _generation;
    link = loaded ? Link.reconnecting : Link.connecting;
    notifyListeners();
    final stream = api.watch.watch(Empty());
    _sub = stream.listen(
      (ev) {
        if (gen != _generation) return;
        _apply(ev);
      },
      onError: (Object e) {
        if (gen != _generation) return;
        if (isUnauthenticated(e)) {
          _stop();
          unawaited(session.sessionEnded(describeError(e)));
          return;
        }
        _lost(describeError(e, api: api));
      },
      onDone: () {
        if (gen != _generation) return;
        _lost(currentL10n.errClosed);
      },
      cancelOnError: true,
    );
  }

  void _lost(String why) {
    error = why;
    attempt++;
    link = loaded ? Link.reconnecting : Link.connecting;
    notifyListeners();
    final secs = attempt >= 5 ? 30 : (1 << (attempt - 1));
    _retry?.cancel();
    _retry = Timer(Duration(seconds: secs), _connect);
  }

  /// Reconnect now (pull to refresh, app back in front).
  void retryNow() {
    if (session.phase != Phase.ready || link == Link.live) return;
    _connect();
  }

  void _apply(WatchEvent ev) {
    switch (ev.whichEvent()) {
      case WatchEvent_Event.snapshot:
        rooms
          ..clear()
          ..addEntries(ev.snapshot.rooms.map((r) => MapEntry(r.id, r)));
        computers
          ..clear()
          ..addEntries(ev.snapshot.computers.map((c) => MapEntry(c.id, c)));
        profiles
          ..clear()
          ..addEntries(ev.snapshot.profiles.map((p) => MapEntry(p.id, p)));
        loaded = true;
        link = Link.live;
        attempt = 0;
        error = null;
      case WatchEvent_Event.computer:
        computers[ev.computer.id] = ev.computer;
      case WatchEvent_Event.room:
        rooms[ev.room.id] = ev.room;
      case WatchEvent_Event.computerRemoved:
        computers.remove(ev.computerRemoved);
      case WatchEvent_Event.roomRemoved:
        rooms.remove(ev.roomRemoved);
      case WatchEvent_Event.commandResult:
      case WatchEvent_Event.notSet:
        return;
    }
    notifyListeners();
  }

  // ---- Views ----

  List<Room> get roomList => rooms.values.toList()..sort((a, b) => _cmp(a.name, b.name));

  List<Profile> get profileList => profiles.values.toList()..sort((a, b) => _cmp(a.name, b.name));

  /// Computers of [roomId] (0 = without a room), online first, then by name.
  List<Computer> computersIn(Int64 roomId) =>
      computers.values.where((c) => c.roomId == roomId).toList()..sort(compareComputers);

  List<Computer> get computerList => computers.values.toList()..sort(compareComputers);

  bool get hasUnassigned => computers.values.any((c) => c.roomId == 0);

  Profile? profile(Int64 id) => id == 0 ? null : profiles[id];

  // The fallback words are in the language on screen (currentL10n): the
  // screens calling these rebuild with the language.
  String profileName(Int64 id) =>
      id == 0 ? currentL10n.none : profiles[id]?.name ?? currentL10n.profileNumber('$id');

  String roomName(Int64 id) =>
      id == 0 ? currentL10n.notInRoom : rooms[id]?.name ?? currentL10n.roomNumber('$id');

  String computerName(Int64 id) {
    final c = computers[id];
    if (c == null) return currentL10n.computerNumber('$id');
    return displayName(c);
  }

  static String displayName(Computer c) =>
      c.name.isNotEmpty ? c.name : (c.hostname.isNotEmpty ? c.hostname : '#${c.id}');

  static int compareComputers(Computer a, Computer b) {
    if (a.online != b.online) return a.online ? -1 : 1;
    return _cmp(displayName(a), displayName(b));
  }

  static int _cmp(String a, String b) => a.toLowerCase().compareTo(b.toLowerCase());

  // ---- Changes made from the phone ----

  void putRoom(Room r) {
    rooms[r.id] = r;
    notifyListeners();
  }

  void putComputer(Computer c) {
    computers[c.id] = c;
    notifyListeners();
  }

  void putProfile(Profile p) {
    profiles[p.id] = p;
    notifyListeners();
  }

  /// `Watch` does not stream profile edits: admins reload them.
  Future<void> reloadProfiles() async {
    if (!session.isAdmin) return;
    final list = await session.call(
      (a) => a.admin.listProfiles(Empty(), options: GuardianApi.unary),
    );
    profiles
      ..clear()
      ..addEntries(list.profiles.map((p) => MapEntry(p.id, p)));
    notifyListeners();
  }

  @override
  void dispose() {
    session.removeListener(_onSession);
    _stop();
    super.dispose();
  }
}
