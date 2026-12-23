// Pure rules shared by the screens: program names, the "Allow" plans, server
// addresses, certificate pins and the agent enrollment commands. They mirror
// guardian-core / guardian-console so the phone refuses what the server refuses.

import '../gen/guardian/v1/api.pb.dart';
import '../gen/guardian/v1/common.pb.dart';
import '../l10n/l10n.dart';

final _appName = RegExp(r'^[A-Za-z0-9 ._-]{3,64}$');

/// Trims, validates (`[A-Za-z0-9 ._-]`, 3–64 characters) and lowercases a
/// program name, like `guardian_core::AppName::parse`. `null` = not valid.
String? parseAppName(String raw) {
  final t = raw.trim();
  if (!_appName.hasMatch(t)) return null;
  return t.toLowerCase();
}

/// Why [raw] is not a valid program name, or `null` when it is.
String? appNameError(AppLocalizations l, String raw) {
  final t = raw.trim();
  if (t.isEmpty) return l.appNameEmpty;
  if (t.length < 3) return l.atLeastChars(3);
  if (t.length > 64) return l.atMostChars(64);
  if (!_appName.hasMatch(t)) return l.appNameChars;
  return null;
}

/// Validated, lowercased, de-duplicated and sorted program names.
List<String> normalizeApps(Iterable<String> names) {
  final out = <String>{};
  for (final n in names) {
    final a = parseAppName(n);
    if (a != null) out.add(a);
  }
  return out.toList()..sort();
}

sealed class AllowPlan {
  const AllowPlan();
}

/// Not a valid program name: nothing to add.
class AllowBadName extends AllowPlan {
  const AllowBadName();
}

/// The computer never reported its list: sending one would replace a file
/// nobody has seen.
class AllowNotReported extends AllowPlan {
  const AllowNotReported();
}

/// Already in the list (or in the change still waiting).
class AllowAlready extends AllowPlan {
  const AllowAlready();
}

/// Save this list.
class AllowSet extends AllowPlan {
  const AllowSet(this.apps);
  final List<String> apps;
}

/// The names a computer's whitelist holds now: the change still waiting, else
/// the reported list.
List<String> whitelistNames(LocalWhitelistInfo info) => info.pending ? info.pendingApps : info.apps;

/// How to add program [name] to the computer whitelist described by [info].
AllowPlan allowPlan(LocalWhitelistInfo info, String name) {
  final app = parseAppName(name);
  if (app == null) return const AllowBadName();
  if (!info.reported && !info.pending) return const AllowNotReported();
  final names = whitelistNames(info);
  if (names.contains(app)) return const AllowAlready();
  return AllowSet([...names, app]..sort());
}

sealed class ProfilePlan {
  const ProfilePlan();
}

class ProfileBadName extends ProfilePlan {
  const ProfileBadName();
}

/// The profile does not allow only listed apps: adding the program would block
/// it (blocked list) or change nothing (free).
class ProfileNotWhitelist extends ProfilePlan {
  const ProfileNotWhitelist();
}

class ProfileAlready extends ProfilePlan {
  const ProfileAlready();
}

class ProfileSet extends ProfilePlan {
  const ProfileSet(this.apps);
  final List<String> apps;
}

/// How to add program [name] to profile [p]'s list.
ProfilePlan profilePlan(Profile p, String name) {
  final app = parseAppName(name);
  if (app == null) return const ProfileBadName();
  if (p.mode != Mode.MODE_WHITELIST) return const ProfileNotWhitelist();
  if (p.apps.any((a) => a.toLowerCase() == app)) return const ProfileAlready();
  return ProfileSet([...p.apps, app]..sort());
}

/// A server address: `https://host:port`.
class ServerAddress {
  const ServerAddress(this.host, this.port);
  final String host;
  final int port;

  static const defaultPort = 8443;

  /// `host`, `host:port`, `https://host[:port]` or `[v6]:port`; port 8443 when
  /// missing. `http://` is refused: the server always speaks TLS.
  static ServerAddress? parse(String raw) {
    var t = raw.trim();
    if (t.isEmpty) return null;
    final lower = t.toLowerCase();
    if (lower.startsWith('http://') || lower.startsWith('ws://')) return null;
    for (final p in ['https://', 'wss://']) {
      if (lower.startsWith(p)) t = t.substring(p.length);
    }
    while (t.endsWith('/')) {
      t = t.substring(0, t.length - 1);
    }
    if (t.isEmpty || t.contains('/') || t.contains(' ')) return null;
    String host;
    var port = defaultPort;
    if (t.startsWith('[')) {
      final end = t.indexOf(']');
      if (end < 0) return null;
      host = t.substring(1, end);
      final rest = t.substring(end + 1);
      if (rest.isNotEmpty) {
        if (!rest.startsWith(':')) return null;
        final p = int.tryParse(rest.substring(1));
        if (p == null) return null;
        port = p;
      }
    } else {
      final colons = ':'.allMatches(t).length;
      if (colons == 1) {
        final i = t.indexOf(':');
        host = t.substring(0, i);
        final p = int.tryParse(t.substring(i + 1));
        if (p == null) return null;
        port = p;
      } else if (colons == 0) {
        host = t;
      } else {
        host = t; // bare IPv6
      }
    }
    if (host.isEmpty || port < 1 || port > 65535) return null;
    return ServerAddress(host, port);
  }

  String get _hostPart => host.contains(':') ? '[$host]' : host;

  /// `https://host:port`.
  String get url => 'https://$_hostPart:$port';

  /// What agents connect to: `wss://host:port`.
  String get agentUrl => 'wss://$_hostPart:$port';

  @override
  String toString() => url;

  @override
  bool operator ==(Object other) =>
      other is ServerAddress && other.host == host && other.port == port;

  @override
  int get hashCode => Object.hash(host, port);
}

/// 64 lowercase hex digits, `:` and spaces ignored; `null` when not a SHA-256.
String? normalizePin(String raw) {
  final t = raw.replaceAll(RegExp(r'[\s:]'), '').toLowerCase();
  if (!RegExp(r'^[0-9a-f]{64}$').hasMatch(t)) return null;
  return t;
}

/// A pin in groups of four, easier to compare with the console's screen.
String groupPin(String pin) {
  final b = StringBuffer();
  for (var i = 0; i < pin.length; i += 4) {
    if (i > 0) b.write(' ');
    b.write(pin.substring(i, i + 4 > pin.length ? pin.length : i + 4));
  }
  return b.toString();
}

/// The repository whose newest release holds the online installers (the one
/// agents update from: `guardian_core::update::REPO`).
const releaseRepo = 'nazdravan/guardian';

String _onlineUrl(String file) => 'https://github.com/$releaseRepo/releases/latest/download/$file';

/// One line for a command prompt or PowerShell opened as administrator on a
/// Windows student computer: downloads `install-agent.ps1` from the newest
/// release, which fetches the agent, checks it and runs `guardian-setup.exe
/// install`. Same text as the console's `connect_info::windows_online_command`.
String windowsOnlineCommand(String agentUrl, String? pin, String code) {
  final p = pin == null ? '' : " -CertSha256 '$pin'";
  final url = _onlineUrl('install-agent.ps1');
  return "powershell -NoProfile -Command \"[Net.ServicePointManager]::SecurityProtocol='Tls12'; "
      "& ([scriptblock]::Create((New-Object Net.WebClient).DownloadString('$url'))) "
      "-Server '$agentUrl' -Code '$code'$p\"";
}

/// One line for a Linux student computer: downloads `install-agent.sh` from the
/// newest release, which fetches the agent, checks it and runs `install.sh`.
String linuxOnlineCommand(String agentUrl, String? pin, String code) {
  final p = pin == null ? '' : ' $pin';
  return 'curl -fsSL ${_onlineUrl('install-agent.sh')} | sudo sh -s -- $agentUrl $code$p';
}

/// Installs or upgrades the server on its own computer (Linux).
String serverInstallCommand() => 'curl -fsSL ${_onlineUrl('install-server.sh')} | sudo sh';

/// Whether release [a] is newer than [b] (`3.0.10` > `3.0.9`); false when
/// either is not a version.
bool newerVersion(String a, String b) {
  List<int>? parse(String s) {
    final p = s.split('.').map(int.tryParse).toList();
    return p.length == 3 && !p.contains(null) ? p.cast<int>() : null;
  }

  final (x, y) = (parse(a), parse(b));
  if (x == null || y == null) return false;
  for (var i = 0; i < 3; i++) {
    if (x[i] != y[i]) return x[i] > y[i];
  }
  return false;
}

/// The elevated-prompt command for a Windows student computer.
String windowsEnrollCommand(String agentUrl, String? pin, String code) {
  final p = pin == null ? '' : ' --cert-sha256 $pin';
  return 'start "" /wait guardian-setup.exe install --server $agentUrl$p --code $code';
}

/// The Linux install command (`agent-linux/install.sh`).
String linuxEnrollCommand(String agentUrl, String? pin, String code) =>
    pin == null ? 'sudo ./install.sh $agentUrl $code' : 'sudo ./install.sh $agentUrl $code $pin';

/// Login rules of the server: `[a-z0-9._-]`, 3–32 characters.
String? loginError(AppLocalizations l, String raw) {
  final t = raw.trim();
  if (!RegExp(r'^[a-z0-9._-]{3,32}$').hasMatch(t)) return l.loginRules;
  return null;
}

String? passwordError(AppLocalizations l, String raw) => raw.length < 8 ? l.atLeastChars(8) : null;

// ---- Shutdown (Control.SendCommand with a ShutdownCmd) ----

/// How long a room shutdown waits for computers that are offline when it is
/// sent: one that connects later than this does not shut down.
const shutdownTtlSeconds = 30;

/// One computer's answer to a shutdown, in words; [done] when it will not change.
({String text, bool done, bool ok}) shutdownResult(AppLocalizations l, ComputerResult r) =>
    switch (r.status) {
      ResultStatus.RESULT_OK => (text: l.resultShuttingDown, done: true, ok: true),
      ResultStatus.RESULT_DELIVERED => (text: l.resultSent, done: false, ok: false),
      ResultStatus.RESULT_PENDING ||
      ResultStatus.RESULT_EXPIRED => (text: l.resultOffline, done: true, ok: false),
      ResultStatus.RESULT_UNSUPPORTED => (text: l.resultTooOld, done: true, ok: false),
      ResultStatus.RESULT_FAILED => (text: _failed(l, r), done: true, ok: false),
      _ => (text: l.resultUnknown, done: true, ok: false),
    };

/// "Failed" or "Failed: …" with the agent's words (those stay as the agent sent them).
String _failed(AppLocalizations l, ComputerResult r) =>
    r.detail.isEmpty ? l.resultFailed : l.resultFailedWith(r.detail);

// ---- Collect works (Control.SendCommand with a CollectWorksCmd) ----

/// How long a collection may wait for computers (they upload with rclone).
const collectTtlSeconds = 3600;

/// One computer's answer to "Collect works", in words; [done] when it will not
/// change; [files] uploaded, when known.
({String text, bool done, bool ok, int files}) collectResult(
  AppLocalizations l,
  ComputerResult r,
) => switch (r.status) {
  ResultStatus.RESULT_OK => (
    text: _uploaded(l, r.detail),
    done: true,
    ok: true,
    files: int.tryParse(r.detail.split(' ').first) ?? 0,
  ),
  ResultStatus.RESULT_DELIVERED => (text: l.resultUploading, done: false, ok: false, files: 0),
  ResultStatus.RESULT_PENDING ||
  ResultStatus.RESULT_EXPIRED => (text: l.resultOffline, done: true, ok: false, files: 0),
  ResultStatus.RESULT_NO_USER => (text: l.resultNobody, done: true, ok: false, files: 0),
  ResultStatus.RESULT_UNSUPPORTED => (text: l.resultTooOld, done: true, ok: false, files: 0),
  ResultStatus.RESULT_FAILED => (text: _failed(l, r), done: true, ok: false, files: 0),
  _ => (text: l.resultUnknown, done: true, ok: false, files: 0),
};

/// The agent's summary ("nothing new to upload", "1 file uploaded", "7 files
/// uploaded") in the language on screen; anything else as the agent wrote it.
String _uploaded(AppLocalizations l, String detail) {
  if (detail.isEmpty) return l.resultUploaded;
  if (detail == 'nothing new to upload') return l.resultNothingNew;
  final m = RegExp(r'^(\d+) files? uploaded$').firstMatch(detail);
  if (m != null) return l.resultFilesUploaded(int.parse(m.group(1)!));
  return detail[0].toUpperCase() + detail.substring(1);
}

// ---- Open a link (Control.SendCommand with a SiteOpenCmd) ----

/// How long "Open link" waits for a computer that is off: one switched on a
/// minute later still opens it, one switched on at the next lesson does not.
const openLinkTtlSeconds = 60;

/// What a teacher typed, made into a web address the server accepts (the same
/// rules as `guardian_core::site`): trimmed, `https://` added when there is no
/// scheme; [error] says why it cannot be opened.
({String? url, String? error}) normalizeUrl(AppLocalizations l, String input) {
  final t = input.trim();
  if (t.isEmpty) return (url: null, error: l.linkEmpty);
  final lower = t.toLowerCase();
  final String url;
  if (lower.startsWith('http://') || lower.startsWith('https://')) {
    url = t;
  } else if (lower.contains('://') ||
      lower.startsWith('javascript:') ||
      lower.startsWith('file:')) {
    return (url: null, error: l.linkScheme);
  } else {
    url = 'https://$t';
  }
  if (url.length > 2048) return (url: null, error: l.linkTooLong);
  if (RegExp(r'[\s"<>\x00-\x1f\x7f]').hasMatch(url)) {
    return (url: null, error: l.linkInvalid);
  }
  final rest = url.substring(url.indexOf('://') + 3);
  var host = rest.split(RegExp(r'[/?#]')).first;
  host = host.split('@').last;
  if (host.isEmpty || host.startsWith(':')) {
    return (url: null, error: l.linkInvalid);
  }
  return (url: url, error: null);
}

/// One computer's answer to "Open link", in words; [done] when it will not change.
({String text, bool done, bool ok}) openLinkResult(AppLocalizations l, ComputerResult r) =>
    switch (r.status) {
      ResultStatus.RESULT_OK => (text: l.resultOpened, done: true, ok: true),
      ResultStatus.RESULT_DELIVERED => (text: l.resultOpening, done: false, ok: false),
      ResultStatus.RESULT_PENDING ||
      ResultStatus.RESULT_EXPIRED => (text: l.resultOffline, done: true, ok: false),
      ResultStatus.RESULT_NO_USER => (text: l.resultNobody, done: true, ok: false),
      ResultStatus.RESULT_UNSUPPORTED => (text: l.resultTooOld, done: true, ok: false),
      ResultStatus.RESULT_FAILED => (text: _failed(l, r), done: true, ok: false),
      _ => (text: l.resultUnknown, done: true, ok: false),
    };
