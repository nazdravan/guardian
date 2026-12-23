import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:guardian_mobile/api/client.dart';
import 'package:guardian_mobile/l10n/l10n.dart';
import 'package:guardian_mobile/logic/rules.dart';
import 'package:guardian_mobile/logic/time.dart';

void main() {
  final en = l10nFor('en');
  // In the app flutter_localizations loads the day and month names.
  setUpAll(initializeDateFormatting);

  test('program names follow guardian-core', () {
    expect(parseAppName('  Chrome.EXE '), 'chrome.exe');
    expect(parseAppName('ab'), isNull);
    expect(parseAppName('a/b.exe'), isNull);
    expect(parseAppName('x' * 65), isNull);
    expect(parseAppName('Visual Studio_Code-1.exe'), 'visual studio_code-1.exe');
    expect(normalizeApps(['B.exe', 'a.exe', 'b.exe', 'no']), ['a.exe', 'b.exe']);
  });

  test('allow plan on a computer whitelist', () {
    final reported = LocalWhitelistInfo(reported: true, apps: ['word.exe']);
    expect((allowPlan(reported, 'Calc.exe') as AllowSet).apps, ['calc.exe', 'word.exe']);
    expect(allowPlan(reported, 'WORD.exe'), isA<AllowAlready>());
    expect(allowPlan(reported, 'a/b'), isA<AllowBadName>());
    final waiting = LocalWhitelistInfo(
      reported: true,
      apps: ['word.exe'],
      pending: true,
      pendingApps: ['paint.exe'],
    );
    expect((allowPlan(waiting, 'calc.exe') as AllowSet).apps, ['calc.exe', 'paint.exe']);
    expect(allowPlan(LocalWhitelistInfo(), 'calc.exe'), isA<AllowNotReported>());
  });

  test('allow plan in a profile', () {
    final exam = Profile(name: 'Exam', mode: Mode.MODE_WHITELIST, apps: ['word.exe']);
    expect((profilePlan(exam, 'Calc.exe') as ProfileSet).apps, ['calc.exe', 'word.exe']);
    expect(profilePlan(exam, 'WORD.EXE'), isA<ProfileAlready>());
    expect(profilePlan(exam, 'a/b'), isA<ProfileBadName>());
    final lesson = Profile(name: 'Lesson', mode: Mode.MODE_BLACKLIST);
    expect(profilePlan(lesson, 'calc.exe'), isA<ProfileNotWhitelist>());
  });

  test('server addresses', () {
    expect(ServerAddress.parse('192.168.1.10')!.url, 'https://192.168.1.10:8443');
    expect(ServerAddress.parse('https://srv:9000/')!.url, 'https://srv:9000');
    expect(ServerAddress.parse('wss://srv')!.agentUrl, 'wss://srv:8443');
    expect(ServerAddress.parse('[fe80::1]:8443')!.url, 'https://[fe80::1]:8443');
    expect(ServerAddress.parse('http://srv'), isNull);
    expect(ServerAddress.parse('srv:99999'), isNull);
    expect(ServerAddress.parse(''), isNull);
    expect(ServerAddress.parse('srv/path'), isNull);
  });

  test('pins', () {
    final p = 'AB:' * 31 + 'cd';
    expect(normalizePin(p), 'ab' * 31 + 'cd');
    expect(normalizePin('abc'), isNull);
    expect(groupPin('0123456789'), '0123 4567 89');
  });

  test('enroll commands match the console', () {
    expect(
      windowsEnrollCommand('wss://s:8443', 'aa', 'CODE'),
      'start "" /wait guardian-setup.exe install --server wss://s:8443 --cert-sha256 aa --code CODE',
    );
    expect(linuxEnrollCommand('wss://s:8443', null, 'CODE'), 'sudo ./install.sh wss://s:8443 CODE');
    expect(
      linuxEnrollCommand('wss://s:8443', 'aa', 'CODE'),
      'sudo ./install.sh wss://s:8443 CODE aa',
    );
  });

  test('online install commands, as the console prints them', () {
    expect(
      windowsOnlineCommand('wss://s:8443', 'aa', 'CODE'),
      "powershell -NoProfile -Command \"[Net.ServicePointManager]::SecurityProtocol='Tls12'; "
      "& ([scriptblock]::Create((New-Object Net.WebClient).DownloadString("
      "'https://github.com/nazdravan/guardian/releases/latest/download/install-agent.ps1'))) "
      "-Server 'wss://s:8443' -Code 'CODE' -CertSha256 'aa'\"",
    );
    expect(windowsOnlineCommand('wss://s:8443', null, 'C'), endsWith("-Code 'C'\""));
    expect(
      linuxOnlineCommand('wss://s:8443', 'aa', 'CODE'),
      'curl -fsSL https://github.com/nazdravan/guardian/releases/latest/download/install-agent.sh'
      ' | sudo sh -s -- wss://s:8443 CODE aa',
    );
    expect(linuxOnlineCommand('wss://s:8443', null, 'C'), endsWith('sudo sh -s -- wss://s:8443 C'));
  });

  test('server versions', () {
    expect(newerVersion('3.0.10', '3.0.9'), isTrue);
    expect(newerVersion('3.0.9', '3.0.9'), isFalse);
    expect(newerVersion('3.0.8', '3.1.0'), isFalse);
    expect(newerVersion('', '3.1.0'), isFalse);
    expect(serverInstallCommand(), endsWith('/install-server.sh | sudo sh'));
  });

  test('times', () {
    final now = DateTime(2026, 12, 16, 15, 0);
    int u(DateTime t) => t.millisecondsSinceEpoch ~/ 1000;
    expect(formatKillTime(en, u(DateTime(2026, 12, 16, 14, 5)), now), '14:05');
    expect(formatKillTime(en, u(DateTime(2026, 12, 14, 9, 1)), now), 'Mon 14 Dec 09:01');
    expect(formatKillTime(en, u(DateTime(2026, 11, 1, 9, 1)), now), '1 Nov 2026 09:01');
    expect(formatDay(en, u(DateTime(2026, 12, 15, 9)), now), 'Yesterday');
    expect(Period.today.since(now), u(DateTime(2026, 12, 16)));
    expect(Period.all.since(now), 0);
    expect(ago(en, u(now) - 300, now), '5 min ago');
    expect(formatDuration(en, 900), '15 min');
    expect(formatDuration(en, 86400), '1 day');
  });

  test('shutdown results', () {
    ComputerResult r(ResultStatus s, [String d = '']) =>
        ComputerResult(computerId: Int64(1), status: s, detail: d);
    expect(shutdownResult(en, r(ResultStatus.RESULT_OK)).ok, isTrue);
    expect(shutdownResult(en, r(ResultStatus.RESULT_DELIVERED)).done, isFalse);
    expect(shutdownResult(en, r(ResultStatus.RESULT_PENDING)).text, 'Offline, skipped');
    expect(
      shutdownResult(en, r(ResultStatus.RESULT_FAILED, 'cannot shut down: x')).text,
      'Failed: cannot shut down: x',
    );
  });

  test('collect results', () {
    ComputerResult r(ResultStatus s, [String d = '']) =>
        ComputerResult(computerId: Int64(1), status: s, detail: d);
    final ok = collectResult(en, r(ResultStatus.RESULT_OK, '12 files uploaded'));
    expect((ok.text, ok.files, ok.ok), ('12 files uploaded', 12, true));
    expect(collectResult(en, r(ResultStatus.RESULT_OK, 'nothing new to upload')).files, 0);
    expect(collectResult(en, r(ResultStatus.RESULT_DELIVERED)).done, isFalse);
    expect(collectResult(en, r(ResultStatus.RESULT_NO_USER)).text, 'Nobody signed in');
  });

  test('open link: typed addresses and results', () {
    expect(
      normalizeUrl(en, ' ro.wikipedia.org/wiki/Rust ').url,
      'https://ro.wikipedia.org/wiki/Rust',
    );
    expect(normalizeUrl(en, 'http://x.org').url, 'http://x.org');
    expect(
      normalizeUrl(en, 'file:///etc/passwd').error,
      'The link must start with http:// or https://',
    );
    expect(normalizeUrl(en, 'javascript:alert(1)').url, isNull);
    expect(normalizeUrl(en, 'a b.org').url, isNull);
    expect(normalizeUrl(en, 'https://').url, isNull);
    expect(normalizeUrl(en, '  ').error, 'Type a link');
    ComputerResult r(ResultStatus s, [String d = '']) =>
        ComputerResult(computerId: Int64(1), status: s, detail: d);
    expect(openLinkResult(en, r(ResultStatus.RESULT_OK, 'opened')).text, 'Opened');
    expect(openLinkResult(en, r(ResultStatus.RESULT_DELIVERED)).done, isFalse);
    expect(openLinkResult(en, r(ResultStatus.RESULT_NO_USER)).text, 'Nobody signed in');
  });

  test('every language has every text, with the same placeholders', () {
    Map<String, dynamic> arb(String lang) =>
        jsonDecode(File('lib/l10n/app_$lang.arb').readAsStringSync()) as Map<String, dynamic>;
    // `{name}` and `{name, plural, …}`; branch words such as `one{` are not names.
    Set<String> names(String text) =>
        RegExp(r'\{(\w+)[},]').allMatches(text).map((m) => m.group(1)!).toSet();
    final en = arb('en');
    final keys = en.keys.where((k) => !k.startsWith('@')).toSet();
    for (final (code, _) in languages) {
      final t = arb(code);
      expect(t.keys.where((k) => !k.startsWith('@')).toSet(), keys, reason: code);
      for (final k in keys) {
        expect(names(t[k] as String), names(en[k] as String), reason: '$code $k');
      }
    }
  });

  test('plurals and dates follow each language', () {
    final ro = l10nFor('ro');
    final ru = l10nFor('ru');
    expect(ro.resultFilesUploaded(1), '1 fișier încărcat');
    expect(ro.resultFilesUploaded(3), '3 fișiere încărcate');
    expect(ro.resultFilesUploaded(20), '20 de fișiere încărcate');
    expect(ru.programCount(1), '1 программа');
    expect(ru.programCount(3), '3 программы');
    expect(ru.programCount(5), '5 программ');
    expect(ru.programCount(21), '21 программа');
    expect(l10nFor('de').programCount(2), '2 Programme');
    expect(l10nFor('xx').languagePhone, 'Phone language');
    final now = DateTime(2026, 12, 16, 15, 0);
    int u(DateTime t) => t.millisecondsSinceEpoch ~/ 1000;
    expect(formatDay(ro, u(DateTime(2026, 12, 15, 9)), now), 'Ieri');
    expect(formatKillTime(ro, u(DateTime(2026, 11, 1, 9, 1)), now), '1 nov. 2026 09:01');
    expect(ago(ro, u(now) - 2 * 86400, now), 'acum 2 zile');
    // The agent's English summary is shown in the language on screen.
    final r = ComputerResult(
      computerId: Int64(1),
      status: ResultStatus.RESULT_OK,
      detail: '1 file uploaded',
    );
    expect(collectResult(ro, r).text, '1 fișier încărcat');
  });
}
