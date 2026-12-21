// Against a real guardian-server (skipped without one):
//   guardian-server --data-dir /tmp/g --listen 127.0.0.1:18443
//   GUARDIAN_TEST_SERVER=127.0.0.1:18443 GUARDIAN_TEST_CODE=<bootstrap code> flutter test test/live_server_test.dart
// The code is used only when the server has no user yet (admin / admin-password-1).
import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:procsentinel_mobile/api/client.dart';
import 'package:procsentinel_mobile/api/tls.dart';
import 'package:procsentinel_mobile/logic/rules.dart';

void main() {
  final server = Platform.environment['GUARDIAN_TEST_SERVER'];
  final code = Platform.environment['GUARDIAN_TEST_CODE'] ?? '';
  final skip = server == null ? 'GUARDIAN_TEST_SERVER not set' : null;

  test(
    'pin, sign-in, Watch and the admin calls',
    () async {
      final addr = ServerAddress.parse(server!)!;
      final probe = await probeCertificate(addr.host, addr.port);
      expect(probe.trustedBySystem, isFalse);
      expect(probe.sha256, hasLength(64));

      // A wrong pin is refused and named.
      final bad = GuardianApi(addr, '0' * 64);
      await expectLater(
        bad.auth.login(
          LoginRequest(login: 'x', password: 'y'),
          options: GuardianApi.unary,
        ),
        throwsA(isA<GrpcError>()),
      );
      expect(bad.pinMismatch, probe.sha256);
      expect(describeError(GrpcError.unavailable(), api: bad), contains('fingerprint'));
      await bad.close();

      final api = GuardianApi(addr, probe.sha256);
      LoginResponse r;
      try {
        r = await api.auth.init(
          InitRequest(bootstrapCode: code, login: 'admin', password: 'admin-password-1'),
          options: GuardianApi.unary,
        );
      } on GrpcError {
        r = await api.auth.login(
          LoginRequest(login: 'admin', password: 'admin-password-1'),
          options: GuardianApi.unary,
        );
      }
      expect(r.user.role, Role.ROLE_ADMIN);
      api.token = r.token;
      expect((await api.auth.whoAmI(Empty(), options: GuardianApi.unary)).login, 'admin');

      // Watch: the snapshot first, then a room created meanwhile.
      final events = StreamIterator(api.watch.watch(Empty()));
      expect(await events.moveNext(), isTrue);
      expect(events.current.whichEvent(), WatchEvent_Event.snapshot);
      final profiles = events.current.snapshot.profiles;
      expect(profiles.map((p) => p.name), containsAll(['Liber', 'Lecție', 'Examen']));

      final name = 'Sala ${DateTime.now().millisecondsSinceEpoch}';
      final room = await api.admin.createRoom(
        CreateRoomRequest(name: name),
        options: GuardianApi.unary,
      );
      final exam = profiles.firstWhere((p) => p.mode == Mode.MODE_WHITELIST);
      final set = await api.control.setRoomProfile(
        SetRoomProfileRequest(roomId: room.id, profileId: exam.id),
        options: GuardianApi.unary,
      );
      expect(set.activeProfileId, exam.id);
      Room? seen;
      while (seen == null || seen.activeProfileId != exam.id) {
        expect(await events.moveNext().timeout(const Duration(seconds: 5)), isTrue);
        if (events.current.whichEvent() == WatchEvent_Event.room &&
            events.current.room.id == room.id) {
          seen = events.current.room;
        }
      }
      await events.cancel();

      // "Allow in profile" round trip.
      final app = 'app-${DateTime.now().millisecondsSinceEpoch}.exe';
      final plan = profilePlan(exam, app);
      expect(plan, isA<ProfileSet>());
      final saved = await api.admin.updateProfile(
        Profile(id: exam.id, name: exam.name, mode: exam.mode, apps: (plan as ProfileSet).apps),
        options: GuardianApi.unary,
      );
      expect(saved.apps, contains(app));

      final kills = await api.control.listKills(
        ListKillsRequest(limit: 10),
        options: GuardianApi.unary,
      );
      expect(kills.kills, isEmpty);
      await expectLater(
        api.admin.getLocalWhitelist(
          ComputerIdRequest(id: Int64(424242)),
          options: GuardianApi.unary,
        ),
        throwsA(isA<GrpcError>().having((e) => e.code, 'code', StatusCode.notFound)),
      );
      final code2 = await api.admin.createEnrollCode(
        CreateEnrollCodeRequest(
          kind: EnrollCodeKind.ENROLL_AGENT,
          roomId: room.id,
          maxUses: 50,
          ttlSeconds: 86400,
        ),
        options: GuardianApi.unary,
      );
      expect(code2.code, isNotEmpty);

      await api.admin.deleteRoom(IdRequest(id: room.id), options: GuardianApi.unary);
      await api.auth.logout(Empty(), options: GuardianApi.unary);
      await expectLater(
        api.auth.whoAmI(Empty(), options: GuardianApi.unary),
        throwsA(predicate((e) => isUnauthenticated(e!))),
      );
      await api.close();
    },
    skip: skip,
    timeout: const Timeout(Duration(seconds: 60)),
  );
}
