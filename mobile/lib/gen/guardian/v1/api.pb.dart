// This is a generated file - do not edit.
//
// Generated from guardian/v1/api.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, prefer_relative_imports

import 'dart:core' as $core;

import 'package:fixnum/fixnum.dart' as $fixnum;
import 'package:protobuf/protobuf.dart' as $pb;

import 'api.pbenum.dart';
import 'common.pb.dart' as $1;

export 'package:protobuf/protobuf.dart' show GeneratedMessageGenericExtensions;

export 'api.pbenum.dart';

class Empty extends $pb.GeneratedMessage {
  factory Empty() => Empty._();

  Empty._();

  factory Empty.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Empty()..mergeFromBuffer(data, registry);
  factory Empty.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Empty()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(_omitMessageNames ? '' : 'Empty',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'guardian.v1'),
      createEmptyInstance: Empty.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Empty clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Empty copyWith(void Function(Empty) updates) =>
      super.copyWith((message) => updates(message as Empty)) as Empty;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use Empty() / Empty.new instead')
  static Empty create() => Empty._();
  static $pb.GeneratedMessage $_createMessage() => Empty._();
  @$core.override
  Empty createEmptyInstance() => Empty._();
  @$core.pragma('dart2js:noInline')
  static Empty getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<Empty>(Empty.$_createMessage);
  static Empty? _defaultInstance;
}

class IdRequest extends $pb.GeneratedMessage {
  factory IdRequest({
    $fixnum.Int64? id,
  }) {
    final result = IdRequest._();
    if (id != null) result.id = id;
    return result;
  }

  IdRequest._();

  factory IdRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      IdRequest()..mergeFromBuffer(data, registry);
  factory IdRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      IdRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(_omitMessageNames ? '' : 'IdRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'guardian.v1'),
      createEmptyInstance: IdRequest.$_createMessage)
    ..aInt64(1, _omitFieldNames ? '' : 'id')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  IdRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  IdRequest copyWith(void Function(IdRequest) updates) =>
      super.copyWith((message) => updates(message as IdRequest)) as IdRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use IdRequest() / IdRequest.new instead')
  static IdRequest create() => IdRequest._();
  static $pb.GeneratedMessage $_createMessage() => IdRequest._();
  @$core.override
  IdRequest createEmptyInstance() => IdRequest._();
  @$core.pragma('dart2js:noInline')
  static IdRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<IdRequest>(IdRequest.$_createMessage);
  static IdRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $fixnum.Int64 get id => $_getI64(0);
  @$pb.TagNumber(1)
  set id($fixnum.Int64 value) => $_setInt64(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);
}

class InitRequest extends $pb.GeneratedMessage {
  factory InitRequest({
    $core.String? bootstrapCode,
    $core.String? login,
    $core.String? password,
  }) {
    final result = InitRequest._();
    if (bootstrapCode != null) result.bootstrapCode = bootstrapCode;
    if (login != null) result.login = login;
    if (password != null) result.password = password;
    return result;
  }

  InitRequest._();

  factory InitRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      InitRequest()..mergeFromBuffer(data, registry);
  factory InitRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      InitRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(_omitMessageNames ? '' : 'InitRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'guardian.v1'),
      createEmptyInstance: InitRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'bootstrapCode')
    ..aOS(2, _omitFieldNames ? '' : 'login')
    ..aOS(3, _omitFieldNames ? '' : 'password')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  InitRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  InitRequest copyWith(void Function(InitRequest) updates) =>
      super.copyWith((message) => updates(message as InitRequest)) as InitRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use InitRequest() / InitRequest.new instead')
  static InitRequest create() => InitRequest._();
  static $pb.GeneratedMessage $_createMessage() => InitRequest._();
  @$core.override
  InitRequest createEmptyInstance() => InitRequest._();
  @$core.pragma('dart2js:noInline')
  static InitRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<InitRequest>(InitRequest.$_createMessage);
  static InitRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get bootstrapCode => $_getSZ(0);
  @$pb.TagNumber(1)
  set bootstrapCode($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasBootstrapCode() => $_has(0);
  @$pb.TagNumber(1)
  void clearBootstrapCode() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get login => $_getSZ(1);
  @$pb.TagNumber(2)
  set login($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasLogin() => $_has(1);
  @$pb.TagNumber(2)
  void clearLogin() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get password => $_getSZ(2);
  @$pb.TagNumber(3)
  set password($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasPassword() => $_has(2);
  @$pb.TagNumber(3)
  void clearPassword() => $_clearField(3);
}

class LoginRequest extends $pb.GeneratedMessage {
  factory LoginRequest({
    $core.String? login,
    $core.String? password,
  }) {
    final result = LoginRequest._();
    if (login != null) result.login = login;
    if (password != null) result.password = password;
    return result;
  }

  LoginRequest._();

  factory LoginRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      LoginRequest()..mergeFromBuffer(data, registry);
  factory LoginRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      LoginRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(_omitMessageNames ? '' : 'LoginRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'guardian.v1'),
      createEmptyInstance: LoginRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'login')
    ..aOS(2, _omitFieldNames ? '' : 'password')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  LoginRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  LoginRequest copyWith(void Function(LoginRequest) updates) =>
      super.copyWith((message) => updates(message as LoginRequest)) as LoginRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use LoginRequest() / LoginRequest.new instead')
  static LoginRequest create() => LoginRequest._();
  static $pb.GeneratedMessage $_createMessage() => LoginRequest._();
  @$core.override
  LoginRequest createEmptyInstance() => LoginRequest._();
  @$core.pragma('dart2js:noInline')
  static LoginRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<LoginRequest>(LoginRequest.$_createMessage);
  static LoginRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get login => $_getSZ(0);
  @$pb.TagNumber(1)
  set login($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasLogin() => $_has(0);
  @$pb.TagNumber(1)
  void clearLogin() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get password => $_getSZ(1);
  @$pb.TagNumber(2)
  set password($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasPassword() => $_has(1);
  @$pb.TagNumber(2)
  void clearPassword() => $_clearField(2);
}

class LoginResponse extends $pb.GeneratedMessage {
  factory LoginResponse({
    $core.String? token,
    $fixnum.Int64? expiresAtUnix,
    User? user,
  }) {
    final result = LoginResponse._();
    if (token != null) result.token = token;
    if (expiresAtUnix != null) result.expiresAtUnix = expiresAtUnix;
    if (user != null) result.user = user;
    return result;
  }

  LoginResponse._();

  factory LoginResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      LoginResponse()..mergeFromBuffer(data, registry);
  factory LoginResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      LoginResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(_omitMessageNames ? '' : 'LoginResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'guardian.v1'),
      createEmptyInstance: LoginResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'token')
    ..aInt64(2, _omitFieldNames ? '' : 'expiresAtUnix')
    ..aOM<User>(3, _omitFieldNames ? '' : 'user', subBuilder: User.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  LoginResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  LoginResponse copyWith(void Function(LoginResponse) updates) =>
      super.copyWith((message) => updates(message as LoginResponse)) as LoginResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use LoginResponse() / LoginResponse.new instead')
  static LoginResponse create() => LoginResponse._();
  static $pb.GeneratedMessage $_createMessage() => LoginResponse._();
  @$core.override
  LoginResponse createEmptyInstance() => LoginResponse._();
  @$core.pragma('dart2js:noInline')
  static LoginResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<LoginResponse>(LoginResponse.$_createMessage);
  static LoginResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get token => $_getSZ(0);
  @$pb.TagNumber(1)
  set token($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasToken() => $_has(0);
  @$pb.TagNumber(1)
  void clearToken() => $_clearField(1);

  @$pb.TagNumber(2)
  $fixnum.Int64 get expiresAtUnix => $_getI64(1);
  @$pb.TagNumber(2)
  set expiresAtUnix($fixnum.Int64 value) => $_setInt64(1, value);
  @$pb.TagNumber(2)
  $core.bool hasExpiresAtUnix() => $_has(1);
  @$pb.TagNumber(2)
  void clearExpiresAtUnix() => $_clearField(2);

  @$pb.TagNumber(3)
  User get user => $_getN(2);
  @$pb.TagNumber(3)
  set user(User value) => $_setField(3, value);
  @$pb.TagNumber(3)
  $core.bool hasUser() => $_has(2);
  @$pb.TagNumber(3)
  void clearUser() => $_clearField(3);
  @$pb.TagNumber(3)
  User ensureUser() => $_ensure(2);
}

class ChangePasswordRequest extends $pb.GeneratedMessage {
  factory ChangePasswordRequest({
    $core.String? oldPassword,
    $core.String? newPassword,
  }) {
    final result = ChangePasswordRequest._();
    if (oldPassword != null) result.oldPassword = oldPassword;
    if (newPassword != null) result.newPassword = newPassword;
    return result;
  }

  ChangePasswordRequest._();

  factory ChangePasswordRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ChangePasswordRequest()..mergeFromBuffer(data, registry);
  factory ChangePasswordRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ChangePasswordRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ChangePasswordRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'guardian.v1'),
      createEmptyInstance: ChangePasswordRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'oldPassword')
    ..aOS(2, _omitFieldNames ? '' : 'newPassword')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ChangePasswordRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ChangePasswordRequest copyWith(void Function(ChangePasswordRequest) updates) =>
      super.copyWith((message) => updates(message as ChangePasswordRequest))
          as ChangePasswordRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use ChangePasswordRequest() / ChangePasswordRequest.new instead')
  static ChangePasswordRequest create() => ChangePasswordRequest._();
  static $pb.GeneratedMessage $_createMessage() => ChangePasswordRequest._();
  @$core.override
  ChangePasswordRequest createEmptyInstance() => ChangePasswordRequest._();
  @$core.pragma('dart2js:noInline')
  static ChangePasswordRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<ChangePasswordRequest>(
          ChangePasswordRequest.$_createMessage);
  static ChangePasswordRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get oldPassword => $_getSZ(0);
  @$pb.TagNumber(1)
  set oldPassword($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasOldPassword() => $_has(0);
  @$pb.TagNumber(1)
  void clearOldPassword() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get newPassword => $_getSZ(1);
  @$pb.TagNumber(2)
  set newPassword($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasNewPassword() => $_has(1);
  @$pb.TagNumber(2)
  void clearNewPassword() => $_clearField(2);
}

class EnrollConsoleRequest extends $pb.GeneratedMessage {
  factory EnrollConsoleRequest({
    $core.String? code,
    $core.List<$core.int>? publicKey,
    $core.String? name,
  }) {
    final result = EnrollConsoleRequest._();
    if (code != null) result.code = code;
    if (publicKey != null) result.publicKey = publicKey;
    if (name != null) result.name = name;
    return result;
  }

  EnrollConsoleRequest._();

  factory EnrollConsoleRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      EnrollConsoleRequest()..mergeFromBuffer(data, registry);
  factory EnrollConsoleRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      EnrollConsoleRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(_omitMessageNames ? '' : 'EnrollConsoleRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'guardian.v1'),
      createEmptyInstance: EnrollConsoleRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'code')
    ..a<$core.List<$core.int>>(2, _omitFieldNames ? '' : 'publicKey', $pb.PbFieldType.OY)
    ..aOS(3, _omitFieldNames ? '' : 'name')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  EnrollConsoleRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  EnrollConsoleRequest copyWith(void Function(EnrollConsoleRequest) updates) =>
      super.copyWith((message) => updates(message as EnrollConsoleRequest)) as EnrollConsoleRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use EnrollConsoleRequest() / EnrollConsoleRequest.new instead')
  static EnrollConsoleRequest create() => EnrollConsoleRequest._();
  static $pb.GeneratedMessage $_createMessage() => EnrollConsoleRequest._();
  @$core.override
  EnrollConsoleRequest createEmptyInstance() => EnrollConsoleRequest._();
  @$core.pragma('dart2js:noInline')
  static EnrollConsoleRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<EnrollConsoleRequest>(EnrollConsoleRequest.$_createMessage);
  static EnrollConsoleRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get code => $_getSZ(0);
  @$pb.TagNumber(1)
  set code($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasCode() => $_has(0);
  @$pb.TagNumber(1)
  void clearCode() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.List<$core.int> get publicKey => $_getN(1);
  @$pb.TagNumber(2)
  set publicKey($core.List<$core.int> value) => $_setBytes(1, value);
  @$pb.TagNumber(2)
  $core.bool hasPublicKey() => $_has(1);
  @$pb.TagNumber(2)
  void clearPublicKey() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get name => $_getSZ(2);
  @$pb.TagNumber(3)
  set name($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasName() => $_has(2);
  @$pb.TagNumber(3)
  void clearName() => $_clearField(3);
}

class EnrollConsoleResponse extends $pb.GeneratedMessage {
  factory EnrollConsoleResponse({
    $fixnum.Int64? consoleId,
  }) {
    final result = EnrollConsoleResponse._();
    if (consoleId != null) result.consoleId = consoleId;
    return result;
  }

  EnrollConsoleResponse._();

  factory EnrollConsoleResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      EnrollConsoleResponse()..mergeFromBuffer(data, registry);
  factory EnrollConsoleResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      EnrollConsoleResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'EnrollConsoleResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'guardian.v1'),
      createEmptyInstance: EnrollConsoleResponse.$_createMessage)
    ..aInt64(1, _omitFieldNames ? '' : 'consoleId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  EnrollConsoleResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  EnrollConsoleResponse copyWith(void Function(EnrollConsoleResponse) updates) =>
      super.copyWith((message) => updates(message as EnrollConsoleResponse))
          as EnrollConsoleResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use EnrollConsoleResponse() / EnrollConsoleResponse.new instead')
  static EnrollConsoleResponse create() => EnrollConsoleResponse._();
  static $pb.GeneratedMessage $_createMessage() => EnrollConsoleResponse._();
  @$core.override
  EnrollConsoleResponse createEmptyInstance() => EnrollConsoleResponse._();
  @$core.pragma('dart2js:noInline')
  static EnrollConsoleResponse getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<EnrollConsoleResponse>(
          EnrollConsoleResponse.$_createMessage);
  static EnrollConsoleResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $fixnum.Int64 get consoleId => $_getI64(0);
  @$pb.TagNumber(1)
  set consoleId($fixnum.Int64 value) => $_setInt64(0, value);
  @$pb.TagNumber(1)
  $core.bool hasConsoleId() => $_has(0);
  @$pb.TagNumber(1)
  void clearConsoleId() => $_clearField(1);
}

class User extends $pb.GeneratedMessage {
  factory User({
    $fixnum.Int64? id,
    $core.String? login,
    Role? role,
    $core.bool? active,
    $core.Iterable<$fixnum.Int64>? roomIds,
  }) {
    final result = User._();
    if (id != null) result.id = id;
    if (login != null) result.login = login;
    if (role != null) result.role = role;
    if (active != null) result.active = active;
    if (roomIds != null) result.roomIds.addAll(roomIds);
    return result;
  }

  User._();

  factory User.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      User()..mergeFromBuffer(data, registry);
  factory User.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      User()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(_omitMessageNames ? '' : 'User',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'guardian.v1'),
      createEmptyInstance: User.$_createMessage)
    ..aInt64(1, _omitFieldNames ? '' : 'id')
    ..aOS(2, _omitFieldNames ? '' : 'login')
    ..aE<Role>(3, _omitFieldNames ? '' : 'role', enumValues: Role.values)
    ..aOB(4, _omitFieldNames ? '' : 'active')
    ..p<$fixnum.Int64>(5, _omitFieldNames ? '' : 'roomIds', $pb.PbFieldType.K6)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  User clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  User copyWith(void Function(User) updates) =>
      super.copyWith((message) => updates(message as User)) as User;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use User() / User.new instead')
  static User create() => User._();
  static $pb.GeneratedMessage $_createMessage() => User._();
  @$core.override
  User createEmptyInstance() => User._();
  @$core.pragma('dart2js:noInline')
  static User getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<User>(User.$_createMessage);
  static User? _defaultInstance;

  @$pb.TagNumber(1)
  $fixnum.Int64 get id => $_getI64(0);
  @$pb.TagNumber(1)
  set id($fixnum.Int64 value) => $_setInt64(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get login => $_getSZ(1);
  @$pb.TagNumber(2)
  set login($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasLogin() => $_has(1);
  @$pb.TagNumber(2)
  void clearLogin() => $_clearField(2);

  @$pb.TagNumber(3)
  Role get role => $_getN(2);
  @$pb.TagNumber(3)
  set role(Role value) => $_setField(3, value);
  @$pb.TagNumber(3)
  $core.bool hasRole() => $_has(2);
  @$pb.TagNumber(3)
  void clearRole() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.bool get active => $_getBF(3);
  @$pb.TagNumber(4)
  set active($core.bool value) => $_setBool(3, value);
  @$pb.TagNumber(4)
  $core.bool hasActive() => $_has(3);
  @$pb.TagNumber(4)
  void clearActive() => $_clearField(4);

  @$pb.TagNumber(5)
  $pb.PbList<$fixnum.Int64> get roomIds => $_getList(4);
}

class Room extends $pb.GeneratedMessage {
  factory Room({
    $fixnum.Int64? id,
    $core.String? name,
    $fixnum.Int64? activeProfileId,
    $core.bool? powerOff,
  }) {
    final result = Room._();
    if (id != null) result.id = id;
    if (name != null) result.name = name;
    if (activeProfileId != null) result.activeProfileId = activeProfileId;
    if (powerOff != null) result.powerOff = powerOff;
    return result;
  }

  Room._();

  factory Room.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Room()..mergeFromBuffer(data, registry);
  factory Room.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Room()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(_omitMessageNames ? '' : 'Room',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'guardian.v1'),
      createEmptyInstance: Room.$_createMessage)
    ..aInt64(1, _omitFieldNames ? '' : 'id')
    ..aOS(2, _omitFieldNames ? '' : 'name')
    ..aInt64(3, _omitFieldNames ? '' : 'activeProfileId')
    ..aOB(4, _omitFieldNames ? '' : 'powerOff')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Room clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Room copyWith(void Function(Room) updates) =>
      super.copyWith((message) => updates(message as Room)) as Room;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use Room() / Room.new instead')
  static Room create() => Room._();
  static $pb.GeneratedMessage $_createMessage() => Room._();
  @$core.override
  Room createEmptyInstance() => Room._();
  @$core.pragma('dart2js:noInline')
  static Room getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<Room>(Room.$_createMessage);
  static Room? _defaultInstance;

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
  $fixnum.Int64 get activeProfileId => $_getI64(2);
  @$pb.TagNumber(3)
  set activeProfileId($fixnum.Int64 value) => $_setInt64(2, value);
  @$pb.TagNumber(3)
  $core.bool hasActiveProfileId() => $_has(2);
  @$pb.TagNumber(3)
  void clearActiveProfileId() => $_clearField(3);

  /// Kept off: its computers power off and power off again whenever started.
  @$pb.TagNumber(4)
  $core.bool get powerOff => $_getBF(3);
  @$pb.TagNumber(4)
  set powerOff($core.bool value) => $_setBool(3, value);
  @$pb.TagNumber(4)
  $core.bool hasPowerOff() => $_has(3);
  @$pb.TagNumber(4)
  void clearPowerOff() => $_clearField(4);
}

/// Ids set to 0 mean "none".
class Computer extends $pb.GeneratedMessage {
  factory Computer({
    $fixnum.Int64? id,
    $core.String? name,
    $core.String? hostname,
    $core.String? os,
    $core.String? agentVersion,
    $fixnum.Int64? roomId,
    $fixnum.Int64? exceptionProfileId,
    $core.Iterable<$core.String>? lanAddresses,
    $core.bool? online,
    $fixnum.Int64? lastSeenUnix,
    $fixnum.Int64? effectiveProfileId,
    $core.List<$core.int>? publicKey,
    $core.String? updateError,
  }) {
    final result = Computer._();
    if (id != null) result.id = id;
    if (name != null) result.name = name;
    if (hostname != null) result.hostname = hostname;
    if (os != null) result.os = os;
    if (agentVersion != null) result.agentVersion = agentVersion;
    if (roomId != null) result.roomId = roomId;
    if (exceptionProfileId != null) result.exceptionProfileId = exceptionProfileId;
    if (lanAddresses != null) result.lanAddresses.addAll(lanAddresses);
    if (online != null) result.online = online;
    if (lastSeenUnix != null) result.lastSeenUnix = lastSeenUnix;
    if (effectiveProfileId != null) result.effectiveProfileId = effectiveProfileId;
    if (publicKey != null) result.publicKey = publicKey;
    if (updateError != null) result.updateError = updateError;
    return result;
  }

  Computer._();

  factory Computer.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Computer()..mergeFromBuffer(data, registry);
  factory Computer.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Computer()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(_omitMessageNames ? '' : 'Computer',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'guardian.v1'),
      createEmptyInstance: Computer.$_createMessage)
    ..a<$fixnum.Int64>(1, _omitFieldNames ? '' : 'id', $pb.PbFieldType.OU6,
        defaultOrMaker: $fixnum.Int64.ZERO)
    ..aOS(2, _omitFieldNames ? '' : 'name')
    ..aOS(3, _omitFieldNames ? '' : 'hostname')
    ..aOS(4, _omitFieldNames ? '' : 'os')
    ..aOS(5, _omitFieldNames ? '' : 'agentVersion')
    ..aInt64(6, _omitFieldNames ? '' : 'roomId')
    ..aInt64(7, _omitFieldNames ? '' : 'exceptionProfileId')
    ..pPS(8, _omitFieldNames ? '' : 'lanAddresses')
    ..aOB(9, _omitFieldNames ? '' : 'online')
    ..aInt64(10, _omitFieldNames ? '' : 'lastSeenUnix')
    ..aInt64(11, _omitFieldNames ? '' : 'effectiveProfileId')
    ..a<$core.List<$core.int>>(12, _omitFieldNames ? '' : 'publicKey', $pb.PbFieldType.OY)
    ..aOS(13, _omitFieldNames ? '' : 'updateError')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Computer clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Computer copyWith(void Function(Computer) updates) =>
      super.copyWith((message) => updates(message as Computer)) as Computer;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use Computer() / Computer.new instead')
  static Computer create() => Computer._();
  static $pb.GeneratedMessage $_createMessage() => Computer._();
  @$core.override
  Computer createEmptyInstance() => Computer._();
  @$core.pragma('dart2js:noInline')
  static Computer getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<Computer>(Computer.$_createMessage);
  static Computer? _defaultInstance;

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
  $core.String get hostname => $_getSZ(2);
  @$pb.TagNumber(3)
  set hostname($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasHostname() => $_has(2);
  @$pb.TagNumber(3)
  void clearHostname() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get os => $_getSZ(3);
  @$pb.TagNumber(4)
  set os($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasOs() => $_has(3);
  @$pb.TagNumber(4)
  void clearOs() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.String get agentVersion => $_getSZ(4);
  @$pb.TagNumber(5)
  set agentVersion($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasAgentVersion() => $_has(4);
  @$pb.TagNumber(5)
  void clearAgentVersion() => $_clearField(5);

  @$pb.TagNumber(6)
  $fixnum.Int64 get roomId => $_getI64(5);
  @$pb.TagNumber(6)
  set roomId($fixnum.Int64 value) => $_setInt64(5, value);
  @$pb.TagNumber(6)
  $core.bool hasRoomId() => $_has(5);
  @$pb.TagNumber(6)
  void clearRoomId() => $_clearField(6);

  @$pb.TagNumber(7)
  $fixnum.Int64 get exceptionProfileId => $_getI64(6);
  @$pb.TagNumber(7)
  set exceptionProfileId($fixnum.Int64 value) => $_setInt64(6, value);
  @$pb.TagNumber(7)
  $core.bool hasExceptionProfileId() => $_has(6);
  @$pb.TagNumber(7)
  void clearExceptionProfileId() => $_clearField(7);

  @$pb.TagNumber(8)
  $pb.PbList<$core.String> get lanAddresses => $_getList(7);

  @$pb.TagNumber(9)
  $core.bool get online => $_getBF(8);
  @$pb.TagNumber(9)
  set online($core.bool value) => $_setBool(8, value);
  @$pb.TagNumber(9)
  $core.bool hasOnline() => $_has(8);
  @$pb.TagNumber(9)
  void clearOnline() => $_clearField(9);

  @$pb.TagNumber(10)
  $fixnum.Int64 get lastSeenUnix => $_getI64(9);
  @$pb.TagNumber(10)
  set lastSeenUnix($fixnum.Int64 value) => $_setInt64(9, value);
  @$pb.TagNumber(10)
  $core.bool hasLastSeenUnix() => $_has(9);
  @$pb.TagNumber(10)
  void clearLastSeenUnix() => $_clearField(10);

  @$pb.TagNumber(11)
  $fixnum.Int64 get effectiveProfileId => $_getI64(10);
  @$pb.TagNumber(11)
  set effectiveProfileId($fixnum.Int64 value) => $_setInt64(10, value);
  @$pb.TagNumber(11)
  $core.bool hasEffectiveProfileId() => $_has(10);
  @$pb.TagNumber(11)
  void clearEffectiveProfileId() => $_clearField(11);

  /// ed25519 key of the agent (for the local fallback channel).
  @$pb.TagNumber(12)
  $core.List<$core.int> get publicKey => $_getN(11);
  @$pb.TagNumber(12)
  set publicKey($core.List<$core.int> value) => $_setBytes(11, value);
  @$pb.TagNumber(12)
  $core.bool hasPublicKey() => $_has(11);
  @$pb.TagNumber(12)
  void clearPublicKey() => $_clearField(12);

  /// The last agent update that failed on this computer ("3.0.1: …"); empty when
  /// none failed or it runs the version it was asked for.
  @$pb.TagNumber(13)
  $core.String get updateError => $_getSZ(12);
  @$pb.TagNumber(13)
  set updateError($core.String value) => $_setString(12, value);
  @$pb.TagNumber(13)
  $core.bool hasUpdateError() => $_has(12);
  @$pb.TagNumber(13)
  void clearUpdateError() => $_clearField(13);
}

class UserList extends $pb.GeneratedMessage {
  factory UserList({
    $core.Iterable<User>? users,
  }) {
    final result = UserList._();
    if (users != null) result.users.addAll(users);
    return result;
  }

  UserList._();

  factory UserList.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UserList()..mergeFromBuffer(data, registry);
  factory UserList.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UserList()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(_omitMessageNames ? '' : 'UserList',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'guardian.v1'),
      createEmptyInstance: UserList.$_createMessage)
    ..pPM<User>(1, _omitFieldNames ? '' : 'users', subBuilder: User.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UserList clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UserList copyWith(void Function(UserList) updates) =>
      super.copyWith((message) => updates(message as UserList)) as UserList;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use UserList() / UserList.new instead')
  static UserList create() => UserList._();
  static $pb.GeneratedMessage $_createMessage() => UserList._();
  @$core.override
  UserList createEmptyInstance() => UserList._();
  @$core.pragma('dart2js:noInline')
  static UserList getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<UserList>(UserList.$_createMessage);
  static UserList? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<User> get users => $_getList(0);
}

class CreateUserRequest extends $pb.GeneratedMessage {
  factory CreateUserRequest({
    $core.String? login,
    $core.String? password,
    Role? role,
  }) {
    final result = CreateUserRequest._();
    if (login != null) result.login = login;
    if (password != null) result.password = password;
    if (role != null) result.role = role;
    return result;
  }

  CreateUserRequest._();

  factory CreateUserRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CreateUserRequest()..mergeFromBuffer(data, registry);
  factory CreateUserRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CreateUserRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(_omitMessageNames ? '' : 'CreateUserRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'guardian.v1'),
      createEmptyInstance: CreateUserRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'login')
    ..aOS(2, _omitFieldNames ? '' : 'password')
    ..aE<Role>(3, _omitFieldNames ? '' : 'role', enumValues: Role.values)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CreateUserRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CreateUserRequest copyWith(void Function(CreateUserRequest) updates) =>
      super.copyWith((message) => updates(message as CreateUserRequest)) as CreateUserRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use CreateUserRequest() / CreateUserRequest.new instead')
  static CreateUserRequest create() => CreateUserRequest._();
  static $pb.GeneratedMessage $_createMessage() => CreateUserRequest._();
  @$core.override
  CreateUserRequest createEmptyInstance() => CreateUserRequest._();
  @$core.pragma('dart2js:noInline')
  static CreateUserRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CreateUserRequest>(CreateUserRequest.$_createMessage);
  static CreateUserRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get login => $_getSZ(0);
  @$pb.TagNumber(1)
  set login($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasLogin() => $_has(0);
  @$pb.TagNumber(1)
  void clearLogin() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get password => $_getSZ(1);
  @$pb.TagNumber(2)
  set password($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasPassword() => $_has(1);
  @$pb.TagNumber(2)
  void clearPassword() => $_clearField(2);

  @$pb.TagNumber(3)
  Role get role => $_getN(2);
  @$pb.TagNumber(3)
  set role(Role value) => $_setField(3, value);
  @$pb.TagNumber(3)
  $core.bool hasRole() => $_has(2);
  @$pb.TagNumber(3)
  void clearRole() => $_clearField(3);
}

class UpdateUserRequest extends $pb.GeneratedMessage {
  factory UpdateUserRequest({
    $fixnum.Int64? id,
    Role? role,
    $core.bool? active,
    $core.String? newPassword,
  }) {
    final result = UpdateUserRequest._();
    if (id != null) result.id = id;
    if (role != null) result.role = role;
    if (active != null) result.active = active;
    if (newPassword != null) result.newPassword = newPassword;
    return result;
  }

  UpdateUserRequest._();

  factory UpdateUserRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UpdateUserRequest()..mergeFromBuffer(data, registry);
  factory UpdateUserRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UpdateUserRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(_omitMessageNames ? '' : 'UpdateUserRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'guardian.v1'),
      createEmptyInstance: UpdateUserRequest.$_createMessage)
    ..aInt64(1, _omitFieldNames ? '' : 'id')
    ..aE<Role>(2, _omitFieldNames ? '' : 'role', enumValues: Role.values)
    ..aOB(3, _omitFieldNames ? '' : 'active')
    ..aOS(4, _omitFieldNames ? '' : 'newPassword')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UpdateUserRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UpdateUserRequest copyWith(void Function(UpdateUserRequest) updates) =>
      super.copyWith((message) => updates(message as UpdateUserRequest)) as UpdateUserRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use UpdateUserRequest() / UpdateUserRequest.new instead')
  static UpdateUserRequest create() => UpdateUserRequest._();
  static $pb.GeneratedMessage $_createMessage() => UpdateUserRequest._();
  @$core.override
  UpdateUserRequest createEmptyInstance() => UpdateUserRequest._();
  @$core.pragma('dart2js:noInline')
  static UpdateUserRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<UpdateUserRequest>(UpdateUserRequest.$_createMessage);
  static UpdateUserRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $fixnum.Int64 get id => $_getI64(0);
  @$pb.TagNumber(1)
  set id($fixnum.Int64 value) => $_setInt64(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);

  @$pb.TagNumber(2)
  Role get role => $_getN(1);
  @$pb.TagNumber(2)
  set role(Role value) => $_setField(2, value);
  @$pb.TagNumber(2)
  $core.bool hasRole() => $_has(1);
  @$pb.TagNumber(2)
  void clearRole() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.bool get active => $_getBF(2);
  @$pb.TagNumber(3)
  set active($core.bool value) => $_setBool(2, value);
  @$pb.TagNumber(3)
  $core.bool hasActive() => $_has(2);
  @$pb.TagNumber(3)
  void clearActive() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get newPassword => $_getSZ(3);
  @$pb.TagNumber(4)
  set newPassword($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasNewPassword() => $_has(3);
  @$pb.TagNumber(4)
  void clearNewPassword() => $_clearField(4);
}

class SetUserRoomsRequest extends $pb.GeneratedMessage {
  factory SetUserRoomsRequest({
    $fixnum.Int64? userId,
    $core.Iterable<$fixnum.Int64>? roomIds,
  }) {
    final result = SetUserRoomsRequest._();
    if (userId != null) result.userId = userId;
    if (roomIds != null) result.roomIds.addAll(roomIds);
    return result;
  }

  SetUserRoomsRequest._();

  factory SetUserRoomsRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SetUserRoomsRequest()..mergeFromBuffer(data, registry);
  factory SetUserRoomsRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SetUserRoomsRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(_omitMessageNames ? '' : 'SetUserRoomsRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'guardian.v1'),
      createEmptyInstance: SetUserRoomsRequest.$_createMessage)
    ..aInt64(1, _omitFieldNames ? '' : 'userId')
    ..p<$fixnum.Int64>(2, _omitFieldNames ? '' : 'roomIds', $pb.PbFieldType.K6)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SetUserRoomsRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SetUserRoomsRequest copyWith(void Function(SetUserRoomsRequest) updates) =>
      super.copyWith((message) => updates(message as SetUserRoomsRequest)) as SetUserRoomsRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use SetUserRoomsRequest() / SetUserRoomsRequest.new instead')
  static SetUserRoomsRequest create() => SetUserRoomsRequest._();
  static $pb.GeneratedMessage $_createMessage() => SetUserRoomsRequest._();
  @$core.override
  SetUserRoomsRequest createEmptyInstance() => SetUserRoomsRequest._();
  @$core.pragma('dart2js:noInline')
  static SetUserRoomsRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SetUserRoomsRequest>(SetUserRoomsRequest.$_createMessage);
  static SetUserRoomsRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $fixnum.Int64 get userId => $_getI64(0);
  @$pb.TagNumber(1)
  set userId($fixnum.Int64 value) => $_setInt64(0, value);
  @$pb.TagNumber(1)
  $core.bool hasUserId() => $_has(0);
  @$pb.TagNumber(1)
  void clearUserId() => $_clearField(1);

  @$pb.TagNumber(2)
  $pb.PbList<$fixnum.Int64> get roomIds => $_getList(1);
}

class RoomList extends $pb.GeneratedMessage {
  factory RoomList({
    $core.Iterable<Room>? rooms,
  }) {
    final result = RoomList._();
    if (rooms != null) result.rooms.addAll(rooms);
    return result;
  }

  RoomList._();

  factory RoomList.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RoomList()..mergeFromBuffer(data, registry);
  factory RoomList.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RoomList()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(_omitMessageNames ? '' : 'RoomList',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'guardian.v1'),
      createEmptyInstance: RoomList.$_createMessage)
    ..pPM<Room>(1, _omitFieldNames ? '' : 'rooms', subBuilder: Room.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RoomList clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RoomList copyWith(void Function(RoomList) updates) =>
      super.copyWith((message) => updates(message as RoomList)) as RoomList;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use RoomList() / RoomList.new instead')
  static RoomList create() => RoomList._();
  static $pb.GeneratedMessage $_createMessage() => RoomList._();
  @$core.override
  RoomList createEmptyInstance() => RoomList._();
  @$core.pragma('dart2js:noInline')
  static RoomList getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<RoomList>(RoomList.$_createMessage);
  static RoomList? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<Room> get rooms => $_getList(0);
}

class CreateRoomRequest extends $pb.GeneratedMessage {
  factory CreateRoomRequest({
    $core.String? name,
  }) {
    final result = CreateRoomRequest._();
    if (name != null) result.name = name;
    return result;
  }

  CreateRoomRequest._();

  factory CreateRoomRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CreateRoomRequest()..mergeFromBuffer(data, registry);
  factory CreateRoomRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CreateRoomRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(_omitMessageNames ? '' : 'CreateRoomRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'guardian.v1'),
      createEmptyInstance: CreateRoomRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'name')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CreateRoomRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CreateRoomRequest copyWith(void Function(CreateRoomRequest) updates) =>
      super.copyWith((message) => updates(message as CreateRoomRequest)) as CreateRoomRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use CreateRoomRequest() / CreateRoomRequest.new instead')
  static CreateRoomRequest create() => CreateRoomRequest._();
  static $pb.GeneratedMessage $_createMessage() => CreateRoomRequest._();
  @$core.override
  CreateRoomRequest createEmptyInstance() => CreateRoomRequest._();
  @$core.pragma('dart2js:noInline')
  static CreateRoomRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CreateRoomRequest>(CreateRoomRequest.$_createMessage);
  static CreateRoomRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get name => $_getSZ(0);
  @$pb.TagNumber(1)
  set name($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasName() => $_has(0);
  @$pb.TagNumber(1)
  void clearName() => $_clearField(1);
}

class RenameRoomRequest extends $pb.GeneratedMessage {
  factory RenameRoomRequest({
    $fixnum.Int64? id,
    $core.String? name,
  }) {
    final result = RenameRoomRequest._();
    if (id != null) result.id = id;
    if (name != null) result.name = name;
    return result;
  }

  RenameRoomRequest._();

  factory RenameRoomRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RenameRoomRequest()..mergeFromBuffer(data, registry);
  factory RenameRoomRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RenameRoomRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(_omitMessageNames ? '' : 'RenameRoomRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'guardian.v1'),
      createEmptyInstance: RenameRoomRequest.$_createMessage)
    ..aInt64(1, _omitFieldNames ? '' : 'id')
    ..aOS(2, _omitFieldNames ? '' : 'name')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RenameRoomRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RenameRoomRequest copyWith(void Function(RenameRoomRequest) updates) =>
      super.copyWith((message) => updates(message as RenameRoomRequest)) as RenameRoomRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use RenameRoomRequest() / RenameRoomRequest.new instead')
  static RenameRoomRequest create() => RenameRoomRequest._();
  static $pb.GeneratedMessage $_createMessage() => RenameRoomRequest._();
  @$core.override
  RenameRoomRequest createEmptyInstance() => RenameRoomRequest._();
  @$core.pragma('dart2js:noInline')
  static RenameRoomRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<RenameRoomRequest>(RenameRoomRequest.$_createMessage);
  static RenameRoomRequest? _defaultInstance;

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
}

class ProfileList extends $pb.GeneratedMessage {
  factory ProfileList({
    $core.Iterable<$1.Profile>? profiles,
  }) {
    final result = ProfileList._();
    if (profiles != null) result.profiles.addAll(profiles);
    return result;
  }

  ProfileList._();

  factory ProfileList.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ProfileList()..mergeFromBuffer(data, registry);
  factory ProfileList.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ProfileList()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(_omitMessageNames ? '' : 'ProfileList',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'guardian.v1'),
      createEmptyInstance: ProfileList.$_createMessage)
    ..pPM<$1.Profile>(1, _omitFieldNames ? '' : 'profiles', subBuilder: $1.Profile.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ProfileList clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ProfileList copyWith(void Function(ProfileList) updates) =>
      super.copyWith((message) => updates(message as ProfileList)) as ProfileList;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use ProfileList() / ProfileList.new instead')
  static ProfileList create() => ProfileList._();
  static $pb.GeneratedMessage $_createMessage() => ProfileList._();
  @$core.override
  ProfileList createEmptyInstance() => ProfileList._();
  @$core.pragma('dart2js:noInline')
  static ProfileList getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ProfileList>(ProfileList.$_createMessage);
  static ProfileList? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<$1.Profile> get profiles => $_getList(0);
}

class ComputerList extends $pb.GeneratedMessage {
  factory ComputerList({
    $core.Iterable<Computer>? computers,
  }) {
    final result = ComputerList._();
    if (computers != null) result.computers.addAll(computers);
    return result;
  }

  ComputerList._();

  factory ComputerList.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ComputerList()..mergeFromBuffer(data, registry);
  factory ComputerList.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ComputerList()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(_omitMessageNames ? '' : 'ComputerList',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'guardian.v1'),
      createEmptyInstance: ComputerList.$_createMessage)
    ..pPM<Computer>(1, _omitFieldNames ? '' : 'computers', subBuilder: Computer.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ComputerList clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ComputerList copyWith(void Function(ComputerList) updates) =>
      super.copyWith((message) => updates(message as ComputerList)) as ComputerList;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use ComputerList() / ComputerList.new instead')
  static ComputerList create() => ComputerList._();
  static $pb.GeneratedMessage $_createMessage() => ComputerList._();
  @$core.override
  ComputerList createEmptyInstance() => ComputerList._();
  @$core.pragma('dart2js:noInline')
  static ComputerList getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ComputerList>(ComputerList.$_createMessage);
  static ComputerList? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<Computer> get computers => $_getList(0);
}

/// 0 for room_id / exception_profile_id removes the value.
class UpdateComputerRequest extends $pb.GeneratedMessage {
  factory UpdateComputerRequest({
    $fixnum.Int64? id,
    $core.String? name,
    $fixnum.Int64? roomId,
    $fixnum.Int64? exceptionProfileId,
  }) {
    final result = UpdateComputerRequest._();
    if (id != null) result.id = id;
    if (name != null) result.name = name;
    if (roomId != null) result.roomId = roomId;
    if (exceptionProfileId != null) result.exceptionProfileId = exceptionProfileId;
    return result;
  }

  UpdateComputerRequest._();

  factory UpdateComputerRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UpdateComputerRequest()..mergeFromBuffer(data, registry);
  factory UpdateComputerRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UpdateComputerRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'UpdateComputerRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'guardian.v1'),
      createEmptyInstance: UpdateComputerRequest.$_createMessage)
    ..a<$fixnum.Int64>(1, _omitFieldNames ? '' : 'id', $pb.PbFieldType.OU6,
        defaultOrMaker: $fixnum.Int64.ZERO)
    ..aOS(2, _omitFieldNames ? '' : 'name')
    ..aInt64(3, _omitFieldNames ? '' : 'roomId')
    ..aInt64(4, _omitFieldNames ? '' : 'exceptionProfileId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UpdateComputerRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UpdateComputerRequest copyWith(void Function(UpdateComputerRequest) updates) =>
      super.copyWith((message) => updates(message as UpdateComputerRequest))
          as UpdateComputerRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use UpdateComputerRequest() / UpdateComputerRequest.new instead')
  static UpdateComputerRequest create() => UpdateComputerRequest._();
  static $pb.GeneratedMessage $_createMessage() => UpdateComputerRequest._();
  @$core.override
  UpdateComputerRequest createEmptyInstance() => UpdateComputerRequest._();
  @$core.pragma('dart2js:noInline')
  static UpdateComputerRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<UpdateComputerRequest>(
          UpdateComputerRequest.$_createMessage);
  static UpdateComputerRequest? _defaultInstance;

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
  $fixnum.Int64 get roomId => $_getI64(2);
  @$pb.TagNumber(3)
  set roomId($fixnum.Int64 value) => $_setInt64(2, value);
  @$pb.TagNumber(3)
  $core.bool hasRoomId() => $_has(2);
  @$pb.TagNumber(3)
  void clearRoomId() => $_clearField(3);

  @$pb.TagNumber(4)
  $fixnum.Int64 get exceptionProfileId => $_getI64(3);
  @$pb.TagNumber(4)
  set exceptionProfileId($fixnum.Int64 value) => $_setInt64(3, value);
  @$pb.TagNumber(4)
  $core.bool hasExceptionProfileId() => $_has(3);
  @$pb.TagNumber(4)
  void clearExceptionProfileId() => $_clearField(4);
}

class ComputerIdRequest extends $pb.GeneratedMessage {
  factory ComputerIdRequest({
    $fixnum.Int64? id,
  }) {
    final result = ComputerIdRequest._();
    if (id != null) result.id = id;
    return result;
  }

  ComputerIdRequest._();

  factory ComputerIdRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ComputerIdRequest()..mergeFromBuffer(data, registry);
  factory ComputerIdRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ComputerIdRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(_omitMessageNames ? '' : 'ComputerIdRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'guardian.v1'),
      createEmptyInstance: ComputerIdRequest.$_createMessage)
    ..a<$fixnum.Int64>(1, _omitFieldNames ? '' : 'id', $pb.PbFieldType.OU6,
        defaultOrMaker: $fixnum.Int64.ZERO)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ComputerIdRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ComputerIdRequest copyWith(void Function(ComputerIdRequest) updates) =>
      super.copyWith((message) => updates(message as ComputerIdRequest)) as ComputerIdRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use ComputerIdRequest() / ComputerIdRequest.new instead')
  static ComputerIdRequest create() => ComputerIdRequest._();
  static $pb.GeneratedMessage $_createMessage() => ComputerIdRequest._();
  @$core.override
  ComputerIdRequest createEmptyInstance() => ComputerIdRequest._();
  @$core.pragma('dart2js:noInline')
  static ComputerIdRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ComputerIdRequest>(ComputerIdRequest.$_createMessage);
  static ComputerIdRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $fixnum.Int64 get id => $_getI64(0);
  @$pb.TagNumber(1)
  set id($fixnum.Int64 value) => $_setInt64(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);
}

class CreateEnrollCodeRequest extends $pb.GeneratedMessage {
  factory CreateEnrollCodeRequest({
    EnrollCodeKind? kind,
    $fixnum.Int64? roomId,
    $core.int? maxUses,
    $core.int? ttlSeconds,
  }) {
    final result = CreateEnrollCodeRequest._();
    if (kind != null) result.kind = kind;
    if (roomId != null) result.roomId = roomId;
    if (maxUses != null) result.maxUses = maxUses;
    if (ttlSeconds != null) result.ttlSeconds = ttlSeconds;
    return result;
  }

  CreateEnrollCodeRequest._();

  factory CreateEnrollCodeRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CreateEnrollCodeRequest()..mergeFromBuffer(data, registry);
  factory CreateEnrollCodeRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CreateEnrollCodeRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CreateEnrollCodeRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'guardian.v1'),
      createEmptyInstance: CreateEnrollCodeRequest.$_createMessage)
    ..aE<EnrollCodeKind>(1, _omitFieldNames ? '' : 'kind', enumValues: EnrollCodeKind.values)
    ..aInt64(2, _omitFieldNames ? '' : 'roomId')
    ..aI(3, _omitFieldNames ? '' : 'maxUses', fieldType: $pb.PbFieldType.OU3)
    ..aI(4, _omitFieldNames ? '' : 'ttlSeconds', fieldType: $pb.PbFieldType.OU3)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CreateEnrollCodeRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CreateEnrollCodeRequest copyWith(void Function(CreateEnrollCodeRequest) updates) =>
      super.copyWith((message) => updates(message as CreateEnrollCodeRequest))
          as CreateEnrollCodeRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use CreateEnrollCodeRequest() / CreateEnrollCodeRequest.new instead')
  static CreateEnrollCodeRequest create() => CreateEnrollCodeRequest._();
  static $pb.GeneratedMessage $_createMessage() => CreateEnrollCodeRequest._();
  @$core.override
  CreateEnrollCodeRequest createEmptyInstance() => CreateEnrollCodeRequest._();
  @$core.pragma('dart2js:noInline')
  static CreateEnrollCodeRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<CreateEnrollCodeRequest>(
          CreateEnrollCodeRequest.$_createMessage);
  static CreateEnrollCodeRequest? _defaultInstance;

  @$pb.TagNumber(1)
  EnrollCodeKind get kind => $_getN(0);
  @$pb.TagNumber(1)
  set kind(EnrollCodeKind value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasKind() => $_has(0);
  @$pb.TagNumber(1)
  void clearKind() => $_clearField(1);

  @$pb.TagNumber(2)
  $fixnum.Int64 get roomId => $_getI64(1);
  @$pb.TagNumber(2)
  set roomId($fixnum.Int64 value) => $_setInt64(1, value);
  @$pb.TagNumber(2)
  $core.bool hasRoomId() => $_has(1);
  @$pb.TagNumber(2)
  void clearRoomId() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.int get maxUses => $_getIZ(2);
  @$pb.TagNumber(3)
  set maxUses($core.int value) => $_setUnsignedInt32(2, value);
  @$pb.TagNumber(3)
  $core.bool hasMaxUses() => $_has(2);
  @$pb.TagNumber(3)
  void clearMaxUses() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.int get ttlSeconds => $_getIZ(3);
  @$pb.TagNumber(4)
  set ttlSeconds($core.int value) => $_setUnsignedInt32(3, value);
  @$pb.TagNumber(4)
  $core.bool hasTtlSeconds() => $_has(3);
  @$pb.TagNumber(4)
  void clearTtlSeconds() => $_clearField(4);
}

class EnrollCode extends $pb.GeneratedMessage {
  factory EnrollCode({
    $core.String? code,
    $fixnum.Int64? expiresAtUnix,
    $core.int? maxUses,
    EnrollCodeKind? kind,
    $fixnum.Int64? roomId,
  }) {
    final result = EnrollCode._();
    if (code != null) result.code = code;
    if (expiresAtUnix != null) result.expiresAtUnix = expiresAtUnix;
    if (maxUses != null) result.maxUses = maxUses;
    if (kind != null) result.kind = kind;
    if (roomId != null) result.roomId = roomId;
    return result;
  }

  EnrollCode._();

  factory EnrollCode.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      EnrollCode()..mergeFromBuffer(data, registry);
  factory EnrollCode.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      EnrollCode()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(_omitMessageNames ? '' : 'EnrollCode',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'guardian.v1'),
      createEmptyInstance: EnrollCode.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'code')
    ..aInt64(2, _omitFieldNames ? '' : 'expiresAtUnix')
    ..aI(3, _omitFieldNames ? '' : 'maxUses', fieldType: $pb.PbFieldType.OU3)
    ..aE<EnrollCodeKind>(4, _omitFieldNames ? '' : 'kind', enumValues: EnrollCodeKind.values)
    ..aInt64(5, _omitFieldNames ? '' : 'roomId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  EnrollCode clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  EnrollCode copyWith(void Function(EnrollCode) updates) =>
      super.copyWith((message) => updates(message as EnrollCode)) as EnrollCode;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use EnrollCode() / EnrollCode.new instead')
  static EnrollCode create() => EnrollCode._();
  static $pb.GeneratedMessage $_createMessage() => EnrollCode._();
  @$core.override
  EnrollCode createEmptyInstance() => EnrollCode._();
  @$core.pragma('dart2js:noInline')
  static EnrollCode getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<EnrollCode>(EnrollCode.$_createMessage);
  static EnrollCode? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get code => $_getSZ(0);
  @$pb.TagNumber(1)
  set code($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasCode() => $_has(0);
  @$pb.TagNumber(1)
  void clearCode() => $_clearField(1);

  @$pb.TagNumber(2)
  $fixnum.Int64 get expiresAtUnix => $_getI64(1);
  @$pb.TagNumber(2)
  set expiresAtUnix($fixnum.Int64 value) => $_setInt64(1, value);
  @$pb.TagNumber(2)
  $core.bool hasExpiresAtUnix() => $_has(1);
  @$pb.TagNumber(2)
  void clearExpiresAtUnix() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.int get maxUses => $_getIZ(2);
  @$pb.TagNumber(3)
  set maxUses($core.int value) => $_setUnsignedInt32(2, value);
  @$pb.TagNumber(3)
  $core.bool hasMaxUses() => $_has(2);
  @$pb.TagNumber(3)
  void clearMaxUses() => $_clearField(3);

  @$pb.TagNumber(4)
  EnrollCodeKind get kind => $_getN(3);
  @$pb.TagNumber(4)
  set kind(EnrollCodeKind value) => $_setField(4, value);
  @$pb.TagNumber(4)
  $core.bool hasKind() => $_has(3);
  @$pb.TagNumber(4)
  void clearKind() => $_clearField(4);

  @$pb.TagNumber(5)
  $fixnum.Int64 get roomId => $_getI64(4);
  @$pb.TagNumber(5)
  set roomId($fixnum.Int64 value) => $_setInt64(4, value);
  @$pb.TagNumber(5)
  $core.bool hasRoomId() => $_has(4);
  @$pb.TagNumber(5)
  void clearRoomId() => $_clearField(5);
}

class Console extends $pb.GeneratedMessage {
  factory Console({
    $fixnum.Int64? id,
    $core.String? name,
    $core.List<$core.int>? publicKey,
    $fixnum.Int64? createdAtUnix,
  }) {
    final result = Console._();
    if (id != null) result.id = id;
    if (name != null) result.name = name;
    if (publicKey != null) result.publicKey = publicKey;
    if (createdAtUnix != null) result.createdAtUnix = createdAtUnix;
    return result;
  }

  Console._();

  factory Console.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Console()..mergeFromBuffer(data, registry);
  factory Console.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Console()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(_omitMessageNames ? '' : 'Console',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'guardian.v1'),
      createEmptyInstance: Console.$_createMessage)
    ..aInt64(1, _omitFieldNames ? '' : 'id')
    ..aOS(2, _omitFieldNames ? '' : 'name')
    ..a<$core.List<$core.int>>(3, _omitFieldNames ? '' : 'publicKey', $pb.PbFieldType.OY)
    ..aInt64(4, _omitFieldNames ? '' : 'createdAtUnix')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Console clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Console copyWith(void Function(Console) updates) =>
      super.copyWith((message) => updates(message as Console)) as Console;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use Console() / Console.new instead')
  static Console create() => Console._();
  static $pb.GeneratedMessage $_createMessage() => Console._();
  @$core.override
  Console createEmptyInstance() => Console._();
  @$core.pragma('dart2js:noInline')
  static Console getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<Console>(Console.$_createMessage);
  static Console? _defaultInstance;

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
  $core.List<$core.int> get publicKey => $_getN(2);
  @$pb.TagNumber(3)
  set publicKey($core.List<$core.int> value) => $_setBytes(2, value);
  @$pb.TagNumber(3)
  $core.bool hasPublicKey() => $_has(2);
  @$pb.TagNumber(3)
  void clearPublicKey() => $_clearField(3);

  @$pb.TagNumber(4)
  $fixnum.Int64 get createdAtUnix => $_getI64(3);
  @$pb.TagNumber(4)
  set createdAtUnix($fixnum.Int64 value) => $_setInt64(3, value);
  @$pb.TagNumber(4)
  $core.bool hasCreatedAtUnix() => $_has(3);
  @$pb.TagNumber(4)
  void clearCreatedAtUnix() => $_clearField(4);
}

class ConsoleList extends $pb.GeneratedMessage {
  factory ConsoleList({
    $core.Iterable<Console>? consoles,
  }) {
    final result = ConsoleList._();
    if (consoles != null) result.consoles.addAll(consoles);
    return result;
  }

  ConsoleList._();

  factory ConsoleList.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ConsoleList()..mergeFromBuffer(data, registry);
  factory ConsoleList.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ConsoleList()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(_omitMessageNames ? '' : 'ConsoleList',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'guardian.v1'),
      createEmptyInstance: ConsoleList.$_createMessage)
    ..pPM<Console>(1, _omitFieldNames ? '' : 'consoles', subBuilder: Console.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ConsoleList clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ConsoleList copyWith(void Function(ConsoleList) updates) =>
      super.copyWith((message) => updates(message as ConsoleList)) as ConsoleList;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use ConsoleList() / ConsoleList.new instead')
  static ConsoleList create() => ConsoleList._();
  static $pb.GeneratedMessage $_createMessage() => ConsoleList._();
  @$core.override
  ConsoleList createEmptyInstance() => ConsoleList._();
  @$core.pragma('dart2js:noInline')
  static ConsoleList getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ConsoleList>(ConsoleList.$_createMessage);
  static ConsoleList? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<Console> get consoles => $_getList(0);
}

class Settings extends $pb.GeneratedMessage {
  factory Settings({
    $fixnum.Int64? defaultProfileId,
    $core.int? retentionDays,
  }) {
    final result = Settings._();
    if (defaultProfileId != null) result.defaultProfileId = defaultProfileId;
    if (retentionDays != null) result.retentionDays = retentionDays;
    return result;
  }

  Settings._();

  factory Settings.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Settings()..mergeFromBuffer(data, registry);
  factory Settings.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Settings()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(_omitMessageNames ? '' : 'Settings',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'guardian.v1'),
      createEmptyInstance: Settings.$_createMessage)
    ..aInt64(1, _omitFieldNames ? '' : 'defaultProfileId')
    ..aI(2, _omitFieldNames ? '' : 'retentionDays', fieldType: $pb.PbFieldType.OU3)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Settings clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Settings copyWith(void Function(Settings) updates) =>
      super.copyWith((message) => updates(message as Settings)) as Settings;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use Settings() / Settings.new instead')
  static Settings create() => Settings._();
  static $pb.GeneratedMessage $_createMessage() => Settings._();
  @$core.override
  Settings createEmptyInstance() => Settings._();
  @$core.pragma('dart2js:noInline')
  static Settings getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<Settings>(Settings.$_createMessage);
  static Settings? _defaultInstance;

  @$pb.TagNumber(1)
  $fixnum.Int64 get defaultProfileId => $_getI64(0);
  @$pb.TagNumber(1)
  set defaultProfileId($fixnum.Int64 value) => $_setInt64(0, value);
  @$pb.TagNumber(1)
  $core.bool hasDefaultProfileId() => $_has(0);
  @$pb.TagNumber(1)
  void clearDefaultProfileId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.int get retentionDays => $_getIZ(1);
  @$pb.TagNumber(2)
  set retentionDays($core.int value) => $_setUnsignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasRetentionDays() => $_has(1);
  @$pb.TagNumber(2)
  void clearRetentionDays() => $_clearField(2);
}

class SetLocalWhitelistRequest extends $pb.GeneratedMessage {
  factory SetLocalWhitelistRequest({
    $fixnum.Int64? computerId,
    $core.Iterable<$core.String>? apps,
  }) {
    final result = SetLocalWhitelistRequest._();
    if (computerId != null) result.computerId = computerId;
    if (apps != null) result.apps.addAll(apps);
    return result;
  }

  SetLocalWhitelistRequest._();

  factory SetLocalWhitelistRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SetLocalWhitelistRequest()..mergeFromBuffer(data, registry);
  factory SetLocalWhitelistRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SetLocalWhitelistRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SetLocalWhitelistRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'guardian.v1'),
      createEmptyInstance: SetLocalWhitelistRequest.$_createMessage)
    ..a<$fixnum.Int64>(1, _omitFieldNames ? '' : 'computerId', $pb.PbFieldType.OU6,
        defaultOrMaker: $fixnum.Int64.ZERO)
    ..pPS(2, _omitFieldNames ? '' : 'apps')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SetLocalWhitelistRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SetLocalWhitelistRequest copyWith(void Function(SetLocalWhitelistRequest) updates) =>
      super.copyWith((message) => updates(message as SetLocalWhitelistRequest))
          as SetLocalWhitelistRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use SetLocalWhitelistRequest() / SetLocalWhitelistRequest.new instead')
  static SetLocalWhitelistRequest create() => SetLocalWhitelistRequest._();
  static $pb.GeneratedMessage $_createMessage() => SetLocalWhitelistRequest._();
  @$core.override
  SetLocalWhitelistRequest createEmptyInstance() => SetLocalWhitelistRequest._();
  @$core.pragma('dart2js:noInline')
  static SetLocalWhitelistRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<SetLocalWhitelistRequest>(
          SetLocalWhitelistRequest.$_createMessage);
  static SetLocalWhitelistRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $fixnum.Int64 get computerId => $_getI64(0);
  @$pb.TagNumber(1)
  set computerId($fixnum.Int64 value) => $_setInt64(0, value);
  @$pb.TagNumber(1)
  $core.bool hasComputerId() => $_has(0);
  @$pb.TagNumber(1)
  void clearComputerId() => $_clearField(1);

  /// Program names (3-64 characters of letters, digits, space, '.', '_', '-'),
  /// at most 2000; sorted and lowercased by the server.
  @$pb.TagNumber(2)
  $pb.PbList<$core.String> get apps => $_getList(1);
}

class SetWorksStorageRequest extends $pb.GeneratedMessage {
  factory SetWorksStorageRequest({
    $core.String? config,
    $core.String? path,
    $core.bool? clear_3,
  }) {
    final result = SetWorksStorageRequest._();
    if (config != null) result.config = config;
    if (path != null) result.path = path;
    if (clear_3 != null) result.clear_3 = clear_3;
    return result;
  }

  SetWorksStorageRequest._();

  factory SetWorksStorageRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SetWorksStorageRequest()..mergeFromBuffer(data, registry);
  factory SetWorksStorageRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SetWorksStorageRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SetWorksStorageRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'guardian.v1'),
      createEmptyInstance: SetWorksStorageRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'config')
    ..aOS(2, _omitFieldNames ? '' : 'path')
    ..aOB(3, _omitFieldNames ? '' : 'clear')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SetWorksStorageRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SetWorksStorageRequest copyWith(void Function(SetWorksStorageRequest) updates) =>
      super.copyWith((message) => updates(message as SetWorksStorageRequest))
          as SetWorksStorageRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use SetWorksStorageRequest() / SetWorksStorageRequest.new instead')
  static SetWorksStorageRequest create() => SetWorksStorageRequest._();
  static $pb.GeneratedMessage $_createMessage() => SetWorksStorageRequest._();
  @$core.override
  SetWorksStorageRequest createEmptyInstance() => SetWorksStorageRequest._();
  @$core.pragma('dart2js:noInline')
  static SetWorksStorageRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<SetWorksStorageRequest>(
          SetWorksStorageRequest.$_createMessage);
  static SetWorksStorageRequest? _defaultInstance;

  /// rclone remote: "key = value" lines, e.g. `type = drive` and `token = {...}`
  /// (a `[name]` line and comments are ignored). Empty = keep the stored one.
  @$pb.TagNumber(1)
  $core.String get config => $_getSZ(0);
  @$pb.TagNumber(1)
  set config($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasConfig() => $_has(0);
  @$pb.TagNumber(1)
  void clearConfig() => $_clearField(1);

  /// Folder on the remote; each computer uploads to "<path>/<computer name>".
  @$pb.TagNumber(2)
  $core.String get path => $_getSZ(1);
  @$pb.TagNumber(2)
  set path($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasPath() => $_has(1);
  @$pb.TagNumber(2)
  void clearPath() => $_clearField(2);

  /// Forget the remote (config and path are ignored).
  @$pb.TagNumber(3)
  $core.bool get clear_3 => $_getBF(2);
  @$pb.TagNumber(3)
  set clear_3($core.bool value) => $_setBool(2, value);
  @$pb.TagNumber(3)
  $core.bool hasClear_3() => $_has(2);
  @$pb.TagNumber(3)
  void clearClear_3() => $_clearField(3);
}

class SetAgentUpdateRequest extends $pb.GeneratedMessage {
  factory SetAgentUpdateRequest({
    $core.String? version,
  }) {
    final result = SetAgentUpdateRequest._();
    if (version != null) result.version = version;
    return result;
  }

  SetAgentUpdateRequest._();

  factory SetAgentUpdateRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SetAgentUpdateRequest()..mergeFromBuffer(data, registry);
  factory SetAgentUpdateRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SetAgentUpdateRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SetAgentUpdateRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'guardian.v1'),
      createEmptyInstance: SetAgentUpdateRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'version')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SetAgentUpdateRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SetAgentUpdateRequest copyWith(void Function(SetAgentUpdateRequest) updates) =>
      super.copyWith((message) => updates(message as SetAgentUpdateRequest))
          as SetAgentUpdateRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use SetAgentUpdateRequest() / SetAgentUpdateRequest.new instead')
  static SetAgentUpdateRequest create() => SetAgentUpdateRequest._();
  static $pb.GeneratedMessage $_createMessage() => SetAgentUpdateRequest._();
  @$core.override
  SetAgentUpdateRequest createEmptyInstance() => SetAgentUpdateRequest._();
  @$core.pragma('dart2js:noInline')
  static SetAgentUpdateRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<SetAgentUpdateRequest>(
          SetAgentUpdateRequest.$_createMessage);
  static SetAgentUpdateRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get version => $_getSZ(0);
  @$pb.TagNumber(1)
  set version($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasVersion() => $_has(0);
  @$pb.TagNumber(1)
  void clearVersion() => $_clearField(1);
}

class AgentUpdateInfo extends $pb.GeneratedMessage {
  factory AgentUpdateInfo({
    $core.String? latest,
    $fixnum.Int64? checkedAtUnix,
    $core.String? checkError,
    $core.String? target,
    ServerUpdateInfo? server,
  }) {
    final result = AgentUpdateInfo._();
    if (latest != null) result.latest = latest;
    if (checkedAtUnix != null) result.checkedAtUnix = checkedAtUnix;
    if (checkError != null) result.checkError = checkError;
    if (target != null) result.target = target;
    if (server != null) result.server = server;
    return result;
  }

  AgentUpdateInfo._();

  factory AgentUpdateInfo.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      AgentUpdateInfo()..mergeFromBuffer(data, registry);
  factory AgentUpdateInfo.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      AgentUpdateInfo()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(_omitMessageNames ? '' : 'AgentUpdateInfo',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'guardian.v1'),
      createEmptyInstance: AgentUpdateInfo.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'latest')
    ..aInt64(2, _omitFieldNames ? '' : 'checkedAtUnix')
    ..aOS(3, _omitFieldNames ? '' : 'checkError')
    ..aOS(4, _omitFieldNames ? '' : 'target')
    ..aOM<ServerUpdateInfo>(5, _omitFieldNames ? '' : 'server',
        subBuilder: ServerUpdateInfo.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AgentUpdateInfo clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AgentUpdateInfo copyWith(void Function(AgentUpdateInfo) updates) =>
      super.copyWith((message) => updates(message as AgentUpdateInfo)) as AgentUpdateInfo;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use AgentUpdateInfo() / AgentUpdateInfo.new instead')
  static AgentUpdateInfo create() => AgentUpdateInfo._();
  static $pb.GeneratedMessage $_createMessage() => AgentUpdateInfo._();
  @$core.override
  AgentUpdateInfo createEmptyInstance() => AgentUpdateInfo._();
  @$core.pragma('dart2js:noInline')
  static AgentUpdateInfo getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<AgentUpdateInfo>(AgentUpdateInfo.$_createMessage);
  static AgentUpdateInfo? _defaultInstance;

  /// The newest release on GitHub with signed agent files; empty if unknown.
  @$pb.TagNumber(1)
  $core.String get latest => $_getSZ(0);
  @$pb.TagNumber(1)
  set latest($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasLatest() => $_has(0);
  @$pb.TagNumber(1)
  void clearLatest() => $_clearField(1);

  /// When GitHub was last asked (0 = never) and why that failed, if it did.
  @$pb.TagNumber(2)
  $fixnum.Int64 get checkedAtUnix => $_getI64(1);
  @$pb.TagNumber(2)
  set checkedAtUnix($fixnum.Int64 value) => $_setInt64(1, value);
  @$pb.TagNumber(2)
  $core.bool hasCheckedAtUnix() => $_has(1);
  @$pb.TagNumber(2)
  void clearCheckedAtUnix() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get checkError => $_getSZ(2);
  @$pb.TagNumber(3)
  set checkError($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasCheckError() => $_has(2);
  @$pb.TagNumber(3)
  void clearCheckError() => $_clearField(3);

  /// The version agents are asked to run; empty = none.
  @$pb.TagNumber(4)
  $core.String get target => $_getSZ(3);
  @$pb.TagNumber(4)
  set target($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasTarget() => $_has(3);
  @$pb.TagNumber(4)
  void clearTarget() => $_clearField(4);

  /// The server itself; absent before 3.0.7.
  @$pb.TagNumber(5)
  ServerUpdateInfo get server => $_getN(4);
  @$pb.TagNumber(5)
  set server(ServerUpdateInfo value) => $_setField(5, value);
  @$pb.TagNumber(5)
  $core.bool hasServer() => $_has(4);
  @$pb.TagNumber(5)
  void clearServer() => $_clearField(5);
  @$pb.TagNumber(5)
  ServerUpdateInfo ensureServer() => $_ensure(4);
}

class UpdateServerRequest extends $pb.GeneratedMessage {
  factory UpdateServerRequest({
    $core.String? version,
  }) {
    final result = UpdateServerRequest._();
    if (version != null) result.version = version;
    return result;
  }

  UpdateServerRequest._();

  factory UpdateServerRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UpdateServerRequest()..mergeFromBuffer(data, registry);
  factory UpdateServerRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UpdateServerRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(_omitMessageNames ? '' : 'UpdateServerRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'guardian.v1'),
      createEmptyInstance: UpdateServerRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'version')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UpdateServerRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UpdateServerRequest copyWith(void Function(UpdateServerRequest) updates) =>
      super.copyWith((message) => updates(message as UpdateServerRequest)) as UpdateServerRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use UpdateServerRequest() / UpdateServerRequest.new instead')
  static UpdateServerRequest create() => UpdateServerRequest._();
  static $pb.GeneratedMessage $_createMessage() => UpdateServerRequest._();
  @$core.override
  UpdateServerRequest createEmptyInstance() => UpdateServerRequest._();
  @$core.pragma('dart2js:noInline')
  static UpdateServerRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<UpdateServerRequest>(UpdateServerRequest.$_createMessage);
  static UpdateServerRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get version => $_getSZ(0);
  @$pb.TagNumber(1)
  set version($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasVersion() => $_has(0);
  @$pb.TagNumber(1)
  void clearVersion() => $_clearField(1);
}

class ServerUpdateInfo extends $pb.GeneratedMessage {
  factory ServerUpdateInfo({
    $core.String? version,
    $core.bool? supported,
    $core.String? latest,
    ServerUpdateState? state,
    $core.String? target,
    $core.String? error,
    $fixnum.Int64? atUnix,
  }) {
    final result = ServerUpdateInfo._();
    if (version != null) result.version = version;
    if (supported != null) result.supported = supported;
    if (latest != null) result.latest = latest;
    if (state != null) result.state = state;
    if (target != null) result.target = target;
    if (error != null) result.error = error;
    if (atUnix != null) result.atUnix = atUnix;
    return result;
  }

  ServerUpdateInfo._();

  factory ServerUpdateInfo.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ServerUpdateInfo()..mergeFromBuffer(data, registry);
  factory ServerUpdateInfo.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ServerUpdateInfo()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(_omitMessageNames ? '' : 'ServerUpdateInfo',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'guardian.v1'),
      createEmptyInstance: ServerUpdateInfo.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'version')
    ..aOB(2, _omitFieldNames ? '' : 'supported')
    ..aOS(3, _omitFieldNames ? '' : 'latest')
    ..aE<ServerUpdateState>(4, _omitFieldNames ? '' : 'state', enumValues: ServerUpdateState.values)
    ..aOS(5, _omitFieldNames ? '' : 'target')
    ..aOS(6, _omitFieldNames ? '' : 'error')
    ..aInt64(7, _omitFieldNames ? '' : 'atUnix')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ServerUpdateInfo clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ServerUpdateInfo copyWith(void Function(ServerUpdateInfo) updates) =>
      super.copyWith((message) => updates(message as ServerUpdateInfo)) as ServerUpdateInfo;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use ServerUpdateInfo() / ServerUpdateInfo.new instead')
  static ServerUpdateInfo create() => ServerUpdateInfo._();
  static $pb.GeneratedMessage $_createMessage() => ServerUpdateInfo._();
  @$core.override
  ServerUpdateInfo createEmptyInstance() => ServerUpdateInfo._();
  @$core.pragma('dart2js:noInline')
  static ServerUpdateInfo getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ServerUpdateInfo>(ServerUpdateInfo.$_createMessage);
  static ServerUpdateInfo? _defaultInstance;

  /// The version running now.
  @$pb.TagNumber(1)
  $core.String get version => $_getSZ(0);
  @$pb.TagNumber(1)
  set version($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasVersion() => $_has(0);
  @$pb.TagNumber(1)
  void clearVersion() => $_clearField(1);

  /// Whether UpdateServer works here (the Linux service with its update helper).
  @$pb.TagNumber(2)
  $core.bool get supported => $_getBF(1);
  @$pb.TagNumber(2)
  set supported($core.bool value) => $_setBool(1, value);
  @$pb.TagNumber(2)
  $core.bool hasSupported() => $_has(1);
  @$pb.TagNumber(2)
  void clearSupported() => $_clearField(2);

  /// The newest release on GitHub with signed server files; empty if unknown.
  @$pb.TagNumber(3)
  $core.String get latest => $_getSZ(2);
  @$pb.TagNumber(3)
  set latest($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasLatest() => $_has(2);
  @$pb.TagNumber(3)
  void clearLatest() => $_clearField(3);

  /// The last update.
  @$pb.TagNumber(4)
  ServerUpdateState get state => $_getN(3);
  @$pb.TagNumber(4)
  set state(ServerUpdateState value) => $_setField(4, value);
  @$pb.TagNumber(4)
  $core.bool hasState() => $_has(3);
  @$pb.TagNumber(4)
  void clearState() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.String get target => $_getSZ(4);
  @$pb.TagNumber(5)
  set target($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasTarget() => $_has(4);
  @$pb.TagNumber(5)
  void clearTarget() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.String get error => $_getSZ(5);
  @$pb.TagNumber(6)
  set error($core.String value) => $_setString(5, value);
  @$pb.TagNumber(6)
  $core.bool hasError() => $_has(5);
  @$pb.TagNumber(6)
  void clearError() => $_clearField(6);

  @$pb.TagNumber(7)
  $fixnum.Int64 get atUnix => $_getI64(6);
  @$pb.TagNumber(7)
  set atUnix($fixnum.Int64 value) => $_setInt64(6, value);
  @$pb.TagNumber(7)
  $core.bool hasAtUnix() => $_has(6);
  @$pb.TagNumber(7)
  void clearAtUnix() => $_clearField(7);
}

class WorksStorageInfo extends $pb.GeneratedMessage {
  factory WorksStorageInfo({
    $core.bool? configured,
    $core.String? remoteType,
    $core.String? path,
  }) {
    final result = WorksStorageInfo._();
    if (configured != null) result.configured = configured;
    if (remoteType != null) result.remoteType = remoteType;
    if (path != null) result.path = path;
    return result;
  }

  WorksStorageInfo._();

  factory WorksStorageInfo.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      WorksStorageInfo()..mergeFromBuffer(data, registry);
  factory WorksStorageInfo.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      WorksStorageInfo()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(_omitMessageNames ? '' : 'WorksStorageInfo',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'guardian.v1'),
      createEmptyInstance: WorksStorageInfo.$_createMessage)
    ..aOB(1, _omitFieldNames ? '' : 'configured')
    ..aOS(2, _omitFieldNames ? '' : 'remoteType')
    ..aOS(3, _omitFieldNames ? '' : 'path')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  WorksStorageInfo clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  WorksStorageInfo copyWith(void Function(WorksStorageInfo) updates) =>
      super.copyWith((message) => updates(message as WorksStorageInfo)) as WorksStorageInfo;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use WorksStorageInfo() / WorksStorageInfo.new instead')
  static WorksStorageInfo create() => WorksStorageInfo._();
  static $pb.GeneratedMessage $_createMessage() => WorksStorageInfo._();
  @$core.override
  WorksStorageInfo createEmptyInstance() => WorksStorageInfo._();
  @$core.pragma('dart2js:noInline')
  static WorksStorageInfo getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<WorksStorageInfo>(WorksStorageInfo.$_createMessage);
  static WorksStorageInfo? _defaultInstance;

  @$pb.TagNumber(1)
  $core.bool get configured => $_getBF(0);
  @$pb.TagNumber(1)
  set configured($core.bool value) => $_setBool(0, value);
  @$pb.TagNumber(1)
  $core.bool hasConfigured() => $_has(0);
  @$pb.TagNumber(1)
  void clearConfigured() => $_clearField(1);

  /// The remote's `type` (drive, dropbox, webdav, …); empty when not configured.
  @$pb.TagNumber(2)
  $core.String get remoteType => $_getSZ(1);
  @$pb.TagNumber(2)
  set remoteType($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasRemoteType() => $_has(1);
  @$pb.TagNumber(2)
  void clearRemoteType() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get path => $_getSZ(2);
  @$pb.TagNumber(3)
  set path($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasPath() => $_has(2);
  @$pb.TagNumber(3)
  void clearPath() => $_clearField(3);
}

class LocalWhitelistInfo extends $pb.GeneratedMessage {
  factory LocalWhitelistInfo({
    $fixnum.Int64? computerId,
    $core.bool? reported,
    $core.Iterable<$core.String>? apps,
    $fixnum.Int64? reportedAtUnix,
    $core.bool? pending,
    $core.Iterable<$core.String>? pendingApps,
    $core.String? error,
    $core.bool? online,
    $core.bool? editableNow,
  }) {
    final result = LocalWhitelistInfo._();
    if (computerId != null) result.computerId = computerId;
    if (reported != null) result.reported = reported;
    if (apps != null) result.apps.addAll(apps);
    if (reportedAtUnix != null) result.reportedAtUnix = reportedAtUnix;
    if (pending != null) result.pending = pending;
    if (pendingApps != null) result.pendingApps.addAll(pendingApps);
    if (error != null) result.error = error;
    if (online != null) result.online = online;
    if (editableNow != null) result.editableNow = editableNow;
    return result;
  }

  LocalWhitelistInfo._();

  factory LocalWhitelistInfo.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      LocalWhitelistInfo()..mergeFromBuffer(data, registry);
  factory LocalWhitelistInfo.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      LocalWhitelistInfo()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(_omitMessageNames ? '' : 'LocalWhitelistInfo',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'guardian.v1'),
      createEmptyInstance: LocalWhitelistInfo.$_createMessage)
    ..a<$fixnum.Int64>(1, _omitFieldNames ? '' : 'computerId', $pb.PbFieldType.OU6,
        defaultOrMaker: $fixnum.Int64.ZERO)
    ..aOB(2, _omitFieldNames ? '' : 'reported')
    ..pPS(3, _omitFieldNames ? '' : 'apps')
    ..aInt64(4, _omitFieldNames ? '' : 'reportedAtUnix')
    ..aOB(5, _omitFieldNames ? '' : 'pending')
    ..pPS(6, _omitFieldNames ? '' : 'pendingApps')
    ..aOS(7, _omitFieldNames ? '' : 'error')
    ..aOB(8, _omitFieldNames ? '' : 'online')
    ..aOB(9, _omitFieldNames ? '' : 'editableNow')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  LocalWhitelistInfo clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  LocalWhitelistInfo copyWith(void Function(LocalWhitelistInfo) updates) =>
      super.copyWith((message) => updates(message as LocalWhitelistInfo)) as LocalWhitelistInfo;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use LocalWhitelistInfo() / LocalWhitelistInfo.new instead')
  static LocalWhitelistInfo create() => LocalWhitelistInfo._();
  static $pb.GeneratedMessage $_createMessage() => LocalWhitelistInfo._();
  @$core.override
  LocalWhitelistInfo createEmptyInstance() => LocalWhitelistInfo._();
  @$core.pragma('dart2js:noInline')
  static LocalWhitelistInfo getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<LocalWhitelistInfo>(LocalWhitelistInfo.$_createMessage);
  static LocalWhitelistInfo? _defaultInstance;

  @$pb.TagNumber(1)
  $fixnum.Int64 get computerId => $_getI64(0);
  @$pb.TagNumber(1)
  set computerId($fixnum.Int64 value) => $_setInt64(0, value);
  @$pb.TagNumber(1)
  $core.bool hasComputerId() => $_has(0);
  @$pb.TagNumber(1)
  void clearComputerId() => $_clearField(1);

  /// Whether the agent ever reported its list (older agents do not).
  @$pb.TagNumber(2)
  $core.bool get reported => $_getBF(1);
  @$pb.TagNumber(2)
  set reported($core.bool value) => $_setBool(1, value);
  @$pb.TagNumber(2)
  $core.bool hasReported() => $_has(1);
  @$pb.TagNumber(2)
  void clearReported() => $_clearField(2);

  /// The list on the computer, as last reported.
  @$pb.TagNumber(3)
  $pb.PbList<$core.String> get apps => $_getList(2);

  /// When it was last reported (Unix seconds); 0 = never.
  @$pb.TagNumber(4)
  $fixnum.Int64 get reportedAtUnix => $_getI64(3);
  @$pb.TagNumber(4)
  set reportedAtUnix($fixnum.Int64 value) => $_setInt64(3, value);
  @$pb.TagNumber(4)
  $core.bool hasReportedAtUnix() => $_has(3);
  @$pb.TagNumber(4)
  void clearReportedAtUnix() => $_clearField(4);

  /// A change not applied by the computer yet.
  @$pb.TagNumber(5)
  $core.bool get pending => $_getBF(4);
  @$pb.TagNumber(5)
  set pending($core.bool value) => $_setBool(4, value);
  @$pb.TagNumber(5)
  $core.bool hasPending() => $_has(4);
  @$pb.TagNumber(5)
  void clearPending() => $_clearField(5);

  @$pb.TagNumber(6)
  $pb.PbList<$core.String> get pendingApps => $_getList(5);

  /// Why the last change could not be written on the computer; empty = none.
  @$pb.TagNumber(7)
  $core.String get error => $_getSZ(6);
  @$pb.TagNumber(7)
  set error($core.String value) => $_setString(6, value);
  @$pb.TagNumber(7)
  $core.bool hasError() => $_has(6);
  @$pb.TagNumber(7)
  void clearError() => $_clearField(7);

  @$pb.TagNumber(8)
  $core.bool get online => $_getBF(7);
  @$pb.TagNumber(8)
  set online($core.bool value) => $_setBool(7, value);
  @$pb.TagNumber(8)
  $core.bool hasOnline() => $_has(7);
  @$pb.TagNumber(8)
  void clearOnline() => $_clearField(8);

  /// Online and the agent can apply changes (`local.whitelist` capability).
  @$pb.TagNumber(9)
  $core.bool get editableNow => $_getBF(8);
  @$pb.TagNumber(9)
  set editableNow($core.bool value) => $_setBool(8, value);
  @$pb.TagNumber(9)
  $core.bool hasEditableNow() => $_has(8);
  @$pb.TagNumber(9)
  void clearEditableNow() => $_clearField(9);
}

class SetRoomProfileRequest extends $pb.GeneratedMessage {
  factory SetRoomProfileRequest({
    $fixnum.Int64? roomId,
    $fixnum.Int64? profileId,
  }) {
    final result = SetRoomProfileRequest._();
    if (roomId != null) result.roomId = roomId;
    if (profileId != null) result.profileId = profileId;
    return result;
  }

  SetRoomProfileRequest._();

  factory SetRoomProfileRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SetRoomProfileRequest()..mergeFromBuffer(data, registry);
  factory SetRoomProfileRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SetRoomProfileRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SetRoomProfileRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'guardian.v1'),
      createEmptyInstance: SetRoomProfileRequest.$_createMessage)
    ..aInt64(1, _omitFieldNames ? '' : 'roomId')
    ..aInt64(2, _omitFieldNames ? '' : 'profileId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SetRoomProfileRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SetRoomProfileRequest copyWith(void Function(SetRoomProfileRequest) updates) =>
      super.copyWith((message) => updates(message as SetRoomProfileRequest))
          as SetRoomProfileRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use SetRoomProfileRequest() / SetRoomProfileRequest.new instead')
  static SetRoomProfileRequest create() => SetRoomProfileRequest._();
  static $pb.GeneratedMessage $_createMessage() => SetRoomProfileRequest._();
  @$core.override
  SetRoomProfileRequest createEmptyInstance() => SetRoomProfileRequest._();
  @$core.pragma('dart2js:noInline')
  static SetRoomProfileRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<SetRoomProfileRequest>(
          SetRoomProfileRequest.$_createMessage);
  static SetRoomProfileRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $fixnum.Int64 get roomId => $_getI64(0);
  @$pb.TagNumber(1)
  set roomId($fixnum.Int64 value) => $_setInt64(0, value);
  @$pb.TagNumber(1)
  $core.bool hasRoomId() => $_has(0);
  @$pb.TagNumber(1)
  void clearRoomId() => $_clearField(1);

  @$pb.TagNumber(2)
  $fixnum.Int64 get profileId => $_getI64(1);
  @$pb.TagNumber(2)
  set profileId($fixnum.Int64 value) => $_setInt64(1, value);
  @$pb.TagNumber(2)
  $core.bool hasProfileId() => $_has(1);
  @$pb.TagNumber(2)
  void clearProfileId() => $_clearField(2);
}

class SetRoomPowerRequest extends $pb.GeneratedMessage {
  factory SetRoomPowerRequest({
    $fixnum.Int64? roomId,
    $core.bool? powerOff,
  }) {
    final result = SetRoomPowerRequest._();
    if (roomId != null) result.roomId = roomId;
    if (powerOff != null) result.powerOff = powerOff;
    return result;
  }

  SetRoomPowerRequest._();

  factory SetRoomPowerRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SetRoomPowerRequest()..mergeFromBuffer(data, registry);
  factory SetRoomPowerRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SetRoomPowerRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(_omitMessageNames ? '' : 'SetRoomPowerRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'guardian.v1'),
      createEmptyInstance: SetRoomPowerRequest.$_createMessage)
    ..aInt64(1, _omitFieldNames ? '' : 'roomId')
    ..aOB(2, _omitFieldNames ? '' : 'powerOff')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SetRoomPowerRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SetRoomPowerRequest copyWith(void Function(SetRoomPowerRequest) updates) =>
      super.copyWith((message) => updates(message as SetRoomPowerRequest)) as SetRoomPowerRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use SetRoomPowerRequest() / SetRoomPowerRequest.new instead')
  static SetRoomPowerRequest create() => SetRoomPowerRequest._();
  static $pb.GeneratedMessage $_createMessage() => SetRoomPowerRequest._();
  @$core.override
  SetRoomPowerRequest createEmptyInstance() => SetRoomPowerRequest._();
  @$core.pragma('dart2js:noInline')
  static SetRoomPowerRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SetRoomPowerRequest>(SetRoomPowerRequest.$_createMessage);
  static SetRoomPowerRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $fixnum.Int64 get roomId => $_getI64(0);
  @$pb.TagNumber(1)
  set roomId($fixnum.Int64 value) => $_setInt64(0, value);
  @$pb.TagNumber(1)
  $core.bool hasRoomId() => $_has(0);
  @$pb.TagNumber(1)
  void clearRoomId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.bool get powerOff => $_getBF(1);
  @$pb.TagNumber(2)
  set powerOff($core.bool value) => $_setBool(1, value);
  @$pb.TagNumber(2)
  $core.bool hasPowerOff() => $_has(1);
  @$pb.TagNumber(2)
  void clearPowerOff() => $_clearField(2);
}

class ComputerIds extends $pb.GeneratedMessage {
  factory ComputerIds({
    $core.Iterable<$fixnum.Int64>? ids,
  }) {
    final result = ComputerIds._();
    if (ids != null) result.ids.addAll(ids);
    return result;
  }

  ComputerIds._();

  factory ComputerIds.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ComputerIds()..mergeFromBuffer(data, registry);
  factory ComputerIds.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ComputerIds()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(_omitMessageNames ? '' : 'ComputerIds',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'guardian.v1'),
      createEmptyInstance: ComputerIds.$_createMessage)
    ..p<$fixnum.Int64>(1, _omitFieldNames ? '' : 'ids', $pb.PbFieldType.KU6)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ComputerIds clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ComputerIds copyWith(void Function(ComputerIds) updates) =>
      super.copyWith((message) => updates(message as ComputerIds)) as ComputerIds;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use ComputerIds() / ComputerIds.new instead')
  static ComputerIds create() => ComputerIds._();
  static $pb.GeneratedMessage $_createMessage() => ComputerIds._();
  @$core.override
  ComputerIds createEmptyInstance() => ComputerIds._();
  @$core.pragma('dart2js:noInline')
  static ComputerIds getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ComputerIds>(ComputerIds.$_createMessage);
  static ComputerIds? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<$fixnum.Int64> get ids => $_getList(0);
}

enum SendCommandRequest_Target { roomId, computers, notSet }

class SendCommandRequest extends $pb.GeneratedMessage {
  factory SendCommandRequest({
    $fixnum.Int64? roomId,
    ComputerIds? computers,
    $1.Command? command,
    $core.int? ttlSeconds,
  }) {
    final result = SendCommandRequest._();
    if (roomId != null) result.roomId = roomId;
    if (computers != null) result.computers = computers;
    if (command != null) result.command = command;
    if (ttlSeconds != null) result.ttlSeconds = ttlSeconds;
    return result;
  }

  SendCommandRequest._();

  factory SendCommandRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SendCommandRequest()..mergeFromBuffer(data, registry);
  factory SendCommandRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SendCommandRequest()..mergeFromJson(json, registry);

  static const $core.Map<$core.int, SendCommandRequest_Target> _SendCommandRequest_TargetByTag = {
    1: SendCommandRequest_Target.roomId,
    2: SendCommandRequest_Target.computers,
    0: SendCommandRequest_Target.notSet
  };
  static final $pb.BuilderInfo _i = $pb.BuilderInfo(_omitMessageNames ? '' : 'SendCommandRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'guardian.v1'),
      createEmptyInstance: SendCommandRequest.$_createMessage)
    ..oo(0, [1, 2])
    ..aInt64(1, _omitFieldNames ? '' : 'roomId')
    ..aOM<ComputerIds>(2, _omitFieldNames ? '' : 'computers',
        subBuilder: ComputerIds.$_createMessage)
    ..aOM<$1.Command>(3, _omitFieldNames ? '' : 'command', subBuilder: $1.Command.$_createMessage)
    ..aI(4, _omitFieldNames ? '' : 'ttlSeconds', fieldType: $pb.PbFieldType.OU3)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SendCommandRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SendCommandRequest copyWith(void Function(SendCommandRequest) updates) =>
      super.copyWith((message) => updates(message as SendCommandRequest)) as SendCommandRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use SendCommandRequest() / SendCommandRequest.new instead')
  static SendCommandRequest create() => SendCommandRequest._();
  static $pb.GeneratedMessage $_createMessage() => SendCommandRequest._();
  @$core.override
  SendCommandRequest createEmptyInstance() => SendCommandRequest._();
  @$core.pragma('dart2js:noInline')
  static SendCommandRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SendCommandRequest>(SendCommandRequest.$_createMessage);
  static SendCommandRequest? _defaultInstance;

  @$pb.TagNumber(1)
  @$pb.TagNumber(2)
  SendCommandRequest_Target whichTarget() => _SendCommandRequest_TargetByTag[$_whichOneof(0)]!;
  @$pb.TagNumber(1)
  @$pb.TagNumber(2)
  void clearTarget() => $_clearField($_whichOneof(0));

  @$pb.TagNumber(1)
  $fixnum.Int64 get roomId => $_getI64(0);
  @$pb.TagNumber(1)
  set roomId($fixnum.Int64 value) => $_setInt64(0, value);
  @$pb.TagNumber(1)
  $core.bool hasRoomId() => $_has(0);
  @$pb.TagNumber(1)
  void clearRoomId() => $_clearField(1);

  @$pb.TagNumber(2)
  ComputerIds get computers => $_getN(1);
  @$pb.TagNumber(2)
  set computers(ComputerIds value) => $_setField(2, value);
  @$pb.TagNumber(2)
  $core.bool hasComputers() => $_has(1);
  @$pb.TagNumber(2)
  void clearComputers() => $_clearField(2);
  @$pb.TagNumber(2)
  ComputerIds ensureComputers() => $_ensure(1);

  @$pb.TagNumber(3)
  $1.Command get command => $_getN(2);
  @$pb.TagNumber(3)
  set command($1.Command value) => $_setField(3, value);
  @$pb.TagNumber(3)
  $core.bool hasCommand() => $_has(2);
  @$pb.TagNumber(3)
  void clearCommand() => $_clearField(3);
  @$pb.TagNumber(3)
  $1.Command ensureCommand() => $_ensure(2);

  @$pb.TagNumber(4)
  $core.int get ttlSeconds => $_getIZ(3);
  @$pb.TagNumber(4)
  set ttlSeconds($core.int value) => $_setUnsignedInt32(3, value);
  @$pb.TagNumber(4)
  $core.bool hasTtlSeconds() => $_has(3);
  @$pb.TagNumber(4)
  void clearTtlSeconds() => $_clearField(4);
}

class SendCommandResponse extends $pb.GeneratedMessage {
  factory SendCommandResponse({
    $core.String? commandId,
  }) {
    final result = SendCommandResponse._();
    if (commandId != null) result.commandId = commandId;
    return result;
  }

  SendCommandResponse._();

  factory SendCommandResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SendCommandResponse()..mergeFromBuffer(data, registry);
  factory SendCommandResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SendCommandResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(_omitMessageNames ? '' : 'SendCommandResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'guardian.v1'),
      createEmptyInstance: SendCommandResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'commandId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SendCommandResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SendCommandResponse copyWith(void Function(SendCommandResponse) updates) =>
      super.copyWith((message) => updates(message as SendCommandResponse)) as SendCommandResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use SendCommandResponse() / SendCommandResponse.new instead')
  static SendCommandResponse create() => SendCommandResponse._();
  static $pb.GeneratedMessage $_createMessage() => SendCommandResponse._();
  @$core.override
  SendCommandResponse createEmptyInstance() => SendCommandResponse._();
  @$core.pragma('dart2js:noInline')
  static SendCommandResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SendCommandResponse>(SendCommandResponse.$_createMessage);
  static SendCommandResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get commandId => $_getSZ(0);
  @$pb.TagNumber(1)
  set commandId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasCommandId() => $_has(0);
  @$pb.TagNumber(1)
  void clearCommandId() => $_clearField(1);
}

class GetCommandRequest extends $pb.GeneratedMessage {
  factory GetCommandRequest({
    $core.String? commandId,
  }) {
    final result = GetCommandRequest._();
    if (commandId != null) result.commandId = commandId;
    return result;
  }

  GetCommandRequest._();

  factory GetCommandRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetCommandRequest()..mergeFromBuffer(data, registry);
  factory GetCommandRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetCommandRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(_omitMessageNames ? '' : 'GetCommandRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'guardian.v1'),
      createEmptyInstance: GetCommandRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'commandId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetCommandRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetCommandRequest copyWith(void Function(GetCommandRequest) updates) =>
      super.copyWith((message) => updates(message as GetCommandRequest)) as GetCommandRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use GetCommandRequest() / GetCommandRequest.new instead')
  static GetCommandRequest create() => GetCommandRequest._();
  static $pb.GeneratedMessage $_createMessage() => GetCommandRequest._();
  @$core.override
  GetCommandRequest createEmptyInstance() => GetCommandRequest._();
  @$core.pragma('dart2js:noInline')
  static GetCommandRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetCommandRequest>(GetCommandRequest.$_createMessage);
  static GetCommandRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get commandId => $_getSZ(0);
  @$pb.TagNumber(1)
  set commandId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasCommandId() => $_has(0);
  @$pb.TagNumber(1)
  void clearCommandId() => $_clearField(1);
}

class ComputerResult extends $pb.GeneratedMessage {
  factory ComputerResult({
    $fixnum.Int64? computerId,
    $1.ResultStatus? status,
    $core.String? detail,
  }) {
    final result = ComputerResult._();
    if (computerId != null) result.computerId = computerId;
    if (status != null) result.status = status;
    if (detail != null) result.detail = detail;
    return result;
  }

  ComputerResult._();

  factory ComputerResult.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ComputerResult()..mergeFromBuffer(data, registry);
  factory ComputerResult.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ComputerResult()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(_omitMessageNames ? '' : 'ComputerResult',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'guardian.v1'),
      createEmptyInstance: ComputerResult.$_createMessage)
    ..a<$fixnum.Int64>(1, _omitFieldNames ? '' : 'computerId', $pb.PbFieldType.OU6,
        defaultOrMaker: $fixnum.Int64.ZERO)
    ..aE<$1.ResultStatus>(2, _omitFieldNames ? '' : 'status', enumValues: $1.ResultStatus.values)
    ..aOS(3, _omitFieldNames ? '' : 'detail')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ComputerResult clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ComputerResult copyWith(void Function(ComputerResult) updates) =>
      super.copyWith((message) => updates(message as ComputerResult)) as ComputerResult;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use ComputerResult() / ComputerResult.new instead')
  static ComputerResult create() => ComputerResult._();
  static $pb.GeneratedMessage $_createMessage() => ComputerResult._();
  @$core.override
  ComputerResult createEmptyInstance() => ComputerResult._();
  @$core.pragma('dart2js:noInline')
  static ComputerResult getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ComputerResult>(ComputerResult.$_createMessage);
  static ComputerResult? _defaultInstance;

  @$pb.TagNumber(1)
  $fixnum.Int64 get computerId => $_getI64(0);
  @$pb.TagNumber(1)
  set computerId($fixnum.Int64 value) => $_setInt64(0, value);
  @$pb.TagNumber(1)
  $core.bool hasComputerId() => $_has(0);
  @$pb.TagNumber(1)
  void clearComputerId() => $_clearField(1);

  @$pb.TagNumber(2)
  $1.ResultStatus get status => $_getN(1);
  @$pb.TagNumber(2)
  set status($1.ResultStatus value) => $_setField(2, value);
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

class CommandStatus extends $pb.GeneratedMessage {
  factory CommandStatus({
    $core.String? commandId,
    $1.Command? command,
    $fixnum.Int64? createdAtUnix,
    $fixnum.Int64? expiresAtUnix,
    $core.Iterable<ComputerResult>? results,
  }) {
    final result = CommandStatus._();
    if (commandId != null) result.commandId = commandId;
    if (command != null) result.command = command;
    if (createdAtUnix != null) result.createdAtUnix = createdAtUnix;
    if (expiresAtUnix != null) result.expiresAtUnix = expiresAtUnix;
    if (results != null) result.results.addAll(results);
    return result;
  }

  CommandStatus._();

  factory CommandStatus.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CommandStatus()..mergeFromBuffer(data, registry);
  factory CommandStatus.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CommandStatus()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(_omitMessageNames ? '' : 'CommandStatus',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'guardian.v1'),
      createEmptyInstance: CommandStatus.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'commandId')
    ..aOM<$1.Command>(2, _omitFieldNames ? '' : 'command', subBuilder: $1.Command.$_createMessage)
    ..aInt64(3, _omitFieldNames ? '' : 'createdAtUnix')
    ..aInt64(4, _omitFieldNames ? '' : 'expiresAtUnix')
    ..pPM<ComputerResult>(5, _omitFieldNames ? '' : 'results',
        subBuilder: ComputerResult.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CommandStatus clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CommandStatus copyWith(void Function(CommandStatus) updates) =>
      super.copyWith((message) => updates(message as CommandStatus)) as CommandStatus;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use CommandStatus() / CommandStatus.new instead')
  static CommandStatus create() => CommandStatus._();
  static $pb.GeneratedMessage $_createMessage() => CommandStatus._();
  @$core.override
  CommandStatus createEmptyInstance() => CommandStatus._();
  @$core.pragma('dart2js:noInline')
  static CommandStatus getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CommandStatus>(CommandStatus.$_createMessage);
  static CommandStatus? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get commandId => $_getSZ(0);
  @$pb.TagNumber(1)
  set commandId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasCommandId() => $_has(0);
  @$pb.TagNumber(1)
  void clearCommandId() => $_clearField(1);

  @$pb.TagNumber(2)
  $1.Command get command => $_getN(1);
  @$pb.TagNumber(2)
  set command($1.Command value) => $_setField(2, value);
  @$pb.TagNumber(2)
  $core.bool hasCommand() => $_has(1);
  @$pb.TagNumber(2)
  void clearCommand() => $_clearField(2);
  @$pb.TagNumber(2)
  $1.Command ensureCommand() => $_ensure(1);

  @$pb.TagNumber(3)
  $fixnum.Int64 get createdAtUnix => $_getI64(2);
  @$pb.TagNumber(3)
  set createdAtUnix($fixnum.Int64 value) => $_setInt64(2, value);
  @$pb.TagNumber(3)
  $core.bool hasCreatedAtUnix() => $_has(2);
  @$pb.TagNumber(3)
  void clearCreatedAtUnix() => $_clearField(3);

  @$pb.TagNumber(4)
  $fixnum.Int64 get expiresAtUnix => $_getI64(3);
  @$pb.TagNumber(4)
  set expiresAtUnix($fixnum.Int64 value) => $_setInt64(3, value);
  @$pb.TagNumber(4)
  $core.bool hasExpiresAtUnix() => $_has(3);
  @$pb.TagNumber(4)
  void clearExpiresAtUnix() => $_clearField(4);

  @$pb.TagNumber(5)
  $pb.PbList<ComputerResult> get results => $_getList(4);
}

class ListKillsRequest extends $pb.GeneratedMessage {
  factory ListKillsRequest({
    $fixnum.Int64? computerId,
    $fixnum.Int64? roomId,
    $fixnum.Int64? sinceUnix,
    $core.int? limit,
  }) {
    final result = ListKillsRequest._();
    if (computerId != null) result.computerId = computerId;
    if (roomId != null) result.roomId = roomId;
    if (sinceUnix != null) result.sinceUnix = sinceUnix;
    if (limit != null) result.limit = limit;
    return result;
  }

  ListKillsRequest._();

  factory ListKillsRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListKillsRequest()..mergeFromBuffer(data, registry);
  factory ListKillsRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListKillsRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(_omitMessageNames ? '' : 'ListKillsRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'guardian.v1'),
      createEmptyInstance: ListKillsRequest.$_createMessage)
    ..a<$fixnum.Int64>(1, _omitFieldNames ? '' : 'computerId', $pb.PbFieldType.OU6,
        defaultOrMaker: $fixnum.Int64.ZERO)
    ..aInt64(2, _omitFieldNames ? '' : 'roomId')
    ..aInt64(3, _omitFieldNames ? '' : 'sinceUnix')
    ..aI(4, _omitFieldNames ? '' : 'limit', fieldType: $pb.PbFieldType.OU3)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListKillsRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListKillsRequest copyWith(void Function(ListKillsRequest) updates) =>
      super.copyWith((message) => updates(message as ListKillsRequest)) as ListKillsRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use ListKillsRequest() / ListKillsRequest.new instead')
  static ListKillsRequest create() => ListKillsRequest._();
  static $pb.GeneratedMessage $_createMessage() => ListKillsRequest._();
  @$core.override
  ListKillsRequest createEmptyInstance() => ListKillsRequest._();
  @$core.pragma('dart2js:noInline')
  static ListKillsRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ListKillsRequest>(ListKillsRequest.$_createMessage);
  static ListKillsRequest? _defaultInstance;

  /// 0 = every computer the caller may see (admins: all, teachers: their rooms).
  @$pb.TagNumber(1)
  $fixnum.Int64 get computerId => $_getI64(0);
  @$pb.TagNumber(1)
  set computerId($fixnum.Int64 value) => $_setInt64(0, value);
  @$pb.TagNumber(1)
  $core.bool hasComputerId() => $_has(0);
  @$pb.TagNumber(1)
  void clearComputerId() => $_clearField(1);

  /// 0 = any room.
  @$pb.TagNumber(2)
  $fixnum.Int64 get roomId => $_getI64(1);
  @$pb.TagNumber(2)
  set roomId($fixnum.Int64 value) => $_setInt64(1, value);
  @$pb.TagNumber(2)
  $core.bool hasRoomId() => $_has(1);
  @$pb.TagNumber(2)
  void clearRoomId() => $_clearField(2);

  /// Only minutes at or after this (Unix seconds); 0 = no limit.
  @$pb.TagNumber(3)
  $fixnum.Int64 get sinceUnix => $_getI64(2);
  @$pb.TagNumber(3)
  set sinceUnix($fixnum.Int64 value) => $_setInt64(2, value);
  @$pb.TagNumber(3)
  $core.bool hasSinceUnix() => $_has(2);
  @$pb.TagNumber(3)
  void clearSinceUnix() => $_clearField(3);

  /// Most rows returned, newest first; 0 = 500, at most 5000.
  @$pb.TagNumber(4)
  $core.int get limit => $_getIZ(3);
  @$pb.TagNumber(4)
  set limit($core.int value) => $_setUnsignedInt32(3, value);
  @$pb.TagNumber(4)
  $core.bool hasLimit() => $_has(3);
  @$pb.TagNumber(4)
  void clearLimit() => $_clearField(4);
}

/// Programs closed on one computer in one minute.
class Kill extends $pb.GeneratedMessage {
  factory Kill({
    $fixnum.Int64? computerId,
    $fixnum.Int64? minuteUnix,
    $core.String? name,
    $core.String? user,
    $core.int? count,
  }) {
    final result = Kill._();
    if (computerId != null) result.computerId = computerId;
    if (minuteUnix != null) result.minuteUnix = minuteUnix;
    if (name != null) result.name = name;
    if (user != null) result.user = user;
    if (count != null) result.count = count;
    return result;
  }

  Kill._();

  factory Kill.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Kill()..mergeFromBuffer(data, registry);
  factory Kill.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Kill()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(_omitMessageNames ? '' : 'Kill',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'guardian.v1'),
      createEmptyInstance: Kill.$_createMessage)
    ..a<$fixnum.Int64>(1, _omitFieldNames ? '' : 'computerId', $pb.PbFieldType.OU6,
        defaultOrMaker: $fixnum.Int64.ZERO)
    ..aInt64(2, _omitFieldNames ? '' : 'minuteUnix')
    ..aOS(3, _omitFieldNames ? '' : 'name')
    ..aOS(4, _omitFieldNames ? '' : 'user')
    ..aI(5, _omitFieldNames ? '' : 'count', fieldType: $pb.PbFieldType.OU3)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Kill clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Kill copyWith(void Function(Kill) updates) =>
      super.copyWith((message) => updates(message as Kill)) as Kill;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use Kill() / Kill.new instead')
  static Kill create() => Kill._();
  static $pb.GeneratedMessage $_createMessage() => Kill._();
  @$core.override
  Kill createEmptyInstance() => Kill._();
  @$core.pragma('dart2js:noInline')
  static Kill getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<Kill>(Kill.$_createMessage);
  static Kill? _defaultInstance;

  @$pb.TagNumber(1)
  $fixnum.Int64 get computerId => $_getI64(0);
  @$pb.TagNumber(1)
  set computerId($fixnum.Int64 value) => $_setInt64(0, value);
  @$pb.TagNumber(1)
  $core.bool hasComputerId() => $_has(0);
  @$pb.TagNumber(1)
  void clearComputerId() => $_clearField(1);

  /// Start of the minute (Unix seconds).
  @$pb.TagNumber(2)
  $fixnum.Int64 get minuteUnix => $_getI64(1);
  @$pb.TagNumber(2)
  set minuteUnix($fixnum.Int64 value) => $_setInt64(1, value);
  @$pb.TagNumber(2)
  $core.bool hasMinuteUnix() => $_has(1);
  @$pb.TagNumber(2)
  void clearMinuteUnix() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get name => $_getSZ(2);
  @$pb.TagNumber(3)
  set name($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasName() => $_has(2);
  @$pb.TagNumber(3)
  void clearName() => $_clearField(3);

  /// Empty when unknown.
  @$pb.TagNumber(4)
  $core.String get user => $_getSZ(3);
  @$pb.TagNumber(4)
  set user($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasUser() => $_has(3);
  @$pb.TagNumber(4)
  void clearUser() => $_clearField(4);

  /// Starts closed (kills less than 3 s apart count once).
  @$pb.TagNumber(5)
  $core.int get count => $_getIZ(4);
  @$pb.TagNumber(5)
  set count($core.int value) => $_setUnsignedInt32(4, value);
  @$pb.TagNumber(5)
  $core.bool hasCount() => $_has(4);
  @$pb.TagNumber(5)
  void clearCount() => $_clearField(5);
}

class KillList extends $pb.GeneratedMessage {
  factory KillList({
    $core.Iterable<Kill>? kills,
  }) {
    final result = KillList._();
    if (kills != null) result.kills.addAll(kills);
    return result;
  }

  KillList._();

  factory KillList.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      KillList()..mergeFromBuffer(data, registry);
  factory KillList.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      KillList()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(_omitMessageNames ? '' : 'KillList',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'guardian.v1'),
      createEmptyInstance: KillList.$_createMessage)
    ..pPM<Kill>(1, _omitFieldNames ? '' : 'kills', subBuilder: Kill.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  KillList clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  KillList copyWith(void Function(KillList) updates) =>
      super.copyWith((message) => updates(message as KillList)) as KillList;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use KillList() / KillList.new instead')
  static KillList create() => KillList._();
  static $pb.GeneratedMessage $_createMessage() => KillList._();
  @$core.override
  KillList createEmptyInstance() => KillList._();
  @$core.pragma('dart2js:noInline')
  static KillList getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<KillList>(KillList.$_createMessage);
  static KillList? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<Kill> get kills => $_getList(0);
}

class Snapshot extends $pb.GeneratedMessage {
  factory Snapshot({
    $core.Iterable<Room>? rooms,
    $core.Iterable<Computer>? computers,
    $core.Iterable<$1.Profile>? profiles,
  }) {
    final result = Snapshot._();
    if (rooms != null) result.rooms.addAll(rooms);
    if (computers != null) result.computers.addAll(computers);
    if (profiles != null) result.profiles.addAll(profiles);
    return result;
  }

  Snapshot._();

  factory Snapshot.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Snapshot()..mergeFromBuffer(data, registry);
  factory Snapshot.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Snapshot()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(_omitMessageNames ? '' : 'Snapshot',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'guardian.v1'),
      createEmptyInstance: Snapshot.$_createMessage)
    ..pPM<Room>(1, _omitFieldNames ? '' : 'rooms', subBuilder: Room.$_createMessage)
    ..pPM<Computer>(2, _omitFieldNames ? '' : 'computers', subBuilder: Computer.$_createMessage)
    ..pPM<$1.Profile>(3, _omitFieldNames ? '' : 'profiles', subBuilder: $1.Profile.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Snapshot clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Snapshot copyWith(void Function(Snapshot) updates) =>
      super.copyWith((message) => updates(message as Snapshot)) as Snapshot;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use Snapshot() / Snapshot.new instead')
  static Snapshot create() => Snapshot._();
  static $pb.GeneratedMessage $_createMessage() => Snapshot._();
  @$core.override
  Snapshot createEmptyInstance() => Snapshot._();
  @$core.pragma('dart2js:noInline')
  static Snapshot getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<Snapshot>(Snapshot.$_createMessage);
  static Snapshot? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<Room> get rooms => $_getList(0);

  @$pb.TagNumber(2)
  $pb.PbList<Computer> get computers => $_getList(1);

  @$pb.TagNumber(3)
  $pb.PbList<$1.Profile> get profiles => $_getList(2);
}

class ComputerResultEvent extends $pb.GeneratedMessage {
  factory ComputerResultEvent({
    $core.String? commandId,
    ComputerResult? result,
  }) {
    final result$ = ComputerResultEvent._();
    if (commandId != null) result$.commandId = commandId;
    if (result != null) result$.result = result;
    return result$;
  }

  ComputerResultEvent._();

  factory ComputerResultEvent.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ComputerResultEvent()..mergeFromBuffer(data, registry);
  factory ComputerResultEvent.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ComputerResultEvent()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(_omitMessageNames ? '' : 'ComputerResultEvent',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'guardian.v1'),
      createEmptyInstance: ComputerResultEvent.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'commandId')
    ..aOM<ComputerResult>(2, _omitFieldNames ? '' : 'result',
        subBuilder: ComputerResult.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ComputerResultEvent clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ComputerResultEvent copyWith(void Function(ComputerResultEvent) updates) =>
      super.copyWith((message) => updates(message as ComputerResultEvent)) as ComputerResultEvent;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use ComputerResultEvent() / ComputerResultEvent.new instead')
  static ComputerResultEvent create() => ComputerResultEvent._();
  static $pb.GeneratedMessage $_createMessage() => ComputerResultEvent._();
  @$core.override
  ComputerResultEvent createEmptyInstance() => ComputerResultEvent._();
  @$core.pragma('dart2js:noInline')
  static ComputerResultEvent getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ComputerResultEvent>(ComputerResultEvent.$_createMessage);
  static ComputerResultEvent? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get commandId => $_getSZ(0);
  @$pb.TagNumber(1)
  set commandId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasCommandId() => $_has(0);
  @$pb.TagNumber(1)
  void clearCommandId() => $_clearField(1);

  @$pb.TagNumber(2)
  ComputerResult get result => $_getN(1);
  @$pb.TagNumber(2)
  set result(ComputerResult value) => $_setField(2, value);
  @$pb.TagNumber(2)
  $core.bool hasResult() => $_has(1);
  @$pb.TagNumber(2)
  void clearResult() => $_clearField(2);
  @$pb.TagNumber(2)
  ComputerResult ensureResult() => $_ensure(1);
}

enum WatchEvent_Event {
  snapshot,
  computer,
  room,
  commandResult,
  computerRemoved,
  roomRemoved,
  notSet
}

class WatchEvent extends $pb.GeneratedMessage {
  factory WatchEvent({
    Snapshot? snapshot,
    Computer? computer,
    Room? room,
    ComputerResultEvent? commandResult,
    $fixnum.Int64? computerRemoved,
    $fixnum.Int64? roomRemoved,
  }) {
    final result = WatchEvent._();
    if (snapshot != null) result.snapshot = snapshot;
    if (computer != null) result.computer = computer;
    if (room != null) result.room = room;
    if (commandResult != null) result.commandResult = commandResult;
    if (computerRemoved != null) result.computerRemoved = computerRemoved;
    if (roomRemoved != null) result.roomRemoved = roomRemoved;
    return result;
  }

  WatchEvent._();

  factory WatchEvent.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      WatchEvent()..mergeFromBuffer(data, registry);
  factory WatchEvent.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      WatchEvent()..mergeFromJson(json, registry);

  static const $core.Map<$core.int, WatchEvent_Event> _WatchEvent_EventByTag = {
    1: WatchEvent_Event.snapshot,
    2: WatchEvent_Event.computer,
    3: WatchEvent_Event.room,
    4: WatchEvent_Event.commandResult,
    5: WatchEvent_Event.computerRemoved,
    6: WatchEvent_Event.roomRemoved,
    0: WatchEvent_Event.notSet
  };
  static final $pb.BuilderInfo _i = $pb.BuilderInfo(_omitMessageNames ? '' : 'WatchEvent',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'guardian.v1'),
      createEmptyInstance: WatchEvent.$_createMessage)
    ..oo(0, [1, 2, 3, 4, 5, 6])
    ..aOM<Snapshot>(1, _omitFieldNames ? '' : 'snapshot', subBuilder: Snapshot.$_createMessage)
    ..aOM<Computer>(2, _omitFieldNames ? '' : 'computer', subBuilder: Computer.$_createMessage)
    ..aOM<Room>(3, _omitFieldNames ? '' : 'room', subBuilder: Room.$_createMessage)
    ..aOM<ComputerResultEvent>(4, _omitFieldNames ? '' : 'commandResult',
        subBuilder: ComputerResultEvent.$_createMessage)
    ..a<$fixnum.Int64>(5, _omitFieldNames ? '' : 'computerRemoved', $pb.PbFieldType.OU6,
        defaultOrMaker: $fixnum.Int64.ZERO)
    ..aInt64(6, _omitFieldNames ? '' : 'roomRemoved')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  WatchEvent clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  WatchEvent copyWith(void Function(WatchEvent) updates) =>
      super.copyWith((message) => updates(message as WatchEvent)) as WatchEvent;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use WatchEvent() / WatchEvent.new instead')
  static WatchEvent create() => WatchEvent._();
  static $pb.GeneratedMessage $_createMessage() => WatchEvent._();
  @$core.override
  WatchEvent createEmptyInstance() => WatchEvent._();
  @$core.pragma('dart2js:noInline')
  static WatchEvent getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<WatchEvent>(WatchEvent.$_createMessage);
  static WatchEvent? _defaultInstance;

  @$pb.TagNumber(1)
  @$pb.TagNumber(2)
  @$pb.TagNumber(3)
  @$pb.TagNumber(4)
  @$pb.TagNumber(5)
  @$pb.TagNumber(6)
  WatchEvent_Event whichEvent() => _WatchEvent_EventByTag[$_whichOneof(0)]!;
  @$pb.TagNumber(1)
  @$pb.TagNumber(2)
  @$pb.TagNumber(3)
  @$pb.TagNumber(4)
  @$pb.TagNumber(5)
  @$pb.TagNumber(6)
  void clearEvent() => $_clearField($_whichOneof(0));

  @$pb.TagNumber(1)
  Snapshot get snapshot => $_getN(0);
  @$pb.TagNumber(1)
  set snapshot(Snapshot value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasSnapshot() => $_has(0);
  @$pb.TagNumber(1)
  void clearSnapshot() => $_clearField(1);
  @$pb.TagNumber(1)
  Snapshot ensureSnapshot() => $_ensure(0);

  /// Online / offline / updated.
  @$pb.TagNumber(2)
  Computer get computer => $_getN(1);
  @$pb.TagNumber(2)
  set computer(Computer value) => $_setField(2, value);
  @$pb.TagNumber(2)
  $core.bool hasComputer() => $_has(1);
  @$pb.TagNumber(2)
  void clearComputer() => $_clearField(2);
  @$pb.TagNumber(2)
  Computer ensureComputer() => $_ensure(1);

  @$pb.TagNumber(3)
  Room get room => $_getN(2);
  @$pb.TagNumber(3)
  set room(Room value) => $_setField(3, value);
  @$pb.TagNumber(3)
  $core.bool hasRoom() => $_has(2);
  @$pb.TagNumber(3)
  void clearRoom() => $_clearField(3);
  @$pb.TagNumber(3)
  Room ensureRoom() => $_ensure(2);

  @$pb.TagNumber(4)
  ComputerResultEvent get commandResult => $_getN(3);
  @$pb.TagNumber(4)
  set commandResult(ComputerResultEvent value) => $_setField(4, value);
  @$pb.TagNumber(4)
  $core.bool hasCommandResult() => $_has(3);
  @$pb.TagNumber(4)
  void clearCommandResult() => $_clearField(4);
  @$pb.TagNumber(4)
  ComputerResultEvent ensureCommandResult() => $_ensure(3);

  @$pb.TagNumber(5)
  $fixnum.Int64 get computerRemoved => $_getI64(4);
  @$pb.TagNumber(5)
  set computerRemoved($fixnum.Int64 value) => $_setInt64(4, value);
  @$pb.TagNumber(5)
  $core.bool hasComputerRemoved() => $_has(4);
  @$pb.TagNumber(5)
  void clearComputerRemoved() => $_clearField(5);

  @$pb.TagNumber(6)
  $fixnum.Int64 get roomRemoved => $_getI64(5);
  @$pb.TagNumber(6)
  set roomRemoved($fixnum.Int64 value) => $_setInt64(5, value);
  @$pb.TagNumber(6)
  $core.bool hasRoomRemoved() => $_has(5);
  @$pb.TagNumber(6)
  void clearRoomRemoved() => $_clearField(6);
}

const $core.bool _omitFieldNames = $core.bool.fromEnvironment('protobuf.omit_field_names');
const $core.bool _omitMessageNames = $core.bool.fromEnvironment('protobuf.omit_message_names');
