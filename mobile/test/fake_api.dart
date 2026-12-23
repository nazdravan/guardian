// A GuardianApi whose four services answer from memory, for UI tests. The
// channel is never used (it connects only on a call).
import 'dart:async';

import 'package:async/async.dart';
import 'package:grpc/grpc.dart';
import 'package:guardian_mobile/api/client.dart';
import 'package:guardian_mobile/logic/rules.dart';

class FakeFuture<R> extends DelegatingFuture<R> implements ResponseFuture<R> {
  FakeFuture(R value) : super(Future.value(value));
  FakeFuture.error(Object e) : super(Future.error(e));

  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

class FakeStream<R> extends StreamView<R> implements ResponseStream<R> {
  FakeStream(super.stream);

  @override
  ResponseFuture<R> get single => throw UnimplementedError();

  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

/// The school of the screenshots.
class FakeData {
  final profiles = [
    Profile(id: Int64(1), name: 'Free', mode: Mode.MODE_FREE),
    Profile(
      id: Int64(2),
      name: 'Lesson',
      mode: Mode.MODE_BLACKLIST,
      apps: ['steam.exe', 'discord.exe', 'roblox.exe'],
    ),
    Profile(
      id: Int64(3),
      name: 'Exam',
      mode: Mode.MODE_WHITELIST,
      apps: ['winword.exe', 'excel.exe', 'calc.exe'],
    ),
  ];
  final rooms = [
    Room(id: Int64(10), name: 'Sala 12 · Informatică', activeProfileId: Int64(2)),
    Room(id: Int64(11), name: 'Sala 14', activeProfileId: Int64(3)),
  ];
  late final computers = [
    for (var i = 1; i <= 8; i++)
      Computer(
        id: Int64(100 + i),
        name: 'pc-0$i',
        hostname: 'PC-0$i',
        os: 'Windows 11 Pro 24H2',
        agentVersion: '3.0.0',
        roomId: Int64(10),
        online: i <= 6,
        lastSeenUnix: Int64(_now - (i <= 6 ? 0 : 3600 * i)),
        effectiveProfileId: Int64(i == 3 ? 3 : 2),
        exceptionProfileId: Int64(i == 3 ? 3 : 0),
        lanAddresses: ['192.168.1.${100 + i}'],
      ),
    Computer(
      id: Int64(201),
      name: 'lab-linux',
      hostname: 'lab-linux',
      os: 'Linux (Fedora 43)',
      agentVersion: '3.0.0',
      roomId: Int64(11),
      online: true,
      effectiveProfileId: Int64(3),
    ),
  ];

  static final _now = DateTime.now().millisecondsSinceEpoch ~/ 1000;

  var agentUpdate = AgentUpdateInfo(latest: '3.0.1', checkedAtUnix: Int64(1));

  /// The server is restarting: `getAgentUpdate` fails.
  bool serverDown = false;

  late final kills = [
    for (final (ago, pc, name, user, n) in [
      (120, 101, 'steam.exe', 'elev1', 3),
      (400, 102, 'discord.exe', 'elev2', 1),
      (900, 201, 'firefox.exe', 'student', 2),
      (3000, 104, 'roblox.exe', 'elev4', 7),
      (90000, 101, 'steam.exe', 'elev1', 1),
    ])
      Kill(
        computerId: Int64(pc),
        minuteUnix: Int64((_now - ago) ~/ 60 * 60),
        name: name,
        user: user,
        count: n,
      ),
  ];

  late final users = [
    User(id: Int64(1), login: 'admin', role: Role.ROLE_ADMIN, active: true),
    User(
      id: Int64(2),
      login: 'prof.ionescu',
      role: Role.ROLE_TEACHER,
      active: true,
      roomIds: [Int64(10)],
    ),
    User(id: Int64(3), login: 'prof.popa', role: Role.ROLE_TEACHER, active: false),
  ];

  final whitelist = LocalWhitelistInfo(
    computerId: Int64(101),
    reported: true,
    apps: ['notepad.exe', 'scratch.exe'],
    reportedAtUnix: Int64(DateTime.now().millisecondsSinceEpoch ~/ 1000 - 300),
    online: true,
    editableNow: true,
  );

  final setRoomProfile = <SetRoomProfileRequest>[];
  final setWhitelist = <SetLocalWhitelistRequest>[];
  final commands = <SendCommandRequest>[];
  final setRoomPower = <SetRoomPowerRequest>[];
}

class _Auth extends AuthClient {
  _Auth(super.channel, this.d, this.me);
  final FakeData d;
  final User me;

  @override
  ResponseFuture<User> whoAmI(Empty request, {CallOptions? options}) => FakeFuture(me);

  @override
  ResponseFuture<LoginResponse> login(LoginRequest request, {CallOptions? options}) =>
      request.password == 'good-password'
      ? FakeFuture(LoginResponse(token: 't', user: me))
      : FakeFuture.error(GrpcError.unauthenticated('invalid login'));

  @override
  ResponseFuture<Empty> logout(Empty request, {CallOptions? options}) => FakeFuture(Empty());
}

class _Watch extends WatchClient {
  _Watch(super.channel, this.d);
  final FakeData d;
  final controller = StreamController<WatchEvent>();

  @override
  ResponseStream<WatchEvent> watch(Empty request, {CallOptions? options}) {
    controller.add(
      WatchEvent(
        snapshot: Snapshot(rooms: d.rooms, computers: d.computers, profiles: d.profiles),
      ),
    );
    return FakeStream(controller.stream);
  }
}

class _Control extends ControlClient {
  _Control(super.channel, this.d);
  final FakeData d;

  @override
  ResponseFuture<KillList> listKills(ListKillsRequest request, {CallOptions? options}) =>
      FakeFuture(
        KillList(
          kills: d.kills.where(
            (k) => request.computerId == 0 || k.computerId == request.computerId,
          ),
        ),
      );

  @override
  ResponseFuture<Room> setRoomProfile(SetRoomProfileRequest request, {CallOptions? options}) {
    d.setRoomProfile.add(request);
    final r = d.rooms.firstWhere((r) => r.id == request.roomId);
    return FakeFuture(Room(id: r.id, name: r.name, activeProfileId: request.profileId));
  }

  @override
  ResponseFuture<Room> setRoomPower(SetRoomPowerRequest request, {CallOptions? options}) {
    d.setRoomPower.add(request);
    final i = d.rooms.indexWhere((r) => r.id == request.roomId);
    d.rooms[i] = d.rooms[i].deepCopy()..powerOff = request.powerOff;
    return FakeFuture(d.rooms[i]);
  }

  /// Online computers of the room shut down; offline ones stay pending.
  @override
  ResponseFuture<SendCommandResponse> sendCommand(
    SendCommandRequest request, {
    CallOptions? options,
  }) {
    d.commands.add(request);
    return FakeFuture(SendCommandResponse(commandId: 'cmd-${d.commands.length}'));
  }

  @override
  ResponseFuture<CommandStatus> getCommand(GetCommandRequest request, {CallOptions? options}) {
    final sent = d.commands[int.parse(request.commandId.split('-').last) - 1];
    return FakeFuture(
      CommandStatus(
        commandId: request.commandId,
        command: sent.command,
        results: [
          for (final c in d.computers.where((c) => c.roomId == sent.roomId))
            ComputerResult(
              computerId: c.id,
              status: !c.online
                  ? ResultStatus.RESULT_PENDING
                  : c.name == 'pc-02'
                  ? (sent.command.hasCollectWorks() || sent.command.hasSiteOpen()
                        ? ResultStatus.RESULT_NO_USER
                        : ResultStatus.RESULT_UNSUPPORTED)
                  : ResultStatus.RESULT_OK,
              detail: sent.command.hasCollectWorks() && c.online && c.name != 'pc-02'
                  ? '3 files uploaded'
                  : '',
            ),
        ],
      ),
    );
  }
}

class _Admin extends AdminClient {
  _Admin(super.channel, this.d);
  final FakeData d;

  @override
  ResponseFuture<ProfileList> listProfiles(Empty request, {CallOptions? options}) =>
      FakeFuture(ProfileList(profiles: d.profiles));

  @override
  ResponseFuture<AgentUpdateInfo> getAgentUpdate(Empty request, {CallOptions? options}) =>
      d.serverDown
      ? FakeFuture.error(const GrpcError.unavailable('restarting'))
      : FakeFuture(d.agentUpdate);

  @override
  ResponseFuture<AgentUpdateInfo> updateServer(
    UpdateServerRequest request, {
    CallOptions? options,
  }) {
    d.agentUpdate = d.agentUpdate.deepCopy()
      ..server = (d.agentUpdate.server.deepCopy()
        ..state = ServerUpdateState.SERVER_UPDATE_REQUESTED
        ..target = request.version);
    return FakeFuture(d.agentUpdate);
  }

  @override
  ResponseFuture<AgentUpdateInfo> checkAgentUpdate(Empty request, {CallOptions? options}) =>
      FakeFuture(d.agentUpdate);

  @override
  ResponseFuture<AgentUpdateInfo> setAgentUpdate(
    SetAgentUpdateRequest request, {
    CallOptions? options,
  }) {
    d.agentUpdate = AgentUpdateInfo(
      latest: d.agentUpdate.latest,
      checkedAtUnix: d.agentUpdate.checkedAtUnix,
      target: request.version,
    );
    return FakeFuture(d.agentUpdate);
  }

  @override
  ResponseFuture<Settings> getSettings(Empty request, {CallOptions? options}) =>
      FakeFuture(Settings(defaultProfileId: Int64(2), retentionDays: 90));

  @override
  ResponseFuture<UserList> listUsers(Empty request, {CallOptions? options}) =>
      FakeFuture(UserList(users: d.users));

  @override
  ResponseFuture<LocalWhitelistInfo> getLocalWhitelist(
    ComputerIdRequest request, {
    CallOptions? options,
  }) => FakeFuture(d.whitelist);

  @override
  ResponseFuture<LocalWhitelistInfo> setLocalWhitelist(
    SetLocalWhitelistRequest request, {
    CallOptions? options,
  }) {
    d.setWhitelist.add(request);
    return FakeFuture(
      LocalWhitelistInfo(
        computerId: request.computerId,
        reported: true,
        apps: d.whitelist.apps,
        pending: true,
        pendingApps: request.apps,
        online: true,
        editableNow: true,
      ),
    );
  }

  @override
  ResponseFuture<EnrollCode> createEnrollCode(
    CreateEnrollCodeRequest request, {
    CallOptions? options,
  }) => FakeFuture(
    EnrollCode(
      code: 'K7QM-2XRA-9PLD',
      kind: request.kind,
      roomId: request.roomId,
      maxUses: request.maxUses,
      expiresAtUnix: Int64(DateTime.now().millisecondsSinceEpoch ~/ 1000 + request.ttlSeconds),
    ),
  );

  @override
  ResponseFuture<ConsoleList> listConsoles(Empty request, {CallOptions? options}) =>
      FakeFuture(ConsoleList());
}

GuardianApi fakeApi(ServerAddress a, String? pin, FakeData d, User me) {
  final api = GuardianApi(a, pin, token: 't');
  api.auth = _Auth(api.channel, d, me);
  api.watch = _Watch(api.channel, d);
  api.control = _Control(api.channel, d);
  api.admin = _Admin(api.channel, d);
  return api;
}
