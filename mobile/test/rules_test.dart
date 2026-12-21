import 'package:flutter_test/flutter_test.dart';
import 'package:guardian_mobile/api/client.dart';
import 'package:guardian_mobile/logic/rules.dart';
import 'package:guardian_mobile/logic/time.dart';

void main() {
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
    final exam = Profile(name: 'Examen', mode: Mode.MODE_WHITELIST, apps: ['word.exe']);
    expect((profilePlan(exam, 'Calc.exe') as ProfileSet).apps, ['calc.exe', 'word.exe']);
    expect(profilePlan(exam, 'WORD.EXE'), isA<ProfileAlready>());
    expect(profilePlan(exam, 'a/b'), isA<ProfileBadName>());
    final lesson = Profile(name: 'Lecție', mode: Mode.MODE_BLACKLIST);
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

  test('times', () {
    final now = DateTime(2026, 12, 16, 15, 0);
    int u(DateTime t) => t.millisecondsSinceEpoch ~/ 1000;
    expect(formatKillTime(u(DateTime(2026, 12, 16, 14, 5)), now), '14:05');
    expect(formatKillTime(u(DateTime(2026, 12, 14, 9, 1)), now), 'Mon 14 Dec 09:01');
    expect(formatKillTime(u(DateTime(2026, 11, 1, 9, 1)), now), '1 Nov 2026 09:01');
    expect(formatDay(u(DateTime(2026, 12, 15, 9)), now), 'Yesterday');
    expect(Period.today.since(now), u(DateTime(2026, 12, 16)));
    expect(Period.all.since(now), 0);
    expect(ago(u(now) - 300, now), '5 min ago');
    expect(formatDuration(900), '15 min');
    expect(formatDuration(86400), '1 day');
  });

  test('shutdown results', () {
    ComputerResult r(ResultStatus s, [String d = '']) =>
        ComputerResult(computerId: Int64(1), status: s, detail: d);
    expect(shutdownResult(r(ResultStatus.RESULT_OK)).ok, isTrue);
    expect(shutdownResult(r(ResultStatus.RESULT_DELIVERED)).done, isFalse);
    expect(shutdownResult(r(ResultStatus.RESULT_PENDING)).text, 'Offline, skipped');
    expect(
      shutdownResult(r(ResultStatus.RESULT_FAILED, 'cannot shut down: x')).text,
      'Failed: cannot shut down: x',
    );
  });

  test('collect results', () {
    ComputerResult r(ResultStatus s, [String d = '']) =>
        ComputerResult(computerId: Int64(1), status: s, detail: d);
    final ok = collectResult(r(ResultStatus.RESULT_OK, '12 files uploaded'));
    expect((ok.text, ok.files, ok.ok), ('12 files uploaded', 12, true));
    expect(collectResult(r(ResultStatus.RESULT_OK, 'nothing new to upload')).files, 0);
    expect(collectResult(r(ResultStatus.RESULT_DELIVERED)).done, isFalse);
    expect(collectResult(r(ResultStatus.RESULT_NO_USER)).text, 'Nobody signed in');
  });

  test('open link: typed addresses and results', () {
    expect(normalizeUrl(' ro.wikipedia.org/wiki/Rust ').url, 'https://ro.wikipedia.org/wiki/Rust');
    expect(normalizeUrl('http://x.org').url, 'http://x.org');
    expect(
      normalizeUrl('file:///etc/passwd').error,
      'The link must start with http:// or https://',
    );
    expect(normalizeUrl('javascript:alert(1)').url, isNull);
    expect(normalizeUrl('a b.org').url, isNull);
    expect(normalizeUrl('https://').url, isNull);
    expect(normalizeUrl('  ').error, 'Type a link');
    ComputerResult r(ResultStatus s, [String d = '']) =>
        ComputerResult(computerId: Int64(1), status: s, detail: d);
    expect(openLinkResult(r(ResultStatus.RESULT_OK, 'opened')).text, 'Opened');
    expect(openLinkResult(r(ResultStatus.RESULT_DELIVERED)).done, isFalse);
    expect(openLinkResult(r(ResultStatus.RESULT_NO_USER)).text, 'Nobody signed in');
  });
}
