// Every screen rendered with FakeData. With GUARDIAN_SCREENSHOTS=<dir> each
// screen is also saved as a PNG (real Roboto and Material icons).
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:guardian_mobile/api/client.dart';
import 'package:guardian_mobile/logic/rules.dart';
import 'package:guardian_mobile/main.dart';
import 'package:guardian_mobile/state/fleet.dart';
import 'package:guardian_mobile/state/session.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

import 'fake_api.dart';

final _shots = Platform.environment['GUARDIAN_SCREENSHOTS'];
final _root = GlobalKey();

Future<void> _fonts() async {
  final flutter = Platform.environment['FLUTTER_ROOT'];
  if (flutter == null) return;
  final dir = '$flutter/bin/cache/artifacts/material_fonts';
  Future<void> load(String family, List<String> files) async {
    final l = FontLoader(family);
    for (final f in files) {
      final file = File('$dir/$f');
      if (!file.existsSync()) return;
      l.addFont(Future.value(ByteData.sublistView(file.readAsBytesSync())));
    }
    await l.load();
  }

  await load('Roboto', ['Roboto-Regular.ttf', 'Roboto-Medium.ttf', 'Roboto-Bold.ttf']);
  await load('MaterialIcons', ['MaterialIcons-Regular.otf']);
  // No mono font in the Flutter cache: Roboto stands in.
  await load('monospace', ['Roboto-Regular.ttf']);
}

Future<void> _shot(WidgetTester tester, String name) async {
  await tester.pumpAndSettle();
  final dir = _shots;
  if (dir == null) return;
  final b = _root.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  await tester.runAsync(() async {
    final img = await b.toImage(pixelRatio: 2);
    final png = await img.toByteData(format: ui.ImageByteFormat.png);
    File('$dir/$name.png')
      ..createSync(recursive: true)
      ..writeAsBytesSync(png!.buffer.asUint8List());
  });
}

Future<(Session, Fleet, FakeData)> _app(
  WidgetTester tester, {
  required bool admin,
  bool signedIn = true,
  bool hasServer = true,
}) async {
  tester.view.physicalSize = const Size(412 * 2, 870 * 2);
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  SharedPreferencesAsyncPlatform.instance = InMemorySharedPreferencesAsync.empty();
  final prefs = SharedPreferencesAsync();
  final me = admin
      ? User(id: Int64(1), login: 'admin', role: Role.ROLE_ADMIN, active: true)
      : User(
          id: Int64(2),
          login: 'prof.ionescu',
          role: Role.ROLE_TEACHER,
          active: true,
          roomIds: [Int64(10)],
        );
  final d = FakeData();
  if (!admin) {
    d.rooms.removeWhere((r) => r.id != 10);
    d.computers.removeWhere((c) => c.roomId != 10);
    d.kills.removeWhere((k) => k.computerId > 200);
  }
  if (hasServer) {
    await prefs.setString('server', 'https://192.168.1.10:8443');
    await prefs.setString(
      'cert_sha256',
      'e0796b1c4064a8647647d1827f5851f77a58e47b93801d8c92ae42a355f4e84a',
    );
  }
  if (signedIn && hasServer) {
    await prefs.setString('token', 't');
    await prefs.setString('login', me.login);
    await prefs.setInt('user_id', me.id.toInt());
    await prefs.setInt('role', me.role.value);
  }
  final session = Session(prefs: prefs, connect: (a, pin) => fakeApi(a, pin, d, me));
  final fleet = Fleet(session);
  await tester.runAsync(() async {
    await session.start();
    // The Watch snapshot and WhoAmI arrive on the real event loop.
    await Future<void>.delayed(const Duration(milliseconds: 50));
  });
  await tester.pumpWidget(
    RepaintBoundary(
      key: _root,
      child: GuardianApp(session: session, fleet: fleet),
    ),
  );
  await tester.pumpAndSettle();
  return (session, fleet, d);
}

Future<void> _end(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 1));
}

void main() {
  setUpAll(_fonts);

  testWidgets('sign-in screen', (tester) async {
    await _app(tester, admin: false, signedIn: false);
    expect(find.text('Sign in'), findsWidgets);
    expect(find.text('https://192.168.1.10:8443'), findsOneWidget);
    await _shot(tester, '01-sign-in');
    await tester.enterText(find.widgetWithText(TextField, 'Login'), 'prof.ionescu');
    await tester.enterText(find.widgetWithText(TextField, 'Password'), 'bad');
    await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
    await tester.pumpAndSettle();
    expect(find.text('Wrong login or password.'), findsOneWidget);
    await tester.enterText(find.widgetWithText(TextField, 'Password'), 'good-password');
    await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
    await tester.pumpAndSettle();
    expect(find.text('Rooms'), findsWidgets);
    await _end(tester);
  });

  testWidgets('connect: the server form gives way to sign-in, and back', (tester) async {
    final (session, _, _) = await _app(tester, admin: false, signedIn: false, hasServer: false);
    expect(session.phase, Phase.server);
    expect(find.text('Connect to the school server'), findsOneWidget);
    // What Continue does once the certificate is checked.
    await tester.runAsync(
      () => session.setServer(
        const ServerAddress('34.57.181.108', 8443),
        '431bcddd7192b6b473d864b435adddb7eea4e496ec69c625db94e5268cee3b76',
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Connect to the school server'), findsNothing);
    expect(find.widgetWithText(FilledButton, 'Sign in'), findsOneWidget);
    expect(find.text('https://34.57.181.108:8443'), findsOneWidget);
    // Change goes back to the server form.
    await tester.tap(find.widgetWithText(TextButton, 'Change'));
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await tester.pumpAndSettle();
    expect(find.text('Connect to the school server'), findsOneWidget);
    await _end(tester);
  });

  testWidgets('sign-in screen: the language button', (tester) async {
    final (session, _, _) = await _app(tester, admin: false, signedIn: false);
    await tester.tap(find.byTooltip('Language'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Русский'));
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(FilledButton, 'Войти'), findsOneWidget);
    expect(session.language, 'ru');
    await _end(tester);
  });

  testWidgets('teacher: More copies the server address and the certificate', (tester) async {
    await _app(tester, admin: false);
    final copied = <String>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (
      call,
    ) async {
      if (call.method == 'Clipboard.setData') copied.add((call.arguments as Map)['text'] as String);
      return null;
    });
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    await tester.tap(find.text('More'));
    await tester.pumpAndSettle();
    for (final tip in ['Copy the server address', 'Copy the certificate fingerprint']) {
      await tester.scrollUntilVisible(
        find.byTooltip(tip),
        200,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip(tip));
      await tester.pumpAndSettle();
    }
    expect(copied, [
      'https://192.168.1.10:8443',
      'e0796b1c4064a8647647d1827f5851f77a58e47b93801d8c92ae42a355f4e84a',
    ]);
    await _shot(tester, '25-more-connection');
    await _end(tester);
  });

  testWidgets('teacher: the language is chosen in More and kept', (tester) async {
    final (session, _, _) = await _app(tester, admin: false);
    await tester.tap(find.text('More'));
    await tester.pumpAndSettle();
    expect(find.text('Phone language'), findsOneWidget);
    await tester.tap(find.text('Language'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Română'));
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await tester.pumpAndSettle();
    // Still on More, now in Romanian.
    expect(find.text('Limba'), findsOneWidget);
    expect(find.text('Română'), findsOneWidget);
    await _shot(tester, '23-language-ro');
    expect(session.language, 'ro');
    final saved = await tester.runAsync(() => SharedPreferencesAsync().getString('language'));
    expect(saved, 'ro');
    await tester.tap(find.text('Săli'));
    await tester.pumpAndSettle();
    expect(find.text('6 din 8 conectate'), findsOneWidget);
    await _shot(tester, '24-rooms-ro');
    // Back to the phone's language (English in tests).
    await tester.tap(find.text('Mai mult'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Limba'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Limba telefonului'));
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await tester.pumpAndSettle();
    expect(find.text('Language'), findsOneWidget);
    expect(session.language, isNull);
    await _end(tester);
  });

  testWidgets('teacher: rooms, switch profile, stopped programs', (tester) async {
    final (_, _, d) = await _app(tester, admin: false);
    expect(find.text('Sala 12 · Informatică'), findsOneWidget);
    expect(find.text('6 of 8 online'), findsOneWidget);
    expect(find.text('Computers'), findsNothing); // admin tab
    await _shot(tester, '02-teacher-rooms');

    await tester.tap(find.text('Switch'));
    await tester.pumpAndSettle();
    await _shot(tester, '03-switch-profile');
    await tester.tap(find.text('Free'));
    await tester.pumpAndSettle();
    expect(find.text('Let them run anything?'), findsOneWidget);
    await tester.tap(find.text('Switch to Free'));
    await tester.pumpAndSettle();
    expect(d.setRoomProfile.single.profileId, Int64(1));

    await tester.tap(find.text('Stopped'));
    await tester.pumpAndSettle();
    expect(find.text('steam.exe'), findsWidgets);
    await _shot(tester, '04-stopped');
    await tester.tap(find.text('roblox.exe'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Allow on'), findsNothing); // teachers cannot
    await _end(tester);
  });

  testWidgets('teacher: shut down every computer of a room', (tester) async {
    final (_, _, d) = await _app(tester, admin: false);
    await tester.tap(find.text('Sala 12 · Informatică'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Shut down all'));
    await tester.pumpAndSettle();
    expect(find.textContaining('6 online computers will power off'), findsOneWidget);
    expect(find.textContaining('2 offline: skipped'), findsOneWidget);
    await _shot(tester, '16-shutdown-ask');
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(d.commands, isEmpty);

    await tester.tap(find.text('Shut down all'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Keep them off'));
    await tester.pump();
    await tester.tap(find.widgetWithText(FilledButton, 'Shut down'));
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await tester.pumpAndSettle();
    final sent = d.commands.single;
    expect(sent.roomId, Int64(10));
    expect(sent.command.shutdown.countdownSeconds, 0);
    expect(sent.ttlSeconds, 30);
    expect(d.setRoomPower.single.powerOff, isTrue);
    expect(find.text('5 of 8 shutting down.'), findsOneWidget);
    expect(find.text('Agent too old: update it'), findsOneWidget);
    expect(find.text('Offline, skipped'), findsNWidgets(2));
    await _shot(tester, '17-shutdown-result');
    await tester.tap(find.text('Close'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Kept off:'), findsOneWidget);
    await _shot(tester, '18-kept-off');
    await tester.tap(find.text('Let them start'));
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await tester.pumpAndSettle();
    expect(d.setRoomPower.last.powerOff, isFalse);
    expect(find.textContaining('Kept off:'), findsNothing);
    await _end(tester);
  });

  testWidgets('teacher: collect the works of a room', (tester) async {
    final (_, _, d) = await _app(tester, admin: false);
    await tester.tap(find.text('Sala 12 · Informatică'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Collect works'));
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await tester.pumpAndSettle();
    final sent = d.commands.single;
    expect(sent.roomId, Int64(10));
    expect(sent.command.hasCollectWorks(), isTrue);
    expect(sent.ttlSeconds, 3600);
    expect(find.text('5 of 8 uploaded (15 files).'), findsOneWidget);
    expect(find.text('3 files uploaded'), findsNWidgets(5));
    expect(find.text('Nobody signed in'), findsOneWidget);
    expect(find.text('Offline, skipped'), findsNWidgets(2));
    await _shot(tester, '19-collect');
    await tester.tap(find.text('Close'));
    await tester.pumpAndSettle();
    await _end(tester);
  });

  testWidgets('teacher: open a link on a room', (tester) async {
    final (_, _, d) = await _app(tester, admin: false);
    await tester.tap(find.text('Sala 12 · Informatică'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Open link'));
    await tester.pumpAndSettle();
    expect(find.text('Open a link on Sala 12 · Informatică'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'file:///etc/passwd');
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    expect(find.text('The link must start with http:// or https://'), findsOneWidget);
    expect(d.commands, isEmpty);
    await tester.enterText(find.byType(TextField), 'ro.wikipedia.org/wiki/Rust');
    await _shot(tester, '20-open-link-ask');
    await tester.tap(find.text('Open'));
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await tester.pumpAndSettle();
    final sent = d.commands.single;
    expect(sent.roomId, Int64(10));
    expect(sent.command.siteOpen.url, 'https://ro.wikipedia.org/wiki/Rust');
    expect(sent.ttlSeconds, 60);
    expect(find.text('Opened on 5 of 8.'), findsOneWidget);
    expect(find.text('Opened'), findsNWidgets(5));
    expect(find.text('Nobody signed in'), findsOneWidget);
    expect(find.text('Offline, skipped'), findsNWidgets(2));
    await _shot(tester, '21-open-link');
    await tester.tap(find.text('Close'));
    await tester.pumpAndSettle();
    await _end(tester);
  });

  testWidgets('admin: update the server and follow it through its restart', (tester) async {
    final (_, _, d) = await _app(tester, admin: true);
    ServerUpdateInfo info(ServerUpdateState s, {String version = '3.0.7', String error = ''}) =>
        ServerUpdateInfo(
          version: version,
          supported: true,
          latest: '3.0.8',
          state: s,
          target: s == ServerUpdateState.SERVER_UPDATE_NONE ? '' : '3.0.8',
          error: error,
        );
    void server(ServerUpdateInfo i) => d.agentUpdate = d.agentUpdate.deepCopy()..server = i;
    Future<void> poll() async {
      await tester.pump(const Duration(seconds: 3));
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
      await tester.pump();
    }

    server(info(ServerUpdateState.SERVER_UPDATE_NONE));
    await tester.tap(find.text('More'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Server settings'));
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await tester.pumpAndSettle();
    expect(find.text('Version 3.0.7'), findsOneWidget);
    expect(find.text('Available: 3.0.8'), findsOneWidget);
    await tester.ensureVisible(find.text('Update the server to 3.0.8'));
    await _shot(tester, '26-server-update');
    await tester.tap(find.text('Update the server to 3.0.8'));
    await tester.pumpAndSettle();
    expect(find.textContaining('the old one comes back by itself'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Update'));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Update to 3.0.8: asked for…'), findsOneWidget);
    expect(find.text('Update the server to 3.0.8'), findsNothing);
    d.serverDown = true;
    await poll();
    expect(find.text('Update to 3.0.8: asked for…'), findsOneWidget);
    d.serverDown = false;
    server(info(ServerUpdateState.SERVER_UPDATE_STARTING));
    await poll();
    expect(find.text('Update to 3.0.8: restarting the server…'), findsOneWidget);
    server(info(ServerUpdateState.SERVER_UPDATE_ROLLED_BACK, error: 'it kept stopping'));
    await poll();
    expect(find.textContaining('the old one is back: it kept stopping'), findsOneWidget);
    expect(find.text('Update the server to 3.0.8'), findsOneWidget);
    await _end(tester);
  });

  testWidgets('admin: an older server shows its install command', (tester) async {
    await _app(tester, admin: true);
    await tester.tap(find.text('More'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Server settings'));
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Command for the server'));
    expect(find.textContaining('install-server.sh | sudo sh'), findsOneWidget);
    await _shot(tester, '27-server-manual');
    await _end(tester);
  });

  testWidgets('admin: update the agents from server settings', (tester) async {
    final (_, _, d) = await _app(tester, admin: true);
    await tester.tap(find.text('More'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Server settings'));
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Agent updates'));
    await tester.pumpAndSettle();
    expect(find.text('Newest release on GitHub: 3.0.1'), findsOneWidget);
    expect(find.text('Agents: 3.0.0 on 9'), findsOneWidget);
    await tester.ensureVisible(find.text('Update all agents to 3.0.1'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Update all agents to 3.0.1'));
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await tester.pumpAndSettle();
    expect(d.agentUpdate.target, '3.0.1');
    expect(find.text('Update all agents to 3.0.1'), findsNothing);
    expect(find.textContaining('Agents are asked to run 3.0.1'), findsOneWidget);
    await _shot(tester, '22-agent-updates');
    await tester.tap(find.text('Stop updating'));
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await tester.pumpAndSettle();
    expect(d.agentUpdate.target, '');
    await _end(tester);
  });

  testWidgets('admin: room, computer, allow, whitelist', (tester) async {
    final (_, _, d) = await _app(tester, admin: true);
    await _shot(tester, '05-admin-rooms');
    await tester.tap(find.text('Sala 12 · Informatică'));
    await tester.pumpAndSettle();
    await _shot(tester, '06-room');
    await tester.tap(find.text('pc-01'));
    await tester.pumpAndSettle();
    expect(find.text('Local whitelist'), findsOneWidget);
    await _shot(tester, '07-computer');
    await tester.tap(find.text('Local whitelist'));
    await tester.pumpAndSettle();
    expect(find.text('scratch.exe'), findsOneWidget);
    await tester.enterText(find.widgetWithText(TextField, 'Add programs'), 'Code.exe, gimp.exe');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    await _shot(tester, '08-whitelist');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(d.setWhitelist.single.apps, ['code.exe', 'gimp.exe', 'notepad.exe', 'scratch.exe']);
    expect(find.textContaining('Waiting for the computer'), findsOneWidget);
    await _end(tester);
  });

  testWidgets('admin: allow a stopped program on its computer', (tester) async {
    final (_, _, d) = await _app(tester, admin: true);
    await tester.tap(find.text('Stopped'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('firefox.exe'));
    await tester.pumpAndSettle();
    expect(find.text('Allow in profile Exam'), findsOneWidget);
    await _shot(tester, '09-allow');
    await tester.tap(find.text('Allow on lab-linux'));
    await tester.pumpAndSettle();
    expect(d.setWhitelist.single.apps, ['firefox.exe', 'notepad.exe', 'scratch.exe']);
    await _end(tester);
  });

  testWidgets('admin: computers, more, profiles, users, enroll', (tester) async {
    await _app(tester, admin: true);
    await tester.tap(find.text('Computers'));
    await tester.pumpAndSettle();
    expect(find.text('lab-linux'), findsOneWidget);
    await _shot(tester, '10-computers');
    await tester.tap(find.text('More'));
    await tester.pumpAndSettle();
    await _shot(tester, '11-more');
    await tester.tap(find.text('Profiles'));
    await tester.pumpAndSettle();
    await _shot(tester, '12-profiles');
    await tester.tap(find.text('Exam'));
    await tester.pumpAndSettle();
    await _shot(tester, '13-profile-edit');
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Users'));
    await tester.pumpAndSettle();
    expect(find.text('prof.ionescu'), findsOneWidget);
    await _shot(tester, '14-users');
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add computers'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Create code'));
    await tester.pumpAndSettle();
    // First the online commands, which download the agent from GitHub.
    expect(find.textContaining("-CertSha256 'e0796b1c"), findsOneWidget);
    expect(find.textContaining('| sudo sh -s -- wss://192.168.1.10:8443'), findsOneWidget);
    expect(find.textContaining('--cert-sha256 e0796b1c'), findsNothing);
    await _shot(tester, '15-enroll');
    // The archive commands are folded.
    // The list builds lazily: scroll until the folded section exists.
    await tester.dragUntilVisible(
      find.text('Without internet: from the unpacked release archive'),
      find.byType(ListView),
      const Offset(0, -300),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Without internet: from the unpacked release archive'));
    await tester.pumpAndSettle();
    expect(find.textContaining('--cert-sha256 e0796b1c'), findsOneWidget);
    await _end(tester);
  });
}
