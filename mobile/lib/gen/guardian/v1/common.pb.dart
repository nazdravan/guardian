// This is a generated file - do not edit.
//
// Generated from guardian/v1/common.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, prefer_relative_imports

import 'dart:core' as $core;

import 'package:fixnum/fixnum.dart' as $fixnum;
import 'package:protobuf/protobuf.dart' as $pb;

import 'common.pbenum.dart';

export 'package:protobuf/protobuf.dart' show GeneratedMessageGenericExtensions;

export 'common.pbenum.dart';

class Profile extends $pb.GeneratedMessage {
  factory Profile({
    $fixnum.Int64? id,
    $core.String? name,
    Mode? mode,
    $core.Iterable<$core.String>? apps,
  }) {
    final result = Profile._();
    if (id != null) result.id = id;
    if (name != null) result.name = name;
    if (mode != null) result.mode = mode;
    if (apps != null) result.apps.addAll(apps);
    return result;
  }

  Profile._();

  factory Profile.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Profile()..mergeFromBuffer(data, registry);
  factory Profile.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Profile()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(_omitMessageNames ? '' : 'Profile',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'guardian.v1'),
      createEmptyInstance: Profile.$_createMessage)
    ..aInt64(1, _omitFieldNames ? '' : 'id')
    ..aOS(2, _omitFieldNames ? '' : 'name')
    ..aE<Mode>(3, _omitFieldNames ? '' : 'mode', enumValues: Mode.values)
    ..pPS(4, _omitFieldNames ? '' : 'apps')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Profile clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Profile copyWith(void Function(Profile) updates) =>
      super.copyWith((message) => updates(message as Profile)) as Profile;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use Profile() / Profile.new instead')
  static Profile create() => Profile._();
  static $pb.GeneratedMessage $_createMessage() => Profile._();
  @$core.override
  Profile createEmptyInstance() => Profile._();
  @$core.pragma('dart2js:noInline')
  static Profile getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<Profile>(Profile.$_createMessage);
  static Profile? _defaultInstance;

  @$pb.TagNumber(1)
  $fixnum.Int64 get id => $_getI64(0);
  @$pb.TagNumber(1)
  set id($fixnum.Int64 value) => $_setInt64(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get name => $_getSZ(1);
  @$pb.TagNumber(2)
  set name($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasName() => $_has(1);
  @$pb.TagNumber(2)
  void clearName() => $_clearField(2);

  @$pb.TagNumber(3)
  Mode get mode => $_getN(2);
  @$pb.TagNumber(3)
  set mode(Mode value) => $_setField(3, value);
  @$pb.TagNumber(3)
  $core.bool hasMode() => $_has(2);
  @$pb.TagNumber(3)
  void clearMode() => $_clearField(3);

  @$pb.TagNumber(4)
  $pb.PbList<$core.String> get apps => $_getList(3);
}

class AgentState extends $pb.GeneratedMessage {
  factory AgentState({
    $fixnum.Int64? version,
    $fixnum.Int64? effectiveProfileId,
    $core.Iterable<Profile>? profiles,
    $fixnum.Int64? roomId,
    $fixnum.Int64? exceptionProfileId,
    $core.bool? powerOff,
  }) {
    final result = AgentState._();
    if (version != null) result.version = version;
    if (effectiveProfileId != null) result.effectiveProfileId = effectiveProfileId;
    if (profiles != null) result.profiles.addAll(profiles);
    if (roomId != null) result.roomId = roomId;
    if (exceptionProfileId != null) result.exceptionProfileId = exceptionProfileId;
    if (powerOff != null) result.powerOff = powerOff;
    return result;
  }

  AgentState._();

  factory AgentState.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      AgentState()..mergeFromBuffer(data, registry);
  factory AgentState.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      AgentState()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(_omitMessageNames ? '' : 'AgentState',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'guardian.v1'),
      createEmptyInstance: AgentState.$_createMessage)
    ..a<$fixnum.Int64>(1, _omitFieldNames ? '' : 'version', $pb.PbFieldType.OU6,
        defaultOrMaker: $fixnum.Int64.ZERO)
    ..aInt64(2, _omitFieldNames ? '' : 'effectiveProfileId')
    ..pPM<Profile>(3, _omitFieldNames ? '' : 'profiles', subBuilder: Profile.$_createMessage)
    ..aInt64(4, _omitFieldNames ? '' : 'roomId')
    ..aInt64(5, _omitFieldNames ? '' : 'exceptionProfileId')
    ..aOB(6, _omitFieldNames ? '' : 'powerOff')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AgentState clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AgentState copyWith(void Function(AgentState) updates) =>
      super.copyWith((message) => updates(message as AgentState)) as AgentState;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use AgentState() / AgentState.new instead')
  static AgentState create() => AgentState._();
  static $pb.GeneratedMessage $_createMessage() => AgentState._();
  @$core.override
  AgentState createEmptyInstance() => AgentState._();
  @$core.pragma('dart2js:noInline')
  static AgentState getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<AgentState>(AgentState.$_createMessage);
  static AgentState? _defaultInstance;

  @$pb.TagNumber(1)
  $fixnum.Int64 get version => $_getI64(0);
  @$pb.TagNumber(1)
  set version($fixnum.Int64 value) => $_setInt64(0, value);
  @$pb.TagNumber(1)
  $core.bool hasVersion() => $_has(0);
  @$pb.TagNumber(1)
  void clearVersion() => $_clearField(1);

  @$pb.TagNumber(2)
  $fixnum.Int64 get effectiveProfileId => $_getI64(1);
  @$pb.TagNumber(2)
  set effectiveProfileId($fixnum.Int64 value) => $_setInt64(1, value);
  @$pb.TagNumber(2)
  $core.bool hasEffectiveProfileId() => $_has(1);
  @$pb.TagNumber(2)
  void clearEffectiveProfileId() => $_clearField(2);

  @$pb.TagNumber(3)
  $pb.PbList<Profile> get profiles => $_getList(2);

  /// 0 = no room.
  @$pb.TagNumber(4)
  $fixnum.Int64 get roomId => $_getI64(3);
  @$pb.TagNumber(4)
  set roomId($fixnum.Int64 value) => $_setInt64(3, value);
  @$pb.TagNumber(4)
  $core.bool hasRoomId() => $_has(3);
  @$pb.TagNumber(4)
  void clearRoomId() => $_clearField(4);

  /// The computer's own profile; 0 = none (local fallback must not override it).
  @$pb.TagNumber(5)
  $fixnum.Int64 get exceptionProfileId => $_getI64(4);
  @$pb.TagNumber(5)
  set exceptionProfileId($fixnum.Int64 value) => $_setInt64(4, value);
  @$pb.TagNumber(5)
  $core.bool hasExceptionProfileId() => $_has(4);
  @$pb.TagNumber(5)
  void clearExceptionProfileId() => $_clearField(5);

  /// Its room is kept off: the agent powers the computer off whenever it gets a
  /// state with this set. Never saved by the agent: without the server it runs.
  @$pb.TagNumber(6)
  $core.bool get powerOff => $_getBF(5);
  @$pb.TagNumber(6)
  set powerOff($core.bool value) => $_setBool(5, value);
  @$pb.TagNumber(6)
  $core.bool hasPowerOff() => $_has(5);
  @$pb.TagNumber(6)
  void clearPowerOff() => $_clearField(6);
}

class MessageCmd extends $pb.GeneratedMessage {
  factory MessageCmd({
    $core.String? title,
    $core.String? text,
  }) {
    final result = MessageCmd._();
    if (title != null) result.title = title;
    if (text != null) result.text = text;
    return result;
  }

  MessageCmd._();

  factory MessageCmd.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      MessageCmd()..mergeFromBuffer(data, registry);
  factory MessageCmd.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      MessageCmd()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(_omitMessageNames ? '' : 'MessageCmd',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'guardian.v1'),
      createEmptyInstance: MessageCmd.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'title')
    ..aOS(2, _omitFieldNames ? '' : 'text')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MessageCmd clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MessageCmd copyWith(void Function(MessageCmd) updates) =>
      super.copyWith((message) => updates(message as MessageCmd)) as MessageCmd;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use MessageCmd() / MessageCmd.new instead')
  static MessageCmd create() => MessageCmd._();
  static $pb.GeneratedMessage $_createMessage() => MessageCmd._();
  @$core.override
  MessageCmd createEmptyInstance() => MessageCmd._();
  @$core.pragma('dart2js:noInline')
  static MessageCmd getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<MessageCmd>(MessageCmd.$_createMessage);
  static MessageCmd? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get title => $_getSZ(0);
  @$pb.TagNumber(1)
  set title($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasTitle() => $_has(0);
  @$pb.TagNumber(1)
  void clearTitle() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get text => $_getSZ(1);
  @$pb.TagNumber(2)
  set text($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasText() => $_has(1);
  @$pb.TagNumber(2)
  void clearText() => $_clearField(2);
}

class ProgramStartCmd extends $pb.GeneratedMessage {
  factory ProgramStartCmd({
    $core.String? path,
    $core.Iterable<$core.String>? args,
  }) {
    final result = ProgramStartCmd._();
    if (path != null) result.path = path;
    if (args != null) result.args.addAll(args);
    return result;
  }

  ProgramStartCmd._();

  factory ProgramStartCmd.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ProgramStartCmd()..mergeFromBuffer(data, registry);
  factory ProgramStartCmd.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ProgramStartCmd()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(_omitMessageNames ? '' : 'ProgramStartCmd',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'guardian.v1'),
      createEmptyInstance: ProgramStartCmd.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'path')
    ..pPS(2, _omitFieldNames ? '' : 'args')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ProgramStartCmd clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ProgramStartCmd copyWith(void Function(ProgramStartCmd) updates) =>
      super.copyWith((message) => updates(message as ProgramStartCmd)) as ProgramStartCmd;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use ProgramStartCmd() / ProgramStartCmd.new instead')
  static ProgramStartCmd create() => ProgramStartCmd._();
  static $pb.GeneratedMessage $_createMessage() => ProgramStartCmd._();
  @$core.override
  ProgramStartCmd createEmptyInstance() => ProgramStartCmd._();
  @$core.pragma('dart2js:noInline')
  static ProgramStartCmd getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ProgramStartCmd>(ProgramStartCmd.$_createMessage);
  static ProgramStartCmd? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get path => $_getSZ(0);
  @$pb.TagNumber(1)
  set path($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasPath() => $_has(0);
  @$pb.TagNumber(1)
  void clearPath() => $_clearField(1);

  @$pb.TagNumber(2)
  $pb.PbList<$core.String> get args => $_getList(1);
}

class SiteOpenCmd extends $pb.GeneratedMessage {
  factory SiteOpenCmd({
    $core.String? url,
  }) {
    final result = SiteOpenCmd._();
    if (url != null) result.url = url;
    return result;
  }

  SiteOpenCmd._();

  factory SiteOpenCmd.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SiteOpenCmd()..mergeFromBuffer(data, registry);
  factory SiteOpenCmd.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SiteOpenCmd()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(_omitMessageNames ? '' : 'SiteOpenCmd',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'guardian.v1'),
      createEmptyInstance: SiteOpenCmd.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'url')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SiteOpenCmd clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SiteOpenCmd copyWith(void Function(SiteOpenCmd) updates) =>
      super.copyWith((message) => updates(message as SiteOpenCmd)) as SiteOpenCmd;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use SiteOpenCmd() / SiteOpenCmd.new instead')
  static SiteOpenCmd create() => SiteOpenCmd._();
  static $pb.GeneratedMessage $_createMessage() => SiteOpenCmd._();
  @$core.override
  SiteOpenCmd createEmptyInstance() => SiteOpenCmd._();
  @$core.pragma('dart2js:noInline')
  static SiteOpenCmd getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SiteOpenCmd>(SiteOpenCmd.$_createMessage);
  static SiteOpenCmd? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get url => $_getSZ(0);
  @$pb.TagNumber(1)
  set url($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasUrl() => $_has(0);
  @$pb.TagNumber(1)
  void clearUrl() => $_clearField(1);
}

class ShutdownCmd extends $pb.GeneratedMessage {
  factory ShutdownCmd({
    $core.int? countdownSeconds,
  }) {
    final result = ShutdownCmd._();
    if (countdownSeconds != null) result.countdownSeconds = countdownSeconds;
    return result;
  }

  ShutdownCmd._();

  factory ShutdownCmd.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ShutdownCmd()..mergeFromBuffer(data, registry);
  factory ShutdownCmd.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ShutdownCmd()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(_omitMessageNames ? '' : 'ShutdownCmd',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'guardian.v1'),
      createEmptyInstance: ShutdownCmd.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'countdownSeconds', fieldType: $pb.PbFieldType.OU3)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ShutdownCmd clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ShutdownCmd copyWith(void Function(ShutdownCmd) updates) =>
      super.copyWith((message) => updates(message as ShutdownCmd)) as ShutdownCmd;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use ShutdownCmd() / ShutdownCmd.new instead')
  static ShutdownCmd create() => ShutdownCmd._();
  static $pb.GeneratedMessage $_createMessage() => ShutdownCmd._();
  @$core.override
  ShutdownCmd createEmptyInstance() => ShutdownCmd._();
  @$core.pragma('dart2js:noInline')
  static ShutdownCmd getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ShutdownCmd>(ShutdownCmd.$_createMessage);
  static ShutdownCmd? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get countdownSeconds => $_getIZ(0);
  @$pb.TagNumber(1)
  set countdownSeconds($core.int value) => $_setUnsignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasCountdownSeconds() => $_has(0);
  @$pb.TagNumber(1)
  void clearCountdownSeconds() => $_clearField(1);
}

class RestartCmd extends $pb.GeneratedMessage {
  factory RestartCmd({
    $core.int? countdownSeconds,
  }) {
    final result = RestartCmd._();
    if (countdownSeconds != null) result.countdownSeconds = countdownSeconds;
    return result;
  }

  RestartCmd._();

  factory RestartCmd.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RestartCmd()..mergeFromBuffer(data, registry);
  factory RestartCmd.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RestartCmd()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(_omitMessageNames ? '' : 'RestartCmd',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'guardian.v1'),
      createEmptyInstance: RestartCmd.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'countdownSeconds', fieldType: $pb.PbFieldType.OU3)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RestartCmd clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RestartCmd copyWith(void Function(RestartCmd) updates) =>
      super.copyWith((message) => updates(message as RestartCmd)) as RestartCmd;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use RestartCmd() / RestartCmd.new instead')
  static RestartCmd create() => RestartCmd._();
  static $pb.GeneratedMessage $_createMessage() => RestartCmd._();
  @$core.override
  RestartCmd createEmptyInstance() => RestartCmd._();
  @$core.pragma('dart2js:noInline')
  static RestartCmd getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<RestartCmd>(RestartCmd.$_createMessage);
  static RestartCmd? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get countdownSeconds => $_getIZ(0);
  @$pb.TagNumber(1)
  set countdownSeconds($core.int value) => $_setUnsignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasCountdownSeconds() => $_has(0);
  @$pb.TagNumber(1)
  void clearCountdownSeconds() => $_clearField(1);
}

/// Upload the Documents folder of the signed-in user to the works storage
/// (only what is new or changed). Needs WorksStorage from the server.
class CollectWorksCmd extends $pb.GeneratedMessage {
  factory CollectWorksCmd() => CollectWorksCmd._();

  CollectWorksCmd._();

  factory CollectWorksCmd.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CollectWorksCmd()..mergeFromBuffer(data, registry);
  factory CollectWorksCmd.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CollectWorksCmd()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(_omitMessageNames ? '' : 'CollectWorksCmd',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'guardian.v1'),
      createEmptyInstance: CollectWorksCmd.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CollectWorksCmd clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CollectWorksCmd copyWith(void Function(CollectWorksCmd) updates) =>
      super.copyWith((message) => updates(message as CollectWorksCmd)) as CollectWorksCmd;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use CollectWorksCmd() / CollectWorksCmd.new instead')
  static CollectWorksCmd create() => CollectWorksCmd._();
  static $pb.GeneratedMessage $_createMessage() => CollectWorksCmd._();
  @$core.override
  CollectWorksCmd createEmptyInstance() => CollectWorksCmd._();
  @$core.pragma('dart2js:noInline')
  static CollectWorksCmd getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CollectWorksCmd>(CollectWorksCmd.$_createMessage);
  static CollectWorksCmd? _defaultInstance;
}

enum Command_Kind { message, programStart, siteOpen, shutdown, restart, collectWorks, notSet }

/// File commands are added in stage 4 as new variants.
class Command extends $pb.GeneratedMessage {
  factory Command({
    MessageCmd? message,
    ProgramStartCmd? programStart,
    SiteOpenCmd? siteOpen,
    ShutdownCmd? shutdown,
    RestartCmd? restart,
    CollectWorksCmd? collectWorks,
  }) {
    final result = Command._();
    if (message != null) result.message = message;
    if (programStart != null) result.programStart = programStart;
    if (siteOpen != null) result.siteOpen = siteOpen;
    if (shutdown != null) result.shutdown = shutdown;
    if (restart != null) result.restart = restart;
    if (collectWorks != null) result.collectWorks = collectWorks;
    return result;
  }

  Command._();

  factory Command.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Command()..mergeFromBuffer(data, registry);
  factory Command.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Command()..mergeFromJson(json, registry);

  static const $core.Map<$core.int, Command_Kind> _Command_KindByTag = {
    1: Command_Kind.message,
    2: Command_Kind.programStart,
    3: Command_Kind.siteOpen,
    4: Command_Kind.shutdown,
    5: Command_Kind.restart,
    6: Command_Kind.collectWorks,
    0: Command_Kind.notSet
  };
  static final $pb.BuilderInfo _i = $pb.BuilderInfo(_omitMessageNames ? '' : 'Command',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'guardian.v1'),
      createEmptyInstance: Command.$_createMessage)
    ..oo(0, [1, 2, 3, 4, 5, 6])
    ..aOM<MessageCmd>(1, _omitFieldNames ? '' : 'message', subBuilder: MessageCmd.$_createMessage)
    ..aOM<ProgramStartCmd>(2, _omitFieldNames ? '' : 'programStart',
        subBuilder: ProgramStartCmd.$_createMessage)
    ..aOM<SiteOpenCmd>(3, _omitFieldNames ? '' : 'siteOpen',
        subBuilder: SiteOpenCmd.$_createMessage)
    ..aOM<ShutdownCmd>(4, _omitFieldNames ? '' : 'shutdown',
        subBuilder: ShutdownCmd.$_createMessage)
    ..aOM<RestartCmd>(5, _omitFieldNames ? '' : 'restart', subBuilder: RestartCmd.$_createMessage)
    ..aOM<CollectWorksCmd>(6, _omitFieldNames ? '' : 'collectWorks',
        subBuilder: CollectWorksCmd.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Command clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Command copyWith(void Function(Command) updates) =>
      super.copyWith((message) => updates(message as Command)) as Command;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use Command() / Command.new instead')
  static Command create() => Command._();
  static $pb.GeneratedMessage $_createMessage() => Command._();
  @$core.override
  Command createEmptyInstance() => Command._();
  @$core.pragma('dart2js:noInline')
  static Command getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<Command>(Command.$_createMessage);
  static Command? _defaultInstance;

  @$pb.TagNumber(1)
  @$pb.TagNumber(2)
  @$pb.TagNumber(3)
  @$pb.TagNumber(4)
  @$pb.TagNumber(5)
  @$pb.TagNumber(6)
  Command_Kind whichKind() => _Command_KindByTag[$_whichOneof(0)]!;
  @$pb.TagNumber(1)
  @$pb.TagNumber(2)
  @$pb.TagNumber(3)
  @$pb.TagNumber(4)
  @$pb.TagNumber(5)
  @$pb.TagNumber(6)
  void clearKind() => $_clearField($_whichOneof(0));

  @$pb.TagNumber(1)
  MessageCmd get message => $_getN(0);
  @$pb.TagNumber(1)
  set message(MessageCmd value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasMessage() => $_has(0);
  @$pb.TagNumber(1)
  void clearMessage() => $_clearField(1);
  @$pb.TagNumber(1)
  MessageCmd ensureMessage() => $_ensure(0);

  @$pb.TagNumber(2)
  ProgramStartCmd get programStart => $_getN(1);
  @$pb.TagNumber(2)
  set programStart(ProgramStartCmd value) => $_setField(2, value);
  @$pb.TagNumber(2)
  $core.bool hasProgramStart() => $_has(1);
  @$pb.TagNumber(2)
  void clearProgramStart() => $_clearField(2);
  @$pb.TagNumber(2)
  ProgramStartCmd ensureProgramStart() => $_ensure(1);

  @$pb.TagNumber(3)
  SiteOpenCmd get siteOpen => $_getN(2);
  @$pb.TagNumber(3)
  set siteOpen(SiteOpenCmd value) => $_setField(3, value);
  @$pb.TagNumber(3)
  $core.bool hasSiteOpen() => $_has(2);
  @$pb.TagNumber(3)
  void clearSiteOpen() => $_clearField(3);
  @$pb.TagNumber(3)
  SiteOpenCmd ensureSiteOpen() => $_ensure(2);

  @$pb.TagNumber(4)
  ShutdownCmd get shutdown => $_getN(3);
  @$pb.TagNumber(4)
  set shutdown(ShutdownCmd value) => $_setField(4, value);
  @$pb.TagNumber(4)
  $core.bool hasShutdown() => $_has(3);
  @$pb.TagNumber(4)
  void clearShutdown() => $_clearField(4);
  @$pb.TagNumber(4)
  ShutdownCmd ensureShutdown() => $_ensure(3);

  @$pb.TagNumber(5)
  RestartCmd get restart => $_getN(4);
  @$pb.TagNumber(5)
  set restart(RestartCmd value) => $_setField(5, value);
  @$pb.TagNumber(5)
  $core.bool hasRestart() => $_has(4);
  @$pb.TagNumber(5)
  void clearRestart() => $_clearField(5);
  @$pb.TagNumber(5)
  RestartCmd ensureRestart() => $_ensure(4);

  @$pb.TagNumber(6)
  CollectWorksCmd get collectWorks => $_getN(5);
  @$pb.TagNumber(6)
  set collectWorks(CollectWorksCmd value) => $_setField(6, value);
  @$pb.TagNumber(6)
  $core.bool hasCollectWorks() => $_has(5);
  @$pb.TagNumber(6)
  void clearCollectWorks() => $_clearField(6);
  @$pb.TagNumber(6)
  CollectWorksCmd ensureCollectWorks() => $_ensure(5);
}

class CommandEnvelope extends $pb.GeneratedMessage {
  factory CommandEnvelope({
    $core.String? id,
    $fixnum.Int64? expiresAtUnix,
    Command? command,
  }) {
    final result = CommandEnvelope._();
    if (id != null) result.id = id;
    if (expiresAtUnix != null) result.expiresAtUnix = expiresAtUnix;
    if (command != null) result.command = command;
    return result;
  }

  CommandEnvelope._();

  factory CommandEnvelope.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CommandEnvelope()..mergeFromBuffer(data, registry);
  factory CommandEnvelope.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CommandEnvelope()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(_omitMessageNames ? '' : 'CommandEnvelope',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'guardian.v1'),
      createEmptyInstance: CommandEnvelope.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..aInt64(2, _omitFieldNames ? '' : 'expiresAtUnix')
    ..aOM<Command>(3, _omitFieldNames ? '' : 'command', subBuilder: Command.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CommandEnvelope clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CommandEnvelope copyWith(void Function(CommandEnvelope) updates) =>
      super.copyWith((message) => updates(message as CommandEnvelope)) as CommandEnvelope;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use CommandEnvelope() / CommandEnvelope.new instead')
  static CommandEnvelope create() => CommandEnvelope._();
  static $pb.GeneratedMessage $_createMessage() => CommandEnvelope._();
  @$core.override
  CommandEnvelope createEmptyInstance() => CommandEnvelope._();
  @$core.pragma('dart2js:noInline')
  static CommandEnvelope getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CommandEnvelope>(CommandEnvelope.$_createMessage);
  static CommandEnvelope? _defaultInstance;

  /// UUID.
  @$pb.TagNumber(1)
  $core.String get id => $_getSZ(0);
  @$pb.TagNumber(1)
  set id($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);

  @$pb.TagNumber(2)
  $fixnum.Int64 get expiresAtUnix => $_getI64(1);
  @$pb.TagNumber(2)
  set expiresAtUnix($fixnum.Int64 value) => $_setInt64(1, value);
  @$pb.TagNumber(2)
  $core.bool hasExpiresAtUnix() => $_has(1);
  @$pb.TagNumber(2)
  void clearExpiresAtUnix() => $_clearField(2);

  @$pb.TagNumber(3)
  Command get command => $_getN(2);
  @$pb.TagNumber(3)
  set command(Command value) => $_setField(3, value);
  @$pb.TagNumber(3)
  $core.bool hasCommand() => $_has(2);
  @$pb.TagNumber(3)
  void clearCommand() => $_clearField(3);
  @$pb.TagNumber(3)
  Command ensureCommand() => $_ensure(2);
}

class CommandResult extends $pb.GeneratedMessage {
  factory CommandResult({
    $core.String? commandId,
    ResultStatus? status,
    $core.String? detail,
  }) {
    final result = CommandResult._();
    if (commandId != null) result.commandId = commandId;
    if (status != null) result.status = status;
    if (detail != null) result.detail = detail;
    return result;
  }

  CommandResult._();

  factory CommandResult.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CommandResult()..mergeFromBuffer(data, registry);
  factory CommandResult.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CommandResult()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(_omitMessageNames ? '' : 'CommandResult',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'guardian.v1'),
      createEmptyInstance: CommandResult.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'commandId')
    ..aE<ResultStatus>(2, _omitFieldNames ? '' : 'status', enumValues: ResultStatus.values)
    ..aOS(3, _omitFieldNames ? '' : 'detail')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CommandResult clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CommandResult copyWith(void Function(CommandResult) updates) =>
      super.copyWith((message) => updates(message as CommandResult)) as CommandResult;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use CommandResult() / CommandResult.new instead')
  static CommandResult create() => CommandResult._();
  static $pb.GeneratedMessage $_createMessage() => CommandResult._();
  @$core.override
  CommandResult createEmptyInstance() => CommandResult._();
  @$core.pragma('dart2js:noInline')
  static CommandResult getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CommandResult>(CommandResult.$_createMessage);
  static CommandResult? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get commandId => $_getSZ(0);
  @$pb.TagNumber(1)
  set commandId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasCommandId() => $_has(0);
  @$pb.TagNumber(1)
  void clearCommandId() => $_clearField(1);

  @$pb.TagNumber(2)
  ResultStatus get status => $_getN(1);
  @$pb.TagNumber(2)
  set status(ResultStatus value) => $_setField(2, value);
  @$pb.TagNumber(2)
  $core.bool hasStatus() => $_has(1);
  @$pb.TagNumber(2)
  void clearStatus() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get detail => $_getSZ(2);
  @$pb.TagNumber(3)
  set detail($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasDetail() => $_has(2);
  @$pb.TagNumber(3)
  void clearDetail() => $_clearField(3);
}

const $core.bool _omitFieldNames = $core.bool.fromEnvironment('protobuf.omit_field_names');
const $core.bool _omitMessageNames = $core.bool.fromEnvironment('protobuf.omit_message_names');
