import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../api/client.dart';
import '../logic/rules.dart';

enum Phase {
  /// Reading the saved settings.
  starting,

  /// No server chosen yet.
  server,

  /// A server, no session.
  login,

  /// Signed in.
  ready,
}

/// The server, the session token and the signed-in user. Everything that calls
/// the server goes through [call], so an ended session (`UNAUTHENTICATED`)
/// always sends the user back to sign-in with the reason.
class Session extends ChangeNotifier {
  Session({SharedPreferencesAsync? prefs, GuardianApi Function(ServerAddress, String?)? connect})
    : _prefs = prefs ?? SharedPreferencesAsync(),
      _connect = connect ?? ((a, pin) => GuardianApi(a, pin));

  final SharedPreferencesAsync _prefs;
  final GuardianApi Function(ServerAddress, String?) _connect;

  static const _kServer = 'server';
  static const _kPin = 'cert_sha256';
  static const _kLogin = 'login';
  static const _kToken = 'token';
  static const _kUserId = 'user_id';
  static const _kRole = 'role';
  static const _kRooms = 'room_ids';
  static const _kLanguage = 'language';

  Phase phase = Phase.starting;
  ServerAddress? address;
  String? pin;
  String lastLogin = '';
  GuardianApi? api;
  User? user;

  /// Shown once on the sign-in screen (why the session ended).
  String? notice;

  /// The language chosen in More → Language (`en`, `ro`, …); `null` = the
  /// phone's language.
  String? language;

  bool get isAdmin => user?.role == Role.ROLE_ADMIN;

  Future<void> start() async {
    language = await _prefs.getString(_kLanguage);
    final server = await _prefs.getString(_kServer);
    pin = await _prefs.getString(_kPin);
    lastLogin = await _prefs.getString(_kLogin) ?? '';
    address = server == null ? null : ServerAddress.parse(server);
    if (address == null) {
      _go(Phase.server);
      return;
    }
    api = _connect(address!, pin);
    final token = await _prefs.getString(_kToken);
    if (token == null) {
      _go(Phase.login);
      return;
    }
    api!.token = token;
    // The last known user, so the app opens at once even when the server
    // cannot be reached; Watch reconnects and WhoAmI refreshes it.
    final id = await _prefs.getInt(_kUserId);
    final role = await _prefs.getInt(_kRole);
    if (id != null && role != null) {
      final rooms = await _prefs.getStringList(_kRooms) ?? const [];
      user = User(
        id: Int64(id),
        login: lastLogin,
        role: Role.valueOf(role) ?? Role.ROLE_TEACHER,
        active: true,
        roomIds: rooms.map(Int64.parseInt),
      );
      _go(Phase.ready);
      // Offline is fine here: Watch reconnects; an ended session is handled by call().
      unawaited(refreshUser().catchError((Object _) {}));
    } else {
      try {
        await refreshUser();
        _go(Phase.ready);
      } catch (_) {
        if (phase != Phase.login) _go(Phase.login);
      }
    }
  }

  void _go(Phase p) {
    phase = p;
    notifyListeners();
  }

  /// Runs [f] against the server; `UNAUTHENTICATED` ends the session.
  Future<T> call<T>(Future<T> Function(GuardianApi api) f) async {
    final a = api;
    if (a == null) throw StateError('No server');
    try {
      return await f(a);
    } catch (e) {
      if (isUnauthenticated(e) && phase == Phase.ready) {
        await sessionEnded(describeError(e));
      }
      rethrow;
    }
  }

  Future<void> refreshUser() async {
    final u = await call((a) => a.auth.whoAmI(Empty(), options: GuardianApi.unary));
    await _setUser(u);
    notifyListeners();
  }

  Future<void> _setUser(User u) async {
    user = u;
    await _prefs.setInt(_kUserId, u.id.toInt());
    await _prefs.setInt(_kRole, u.role.value);
    await _prefs.setStringList(_kRooms, u.roomIds.map((r) => r.toString()).toList());
  }

  /// Saves the server (and its pin; `null` = trusted by the system) and asks
  /// for sign-in.
  Future<void> setServer(ServerAddress a, String? newPin) async {
    await _dropSession();
    await api?.close();
    address = a;
    pin = newPin;
    await _prefs.setString(_kServer, a.url);
    if (newPin == null) {
      await _prefs.remove(_kPin);
    } else {
      await _prefs.setString(_kPin, newPin);
    }
    api = _connect(a, newPin);
    _go(Phase.login);
  }

  /// Chooses the app's language; `null` = follow the phone.
  Future<void> setLanguage(String? code) async {
    language = code;
    if (code == null) {
      await _prefs.remove(_kLanguage);
    } else {
      await _prefs.setString(_kLanguage, code);
    }
    notifyListeners();
  }

  /// Back to choosing a server.
  Future<void> changeServer() async {
    await _dropSession();
    _go(Phase.server);
  }

  Future<void> login(String login, String password) async {
    final a = api;
    if (a == null) throw StateError('No server');
    final r = await a.auth.login(
      LoginRequest(login: login.trim(), password: password),
      options: GuardianApi.unary,
    );
    await _signedIn(r);
  }

  /// The first administrator, with the bootstrap code from the server's log.
  Future<void> init(String code, String login, String password) async {
    final a = api;
    if (a == null) throw StateError('No server');
    final r = await a.auth.init(
      InitRequest(bootstrapCode: code.trim(), login: login.trim(), password: password),
      options: GuardianApi.unary,
    );
    await _signedIn(r);
  }

  Future<void> _signedIn(LoginResponse r) async {
    api!.token = r.token;
    lastLogin = r.user.login;
    notice = null;
    await _prefs.setString(_kToken, r.token);
    await _prefs.setString(_kLogin, r.user.login);
    await _setUser(r.user);
    _go(Phase.ready);
  }

  Future<void> changePassword(String oldPassword, String newPassword) => call(
    (a) => a.auth.changePassword(
      ChangePasswordRequest(oldPassword: oldPassword, newPassword: newPassword),
      options: GuardianApi.unary,
    ),
  );

  Future<void> logout() async {
    try {
      await api?.auth.logout(Empty(), options: CallOptions(timeout: const Duration(seconds: 5)));
    } catch (_) {
      // Signed out locally anyway; the session expires on the server.
    }
    await _dropSession();
    _go(Phase.login);
  }

  /// The server ended the session: back to sign-in with [reason].
  Future<void> sessionEnded(String reason) async {
    notice = reason;
    await _dropSession();
    _go(Phase.login);
  }

  Future<void> _dropSession() async {
    api?.token = null;
    user = null;
    await _prefs.remove(_kToken);
    await _prefs.remove(_kUserId);
    await _prefs.remove(_kRole);
    await _prefs.remove(_kRooms);
  }
}
