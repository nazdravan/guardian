// This is a generated file - do not edit.
//
// Generated from guardian/v1/api.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, prefer_relative_imports

import 'dart:async' as $async;
import 'dart:core' as $core;

import 'package:grpc/service_api.dart' as $grpc;
import 'package:protobuf/protobuf.dart' as $pb;

import 'api.pb.dart' as $0;
import 'common.pb.dart' as $1;

export 'api.pb.dart';

@$pb.GrpcServiceName('guardian.v1.Auth')
class AuthClient extends $grpc.Client {
  /// The hostname for this service.
  static const $core.String defaultHost = '';

  /// OAuth scopes needed for the client.
  static const $core.List<$core.String> oauthScopes = [
    '',
  ];

  AuthClient(super.channel, {super.options, super.interceptors});

  $grpc.ResponseFuture<$0.LoginResponse> init(
    $0.InitRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$init, request, options: options);
  }

  $grpc.ResponseFuture<$0.LoginResponse> login(
    $0.LoginRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$login, request, options: options);
  }

  $grpc.ResponseFuture<$0.Empty> logout(
    $0.Empty request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$logout, request, options: options);
  }

  $grpc.ResponseFuture<$0.Empty> changePassword(
    $0.ChangePasswordRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$changePassword, request, options: options);
  }

  $grpc.ResponseFuture<$0.User> whoAmI(
    $0.Empty request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$whoAmI, request, options: options);
  }

  $grpc.ResponseFuture<$0.EnrollConsoleResponse> enrollConsole(
    $0.EnrollConsoleRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$enrollConsole, request, options: options);
  }

  // method descriptors

  static final _$init = $grpc.ClientMethod<$0.InitRequest, $0.LoginResponse>(
      '/guardian.v1.Auth/Init',
      ($0.InitRequest value) => value.writeToBuffer(),
      $0.LoginResponse.fromBuffer);
  static final _$login = $grpc.ClientMethod<$0.LoginRequest, $0.LoginResponse>(
      '/guardian.v1.Auth/Login',
      ($0.LoginRequest value) => value.writeToBuffer(),
      $0.LoginResponse.fromBuffer);
  static final _$logout = $grpc.ClientMethod<$0.Empty, $0.Empty>(
      '/guardian.v1.Auth/Logout', ($0.Empty value) => value.writeToBuffer(), $0.Empty.fromBuffer);
  static final _$changePassword = $grpc.ClientMethod<$0.ChangePasswordRequest, $0.Empty>(
      '/guardian.v1.Auth/ChangePassword',
      ($0.ChangePasswordRequest value) => value.writeToBuffer(),
      $0.Empty.fromBuffer);
  static final _$whoAmI = $grpc.ClientMethod<$0.Empty, $0.User>(
      '/guardian.v1.Auth/WhoAmI', ($0.Empty value) => value.writeToBuffer(), $0.User.fromBuffer);
  static final _$enrollConsole =
      $grpc.ClientMethod<$0.EnrollConsoleRequest, $0.EnrollConsoleResponse>(
          '/guardian.v1.Auth/EnrollConsole',
          ($0.EnrollConsoleRequest value) => value.writeToBuffer(),
          $0.EnrollConsoleResponse.fromBuffer);
}

@$pb.GrpcServiceName('guardian.v1.Auth')
abstract class AuthServiceBase extends $grpc.Service {
  $core.String get $name => 'guardian.v1.Auth';

  AuthServiceBase() {
    $addMethod($grpc.ServiceMethod<$0.InitRequest, $0.LoginResponse>(
        'Init',
        init_Pre,
        false,
        false,
        ($core.List<$core.int> value) => $0.InitRequest.fromBuffer(value),
        ($0.LoginResponse value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.LoginRequest, $0.LoginResponse>(
        'Login',
        login_Pre,
        false,
        false,
        ($core.List<$core.int> value) => $0.LoginRequest.fromBuffer(value),
        ($0.LoginResponse value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.Empty, $0.Empty>(
        'Logout',
        logout_Pre,
        false,
        false,
        ($core.List<$core.int> value) => $0.Empty.fromBuffer(value),
        ($0.Empty value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.ChangePasswordRequest, $0.Empty>(
        'ChangePassword',
        changePassword_Pre,
        false,
        false,
        ($core.List<$core.int> value) => $0.ChangePasswordRequest.fromBuffer(value),
        ($0.Empty value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.Empty, $0.User>(
        'WhoAmI',
        whoAmI_Pre,
        false,
        false,
        ($core.List<$core.int> value) => $0.Empty.fromBuffer(value),
        ($0.User value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.EnrollConsoleRequest, $0.EnrollConsoleResponse>(
        'EnrollConsole',
        enrollConsole_Pre,
        false,
        false,
        ($core.List<$core.int> value) => $0.EnrollConsoleRequest.fromBuffer(value),
        ($0.EnrollConsoleResponse value) => value.writeToBuffer()));
  }

  $async.Future<$0.LoginResponse> init_Pre(
      $grpc.ServiceCall $call, $async.Future<$0.InitRequest> $request) async {
    return init($call, await $request);
  }

  $async.Future<$0.LoginResponse> init($grpc.ServiceCall call, $0.InitRequest request);

  $async.Future<$0.LoginResponse> login_Pre(
      $grpc.ServiceCall $call, $async.Future<$0.LoginRequest> $request) async {
    return login($call, await $request);
  }

  $async.Future<$0.LoginResponse> login($grpc.ServiceCall call, $0.LoginRequest request);

  $async.Future<$0.Empty> logout_Pre(
      $grpc.ServiceCall $call, $async.Future<$0.Empty> $request) async {
    return logout($call, await $request);
  }

  $async.Future<$0.Empty> logout($grpc.ServiceCall call, $0.Empty request);

  $async.Future<$0.Empty> changePassword_Pre(
      $grpc.ServiceCall $call, $async.Future<$0.ChangePasswordRequest> $request) async {
    return changePassword($call, await $request);
  }

  $async.Future<$0.Empty> changePassword($grpc.ServiceCall call, $0.ChangePasswordRequest request);

  $async.Future<$0.User> whoAmI_Pre(
      $grpc.ServiceCall $call, $async.Future<$0.Empty> $request) async {
    return whoAmI($call, await $request);
  }

  $async.Future<$0.User> whoAmI($grpc.ServiceCall call, $0.Empty request);

  $async.Future<$0.EnrollConsoleResponse> enrollConsole_Pre(
      $grpc.ServiceCall $call, $async.Future<$0.EnrollConsoleRequest> $request) async {
    return enrollConsole($call, await $request);
  }

  $async.Future<$0.EnrollConsoleResponse> enrollConsole(
      $grpc.ServiceCall call, $0.EnrollConsoleRequest request);
}

@$pb.GrpcServiceName('guardian.v1.Admin')
class AdminClient extends $grpc.Client {
  /// The hostname for this service.
  static const $core.String defaultHost = '';

  /// OAuth scopes needed for the client.
  static const $core.List<$core.String> oauthScopes = [
    '',
  ];

  AdminClient(super.channel, {super.options, super.interceptors});

  $grpc.ResponseFuture<$0.UserList> listUsers(
    $0.Empty request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$listUsers, request, options: options);
  }

  $grpc.ResponseFuture<$0.User> createUser(
    $0.CreateUserRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$createUser, request, options: options);
  }

  $grpc.ResponseFuture<$0.User> updateUser(
    $0.UpdateUserRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$updateUser, request, options: options);
  }

  $grpc.ResponseFuture<$0.User> setUserRooms(
    $0.SetUserRoomsRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$setUserRooms, request, options: options);
  }

  $grpc.ResponseFuture<$0.RoomList> listRooms(
    $0.Empty request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$listRooms, request, options: options);
  }

  $grpc.ResponseFuture<$0.Room> createRoom(
    $0.CreateRoomRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$createRoom, request, options: options);
  }

  $grpc.ResponseFuture<$0.Room> renameRoom(
    $0.RenameRoomRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$renameRoom, request, options: options);
  }

  $grpc.ResponseFuture<$0.Empty> deleteRoom(
    $0.IdRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$deleteRoom, request, options: options);
  }

  $grpc.ResponseFuture<$0.ProfileList> listProfiles(
    $0.Empty request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$listProfiles, request, options: options);
  }

  /// The id is ignored.
  $grpc.ResponseFuture<$1.Profile> createProfile(
    $1.Profile request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$createProfile, request, options: options);
  }

  $grpc.ResponseFuture<$1.Profile> updateProfile(
    $1.Profile request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$updateProfile, request, options: options);
  }

  $grpc.ResponseFuture<$0.Empty> deleteProfile(
    $0.IdRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$deleteProfile, request, options: options);
  }

  $grpc.ResponseFuture<$0.ComputerList> listComputers(
    $0.Empty request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$listComputers, request, options: options);
  }

  $grpc.ResponseFuture<$0.Computer> updateComputer(
    $0.UpdateComputerRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$updateComputer, request, options: options);
  }

  $grpc.ResponseFuture<$0.Empty> revokeComputer(
    $0.ComputerIdRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$revokeComputer, request, options: options);
  }

  $grpc.ResponseFuture<$0.EnrollCode> createEnrollCode(
    $0.CreateEnrollCodeRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$createEnrollCode, request, options: options);
  }

  $grpc.ResponseFuture<$0.ConsoleList> listConsoles(
    $0.Empty request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$listConsoles, request, options: options);
  }

  $grpc.ResponseFuture<$0.Empty> revokeConsole(
    $0.IdRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$revokeConsole, request, options: options);
  }

  $grpc.ResponseFuture<$0.Settings> getSettings(
    $0.Empty request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$getSettings, request, options: options);
  }

  $grpc.ResponseFuture<$0.Settings> updateSettings(
    $0.Settings request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$updateSettings, request, options: options);
  }

  /// A computer's local whitelist (whitelist.txt), as last reported by its agent.
  $grpc.ResponseFuture<$0.LocalWhitelistInfo> getLocalWhitelist(
    $0.ComputerIdRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$getLocalWhitelist, request, options: options);
  }

  /// Replaces it: sent now if the computer is online, else when it connects.
  $grpc.ResponseFuture<$0.LocalWhitelistInfo> setLocalWhitelist(
    $0.SetLocalWhitelistRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$setLocalWhitelist, request, options: options);
  }

  /// Where "Collect works" uploads (an rclone remote); the secret is never returned.
  $grpc.ResponseFuture<$0.WorksStorageInfo> getWorksStorage(
    $0.Empty request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$getWorksStorage, request, options: options);
  }

  $grpc.ResponseFuture<$0.WorksStorageInfo> setWorksStorage(
    $0.SetWorksStorageRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$setWorksStorage, request, options: options);
  }

  /// Agent self-update: what GitHub offers and what the agents are asked to run.
  $grpc.ResponseFuture<$0.AgentUpdateInfo> getAgentUpdate(
    $0.Empty request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$getAgentUpdate, request, options: options);
  }

  /// Asks GitHub now instead of waiting for the next check (every 6 h).
  $grpc.ResponseFuture<$0.AgentUpdateInfo> checkAgentUpdate(
    $0.Empty request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$checkAgentUpdate, request, options: options);
  }

  /// Every agent installs `version` now (online ones at once, the others when
  /// they connect); empty = stop asking.
  $grpc.ResponseFuture<$0.AgentUpdateInfo> setAgentUpdate(
    $0.SetAgentUpdateRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$setAgentUpdate, request, options: options);
  }

  /// Installs a newer server release on the server's own computer (Linux
  /// service); the server restarts. Progress: AgentUpdateInfo.server.
  $grpc.ResponseFuture<$0.AgentUpdateInfo> updateServer(
    $0.UpdateServerRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$updateServer, request, options: options);
  }

  // method descriptors

  static final _$listUsers = $grpc.ClientMethod<$0.Empty, $0.UserList>(
      '/guardian.v1.Admin/ListUsers',
      ($0.Empty value) => value.writeToBuffer(),
      $0.UserList.fromBuffer);
  static final _$createUser = $grpc.ClientMethod<$0.CreateUserRequest, $0.User>(
      '/guardian.v1.Admin/CreateUser',
      ($0.CreateUserRequest value) => value.writeToBuffer(),
      $0.User.fromBuffer);
  static final _$updateUser = $grpc.ClientMethod<$0.UpdateUserRequest, $0.User>(
      '/guardian.v1.Admin/UpdateUser',
      ($0.UpdateUserRequest value) => value.writeToBuffer(),
      $0.User.fromBuffer);
  static final _$setUserRooms = $grpc.ClientMethod<$0.SetUserRoomsRequest, $0.User>(
      '/guardian.v1.Admin/SetUserRooms',
      ($0.SetUserRoomsRequest value) => value.writeToBuffer(),
      $0.User.fromBuffer);
  static final _$listRooms = $grpc.ClientMethod<$0.Empty, $0.RoomList>(
      '/guardian.v1.Admin/ListRooms',
      ($0.Empty value) => value.writeToBuffer(),
      $0.RoomList.fromBuffer);
  static final _$createRoom = $grpc.ClientMethod<$0.CreateRoomRequest, $0.Room>(
      '/guardian.v1.Admin/CreateRoom',
      ($0.CreateRoomRequest value) => value.writeToBuffer(),
      $0.Room.fromBuffer);
  static final _$renameRoom = $grpc.ClientMethod<$0.RenameRoomRequest, $0.Room>(
      '/guardian.v1.Admin/RenameRoom',
      ($0.RenameRoomRequest value) => value.writeToBuffer(),
      $0.Room.fromBuffer);
  static final _$deleteRoom = $grpc.ClientMethod<$0.IdRequest, $0.Empty>(
      '/guardian.v1.Admin/DeleteRoom',
      ($0.IdRequest value) => value.writeToBuffer(),
      $0.Empty.fromBuffer);
  static final _$listProfiles = $grpc.ClientMethod<$0.Empty, $0.ProfileList>(
      '/guardian.v1.Admin/ListProfiles',
      ($0.Empty value) => value.writeToBuffer(),
      $0.ProfileList.fromBuffer);
  static final _$createProfile = $grpc.ClientMethod<$1.Profile, $1.Profile>(
      '/guardian.v1.Admin/CreateProfile',
      ($1.Profile value) => value.writeToBuffer(),
      $1.Profile.fromBuffer);
  static final _$updateProfile = $grpc.ClientMethod<$1.Profile, $1.Profile>(
      '/guardian.v1.Admin/UpdateProfile',
      ($1.Profile value) => value.writeToBuffer(),
      $1.Profile.fromBuffer);
  static final _$deleteProfile = $grpc.ClientMethod<$0.IdRequest, $0.Empty>(
      '/guardian.v1.Admin/DeleteProfile',
      ($0.IdRequest value) => value.writeToBuffer(),
      $0.Empty.fromBuffer);
  static final _$listComputers = $grpc.ClientMethod<$0.Empty, $0.ComputerList>(
      '/guardian.v1.Admin/ListComputers',
      ($0.Empty value) => value.writeToBuffer(),
      $0.ComputerList.fromBuffer);
  static final _$updateComputer = $grpc.ClientMethod<$0.UpdateComputerRequest, $0.Computer>(
      '/guardian.v1.Admin/UpdateComputer',
      ($0.UpdateComputerRequest value) => value.writeToBuffer(),
      $0.Computer.fromBuffer);
  static final _$revokeComputer = $grpc.ClientMethod<$0.ComputerIdRequest, $0.Empty>(
      '/guardian.v1.Admin/RevokeComputer',
      ($0.ComputerIdRequest value) => value.writeToBuffer(),
      $0.Empty.fromBuffer);
  static final _$createEnrollCode = $grpc.ClientMethod<$0.CreateEnrollCodeRequest, $0.EnrollCode>(
      '/guardian.v1.Admin/CreateEnrollCode',
      ($0.CreateEnrollCodeRequest value) => value.writeToBuffer(),
      $0.EnrollCode.fromBuffer);
  static final _$listConsoles = $grpc.ClientMethod<$0.Empty, $0.ConsoleList>(
      '/guardian.v1.Admin/ListConsoles',
      ($0.Empty value) => value.writeToBuffer(),
      $0.ConsoleList.fromBuffer);
  static final _$revokeConsole = $grpc.ClientMethod<$0.IdRequest, $0.Empty>(
      '/guardian.v1.Admin/RevokeConsole',
      ($0.IdRequest value) => value.writeToBuffer(),
      $0.Empty.fromBuffer);
  static final _$getSettings = $grpc.ClientMethod<$0.Empty, $0.Settings>(
      '/guardian.v1.Admin/GetSettings',
      ($0.Empty value) => value.writeToBuffer(),
      $0.Settings.fromBuffer);
  static final _$updateSettings = $grpc.ClientMethod<$0.Settings, $0.Settings>(
      '/guardian.v1.Admin/UpdateSettings',
      ($0.Settings value) => value.writeToBuffer(),
      $0.Settings.fromBuffer);
  static final _$getLocalWhitelist =
      $grpc.ClientMethod<$0.ComputerIdRequest, $0.LocalWhitelistInfo>(
          '/guardian.v1.Admin/GetLocalWhitelist',
          ($0.ComputerIdRequest value) => value.writeToBuffer(),
          $0.LocalWhitelistInfo.fromBuffer);
  static final _$setLocalWhitelist =
      $grpc.ClientMethod<$0.SetLocalWhitelistRequest, $0.LocalWhitelistInfo>(
          '/guardian.v1.Admin/SetLocalWhitelist',
          ($0.SetLocalWhitelistRequest value) => value.writeToBuffer(),
          $0.LocalWhitelistInfo.fromBuffer);
  static final _$getWorksStorage = $grpc.ClientMethod<$0.Empty, $0.WorksStorageInfo>(
      '/guardian.v1.Admin/GetWorksStorage',
      ($0.Empty value) => value.writeToBuffer(),
      $0.WorksStorageInfo.fromBuffer);
  static final _$setWorksStorage =
      $grpc.ClientMethod<$0.SetWorksStorageRequest, $0.WorksStorageInfo>(
          '/guardian.v1.Admin/SetWorksStorage',
          ($0.SetWorksStorageRequest value) => value.writeToBuffer(),
          $0.WorksStorageInfo.fromBuffer);
  static final _$getAgentUpdate = $grpc.ClientMethod<$0.Empty, $0.AgentUpdateInfo>(
      '/guardian.v1.Admin/GetAgentUpdate',
      ($0.Empty value) => value.writeToBuffer(),
      $0.AgentUpdateInfo.fromBuffer);
  static final _$checkAgentUpdate = $grpc.ClientMethod<$0.Empty, $0.AgentUpdateInfo>(
      '/guardian.v1.Admin/CheckAgentUpdate',
      ($0.Empty value) => value.writeToBuffer(),
      $0.AgentUpdateInfo.fromBuffer);
  static final _$setAgentUpdate = $grpc.ClientMethod<$0.SetAgentUpdateRequest, $0.AgentUpdateInfo>(
      '/guardian.v1.Admin/SetAgentUpdate',
      ($0.SetAgentUpdateRequest value) => value.writeToBuffer(),
      $0.AgentUpdateInfo.fromBuffer);
  static final _$updateServer = $grpc.ClientMethod<$0.UpdateServerRequest, $0.AgentUpdateInfo>(
      '/guardian.v1.Admin/UpdateServer',
      ($0.UpdateServerRequest value) => value.writeToBuffer(),
      $0.AgentUpdateInfo.fromBuffer);
}

@$pb.GrpcServiceName('guardian.v1.Admin')
abstract class AdminServiceBase extends $grpc.Service {
  $core.String get $name => 'guardian.v1.Admin';

  AdminServiceBase() {
    $addMethod($grpc.ServiceMethod<$0.Empty, $0.UserList>(
        'ListUsers',
        listUsers_Pre,
        false,
        false,
        ($core.List<$core.int> value) => $0.Empty.fromBuffer(value),
        ($0.UserList value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.CreateUserRequest, $0.User>(
        'CreateUser',
        createUser_Pre,
        false,
        false,
        ($core.List<$core.int> value) => $0.CreateUserRequest.fromBuffer(value),
        ($0.User value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.UpdateUserRequest, $0.User>(
        'UpdateUser',
        updateUser_Pre,
        false,
        false,
        ($core.List<$core.int> value) => $0.UpdateUserRequest.fromBuffer(value),
        ($0.User value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.SetUserRoomsRequest, $0.User>(
        'SetUserRooms',
        setUserRooms_Pre,
        false,
        false,
        ($core.List<$core.int> value) => $0.SetUserRoomsRequest.fromBuffer(value),
        ($0.User value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.Empty, $0.RoomList>(
        'ListRooms',
        listRooms_Pre,
        false,
        false,
        ($core.List<$core.int> value) => $0.Empty.fromBuffer(value),
        ($0.RoomList value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.CreateRoomRequest, $0.Room>(
        'CreateRoom',
        createRoom_Pre,
        false,
        false,
        ($core.List<$core.int> value) => $0.CreateRoomRequest.fromBuffer(value),
        ($0.Room value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.RenameRoomRequest, $0.Room>(
        'RenameRoom',
        renameRoom_Pre,
        false,
        false,
        ($core.List<$core.int> value) => $0.RenameRoomRequest.fromBuffer(value),
        ($0.Room value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.IdRequest, $0.Empty>(
        'DeleteRoom',
        deleteRoom_Pre,
        false,
        false,
        ($core.List<$core.int> value) => $0.IdRequest.fromBuffer(value),
        ($0.Empty value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.Empty, $0.ProfileList>(
        'ListProfiles',
        listProfiles_Pre,
        false,
        false,
        ($core.List<$core.int> value) => $0.Empty.fromBuffer(value),
        ($0.ProfileList value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$1.Profile, $1.Profile>(
        'CreateProfile',
        createProfile_Pre,
        false,
        false,
        ($core.List<$core.int> value) => $1.Profile.fromBuffer(value),
        ($1.Profile value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$1.Profile, $1.Profile>(
        'UpdateProfile',
        updateProfile_Pre,
        false,
        false,
        ($core.List<$core.int> value) => $1.Profile.fromBuffer(value),
        ($1.Profile value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.IdRequest, $0.Empty>(
        'DeleteProfile',
        deleteProfile_Pre,
        false,
        false,
        ($core.List<$core.int> value) => $0.IdRequest.fromBuffer(value),
        ($0.Empty value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.Empty, $0.ComputerList>(
        'ListComputers',
        listComputers_Pre,
        false,
        false,
        ($core.List<$core.int> value) => $0.Empty.fromBuffer(value),
        ($0.ComputerList value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.UpdateComputerRequest, $0.Computer>(
        'UpdateComputer',
        updateComputer_Pre,
        false,
        false,
        ($core.List<$core.int> value) => $0.UpdateComputerRequest.fromBuffer(value),
        ($0.Computer value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.ComputerIdRequest, $0.Empty>(
        'RevokeComputer',
        revokeComputer_Pre,
        false,
        false,
        ($core.List<$core.int> value) => $0.ComputerIdRequest.fromBuffer(value),
        ($0.Empty value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.CreateEnrollCodeRequest, $0.EnrollCode>(
        'CreateEnrollCode',
        createEnrollCode_Pre,
        false,
        false,
        ($core.List<$core.int> value) => $0.CreateEnrollCodeRequest.fromBuffer(value),
        ($0.EnrollCode value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.Empty, $0.ConsoleList>(
        'ListConsoles',
        listConsoles_Pre,
        false,
        false,
        ($core.List<$core.int> value) => $0.Empty.fromBuffer(value),
        ($0.ConsoleList value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.IdRequest, $0.Empty>(
        'RevokeConsole',
        revokeConsole_Pre,
        false,
        false,
        ($core.List<$core.int> value) => $0.IdRequest.fromBuffer(value),
        ($0.Empty value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.Empty, $0.Settings>(
        'GetSettings',
        getSettings_Pre,
        false,
        false,
        ($core.List<$core.int> value) => $0.Empty.fromBuffer(value),
        ($0.Settings value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.Settings, $0.Settings>(
        'UpdateSettings',
        updateSettings_Pre,
        false,
        false,
        ($core.List<$core.int> value) => $0.Settings.fromBuffer(value),
        ($0.Settings value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.ComputerIdRequest, $0.LocalWhitelistInfo>(
        'GetLocalWhitelist',
        getLocalWhitelist_Pre,
        false,
        false,
        ($core.List<$core.int> value) => $0.ComputerIdRequest.fromBuffer(value),
        ($0.LocalWhitelistInfo value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.SetLocalWhitelistRequest, $0.LocalWhitelistInfo>(
        'SetLocalWhitelist',
        setLocalWhitelist_Pre,
        false,
        false,
        ($core.List<$core.int> value) => $0.SetLocalWhitelistRequest.fromBuffer(value),
        ($0.LocalWhitelistInfo value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.Empty, $0.WorksStorageInfo>(
        'GetWorksStorage',
        getWorksStorage_Pre,
        false,
        false,
        ($core.List<$core.int> value) => $0.Empty.fromBuffer(value),
        ($0.WorksStorageInfo value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.SetWorksStorageRequest, $0.WorksStorageInfo>(
        'SetWorksStorage',
        setWorksStorage_Pre,
        false,
        false,
        ($core.List<$core.int> value) => $0.SetWorksStorageRequest.fromBuffer(value),
        ($0.WorksStorageInfo value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.Empty, $0.AgentUpdateInfo>(
        'GetAgentUpdate',
        getAgentUpdate_Pre,
        false,
        false,
        ($core.List<$core.int> value) => $0.Empty.fromBuffer(value),
        ($0.AgentUpdateInfo value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.Empty, $0.AgentUpdateInfo>(
        'CheckAgentUpdate',
        checkAgentUpdate_Pre,
        false,
        false,
        ($core.List<$core.int> value) => $0.Empty.fromBuffer(value),
        ($0.AgentUpdateInfo value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.SetAgentUpdateRequest, $0.AgentUpdateInfo>(
        'SetAgentUpdate',
        setAgentUpdate_Pre,
        false,
        false,
        ($core.List<$core.int> value) => $0.SetAgentUpdateRequest.fromBuffer(value),
        ($0.AgentUpdateInfo value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.UpdateServerRequest, $0.AgentUpdateInfo>(
        'UpdateServer',
        updateServer_Pre,
        false,
        false,
        ($core.List<$core.int> value) => $0.UpdateServerRequest.fromBuffer(value),
        ($0.AgentUpdateInfo value) => value.writeToBuffer()));
  }

  $async.Future<$0.UserList> listUsers_Pre(
      $grpc.ServiceCall $call, $async.Future<$0.Empty> $request) async {
    return listUsers($call, await $request);
  }

  $async.Future<$0.UserList> listUsers($grpc.ServiceCall call, $0.Empty request);

  $async.Future<$0.User> createUser_Pre(
      $grpc.ServiceCall $call, $async.Future<$0.CreateUserRequest> $request) async {
    return createUser($call, await $request);
  }

  $async.Future<$0.User> createUser($grpc.ServiceCall call, $0.CreateUserRequest request);

  $async.Future<$0.User> updateUser_Pre(
      $grpc.ServiceCall $call, $async.Future<$0.UpdateUserRequest> $request) async {
    return updateUser($call, await $request);
  }

  $async.Future<$0.User> updateUser($grpc.ServiceCall call, $0.UpdateUserRequest request);

  $async.Future<$0.User> setUserRooms_Pre(
      $grpc.ServiceCall $call, $async.Future<$0.SetUserRoomsRequest> $request) async {
    return setUserRooms($call, await $request);
  }

  $async.Future<$0.User> setUserRooms($grpc.ServiceCall call, $0.SetUserRoomsRequest request);

  $async.Future<$0.RoomList> listRooms_Pre(
      $grpc.ServiceCall $call, $async.Future<$0.Empty> $request) async {
    return listRooms($call, await $request);
  }

  $async.Future<$0.RoomList> listRooms($grpc.ServiceCall call, $0.Empty request);

  $async.Future<$0.Room> createRoom_Pre(
      $grpc.ServiceCall $call, $async.Future<$0.CreateRoomRequest> $request) async {
    return createRoom($call, await $request);
  }

  $async.Future<$0.Room> createRoom($grpc.ServiceCall call, $0.CreateRoomRequest request);

  $async.Future<$0.Room> renameRoom_Pre(
      $grpc.ServiceCall $call, $async.Future<$0.RenameRoomRequest> $request) async {
    return renameRoom($call, await $request);
  }

  $async.Future<$0.Room> renameRoom($grpc.ServiceCall call, $0.RenameRoomRequest request);

  $async.Future<$0.Empty> deleteRoom_Pre(
      $grpc.ServiceCall $call, $async.Future<$0.IdRequest> $request) async {
    return deleteRoom($call, await $request);
  }

  $async.Future<$0.Empty> deleteRoom($grpc.ServiceCall call, $0.IdRequest request);

  $async.Future<$0.ProfileList> listProfiles_Pre(
      $grpc.ServiceCall $call, $async.Future<$0.Empty> $request) async {
    return listProfiles($call, await $request);
  }

  $async.Future<$0.ProfileList> listProfiles($grpc.ServiceCall call, $0.Empty request);

  $async.Future<$1.Profile> createProfile_Pre(
      $grpc.ServiceCall $call, $async.Future<$1.Profile> $request) async {
    return createProfile($call, await $request);
  }

  $async.Future<$1.Profile> createProfile($grpc.ServiceCall call, $1.Profile request);

  $async.Future<$1.Profile> updateProfile_Pre(
      $grpc.ServiceCall $call, $async.Future<$1.Profile> $request) async {
    return updateProfile($call, await $request);
  }

  $async.Future<$1.Profile> updateProfile($grpc.ServiceCall call, $1.Profile request);

  $async.Future<$0.Empty> deleteProfile_Pre(
      $grpc.ServiceCall $call, $async.Future<$0.IdRequest> $request) async {
    return deleteProfile($call, await $request);
  }

  $async.Future<$0.Empty> deleteProfile($grpc.ServiceCall call, $0.IdRequest request);

  $async.Future<$0.ComputerList> listComputers_Pre(
      $grpc.ServiceCall $call, $async.Future<$0.Empty> $request) async {
    return listComputers($call, await $request);
  }

  $async.Future<$0.ComputerList> listComputers($grpc.ServiceCall call, $0.Empty request);

  $async.Future<$0.Computer> updateComputer_Pre(
      $grpc.ServiceCall $call, $async.Future<$0.UpdateComputerRequest> $request) async {
    return updateComputer($call, await $request);
  }

  $async.Future<$0.Computer> updateComputer(
      $grpc.ServiceCall call, $0.UpdateComputerRequest request);

  $async.Future<$0.Empty> revokeComputer_Pre(
      $grpc.ServiceCall $call, $async.Future<$0.ComputerIdRequest> $request) async {
    return revokeComputer($call, await $request);
  }

  $async.Future<$0.Empty> revokeComputer($grpc.ServiceCall call, $0.ComputerIdRequest request);

  $async.Future<$0.EnrollCode> createEnrollCode_Pre(
      $grpc.ServiceCall $call, $async.Future<$0.CreateEnrollCodeRequest> $request) async {
    return createEnrollCode($call, await $request);
  }

  $async.Future<$0.EnrollCode> createEnrollCode(
      $grpc.ServiceCall call, $0.CreateEnrollCodeRequest request);

  $async.Future<$0.ConsoleList> listConsoles_Pre(
      $grpc.ServiceCall $call, $async.Future<$0.Empty> $request) async {
    return listConsoles($call, await $request);
  }

  $async.Future<$0.ConsoleList> listConsoles($grpc.ServiceCall call, $0.Empty request);

  $async.Future<$0.Empty> revokeConsole_Pre(
      $grpc.ServiceCall $call, $async.Future<$0.IdRequest> $request) async {
    return revokeConsole($call, await $request);
  }

  $async.Future<$0.Empty> revokeConsole($grpc.ServiceCall call, $0.IdRequest request);

  $async.Future<$0.Settings> getSettings_Pre(
      $grpc.ServiceCall $call, $async.Future<$0.Empty> $request) async {
    return getSettings($call, await $request);
  }

  $async.Future<$0.Settings> getSettings($grpc.ServiceCall call, $0.Empty request);

  $async.Future<$0.Settings> updateSettings_Pre(
      $grpc.ServiceCall $call, $async.Future<$0.Settings> $request) async {
    return updateSettings($call, await $request);
  }

  $async.Future<$0.Settings> updateSettings($grpc.ServiceCall call, $0.Settings request);

  $async.Future<$0.LocalWhitelistInfo> getLocalWhitelist_Pre(
      $grpc.ServiceCall $call, $async.Future<$0.ComputerIdRequest> $request) async {
    return getLocalWhitelist($call, await $request);
  }

  $async.Future<$0.LocalWhitelistInfo> getLocalWhitelist(
      $grpc.ServiceCall call, $0.ComputerIdRequest request);

  $async.Future<$0.LocalWhitelistInfo> setLocalWhitelist_Pre(
      $grpc.ServiceCall $call, $async.Future<$0.SetLocalWhitelistRequest> $request) async {
    return setLocalWhitelist($call, await $request);
  }

  $async.Future<$0.LocalWhitelistInfo> setLocalWhitelist(
      $grpc.ServiceCall call, $0.SetLocalWhitelistRequest request);

  $async.Future<$0.WorksStorageInfo> getWorksStorage_Pre(
      $grpc.ServiceCall $call, $async.Future<$0.Empty> $request) async {
    return getWorksStorage($call, await $request);
  }

  $async.Future<$0.WorksStorageInfo> getWorksStorage($grpc.ServiceCall call, $0.Empty request);

  $async.Future<$0.WorksStorageInfo> setWorksStorage_Pre(
      $grpc.ServiceCall $call, $async.Future<$0.SetWorksStorageRequest> $request) async {
    return setWorksStorage($call, await $request);
  }

  $async.Future<$0.WorksStorageInfo> setWorksStorage(
      $grpc.ServiceCall call, $0.SetWorksStorageRequest request);

  $async.Future<$0.AgentUpdateInfo> getAgentUpdate_Pre(
      $grpc.ServiceCall $call, $async.Future<$0.Empty> $request) async {
    return getAgentUpdate($call, await $request);
  }

  $async.Future<$0.AgentUpdateInfo> getAgentUpdate($grpc.ServiceCall call, $0.Empty request);

  $async.Future<$0.AgentUpdateInfo> checkAgentUpdate_Pre(
      $grpc.ServiceCall $call, $async.Future<$0.Empty> $request) async {
    return checkAgentUpdate($call, await $request);
  }

  $async.Future<$0.AgentUpdateInfo> checkAgentUpdate($grpc.ServiceCall call, $0.Empty request);

  $async.Future<$0.AgentUpdateInfo> setAgentUpdate_Pre(
      $grpc.ServiceCall $call, $async.Future<$0.SetAgentUpdateRequest> $request) async {
    return setAgentUpdate($call, await $request);
  }

  $async.Future<$0.AgentUpdateInfo> setAgentUpdate(
      $grpc.ServiceCall call, $0.SetAgentUpdateRequest request);

  $async.Future<$0.AgentUpdateInfo> updateServer_Pre(
      $grpc.ServiceCall $call, $async.Future<$0.UpdateServerRequest> $request) async {
    return updateServer($call, await $request);
  }

  $async.Future<$0.AgentUpdateInfo> updateServer(
      $grpc.ServiceCall call, $0.UpdateServerRequest request);
}

@$pb.GrpcServiceName('guardian.v1.Control')
class ControlClient extends $grpc.Client {
  /// The hostname for this service.
  static const $core.String defaultHost = '';

  /// OAuth scopes needed for the client.
  static const $core.List<$core.String> oauthScopes = [
    '',
  ];

  ControlClient(super.channel, {super.options, super.interceptors});

  $grpc.ResponseFuture<$0.Room> setRoomProfile(
    $0.SetRoomProfileRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$setRoomProfile, request, options: options);
  }

  /// Keeps a room's computers off (true) or lets them start again (false).
  $grpc.ResponseFuture<$0.Room> setRoomPower(
    $0.SetRoomPowerRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$setRoomPower, request, options: options);
  }

  $grpc.ResponseFuture<$0.SendCommandResponse> sendCommand(
    $0.SendCommandRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$sendCommand, request, options: options);
  }

  $grpc.ResponseFuture<$0.CommandStatus> getCommand(
    $0.GetCommandRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$getCommand, request, options: options);
  }

  $grpc.ResponseFuture<$0.KillList> listKills(
    $0.ListKillsRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$listKills, request, options: options);
  }

  // method descriptors

  static final _$setRoomProfile = $grpc.ClientMethod<$0.SetRoomProfileRequest, $0.Room>(
      '/guardian.v1.Control/SetRoomProfile',
      ($0.SetRoomProfileRequest value) => value.writeToBuffer(),
      $0.Room.fromBuffer);
  static final _$setRoomPower = $grpc.ClientMethod<$0.SetRoomPowerRequest, $0.Room>(
      '/guardian.v1.Control/SetRoomPower',
      ($0.SetRoomPowerRequest value) => value.writeToBuffer(),
      $0.Room.fromBuffer);
  static final _$sendCommand = $grpc.ClientMethod<$0.SendCommandRequest, $0.SendCommandResponse>(
      '/guardian.v1.Control/SendCommand',
      ($0.SendCommandRequest value) => value.writeToBuffer(),
      $0.SendCommandResponse.fromBuffer);
  static final _$getCommand = $grpc.ClientMethod<$0.GetCommandRequest, $0.CommandStatus>(
      '/guardian.v1.Control/GetCommand',
      ($0.GetCommandRequest value) => value.writeToBuffer(),
      $0.CommandStatus.fromBuffer);
  static final _$listKills = $grpc.ClientMethod<$0.ListKillsRequest, $0.KillList>(
      '/guardian.v1.Control/ListKills',
      ($0.ListKillsRequest value) => value.writeToBuffer(),
      $0.KillList.fromBuffer);
}

@$pb.GrpcServiceName('guardian.v1.Control')
abstract class ControlServiceBase extends $grpc.Service {
  $core.String get $name => 'guardian.v1.Control';

  ControlServiceBase() {
    $addMethod($grpc.ServiceMethod<$0.SetRoomProfileRequest, $0.Room>(
        'SetRoomProfile',
        setRoomProfile_Pre,
        false,
        false,
        ($core.List<$core.int> value) => $0.SetRoomProfileRequest.fromBuffer(value),
        ($0.Room value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.SetRoomPowerRequest, $0.Room>(
        'SetRoomPower',
        setRoomPower_Pre,
        false,
        false,
        ($core.List<$core.int> value) => $0.SetRoomPowerRequest.fromBuffer(value),
        ($0.Room value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.SendCommandRequest, $0.SendCommandResponse>(
        'SendCommand',
        sendCommand_Pre,
        false,
        false,
        ($core.List<$core.int> value) => $0.SendCommandRequest.fromBuffer(value),
        ($0.SendCommandResponse value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.GetCommandRequest, $0.CommandStatus>(
        'GetCommand',
        getCommand_Pre,
        false,
        false,
        ($core.List<$core.int> value) => $0.GetCommandRequest.fromBuffer(value),
        ($0.CommandStatus value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.ListKillsRequest, $0.KillList>(
        'ListKills',
        listKills_Pre,
        false,
        false,
        ($core.List<$core.int> value) => $0.ListKillsRequest.fromBuffer(value),
        ($0.KillList value) => value.writeToBuffer()));
  }

  $async.Future<$0.Room> setRoomProfile_Pre(
      $grpc.ServiceCall $call, $async.Future<$0.SetRoomProfileRequest> $request) async {
    return setRoomProfile($call, await $request);
  }

  $async.Future<$0.Room> setRoomProfile($grpc.ServiceCall call, $0.SetRoomProfileRequest request);

  $async.Future<$0.Room> setRoomPower_Pre(
      $grpc.ServiceCall $call, $async.Future<$0.SetRoomPowerRequest> $request) async {
    return setRoomPower($call, await $request);
  }

  $async.Future<$0.Room> setRoomPower($grpc.ServiceCall call, $0.SetRoomPowerRequest request);

  $async.Future<$0.SendCommandResponse> sendCommand_Pre(
      $grpc.ServiceCall $call, $async.Future<$0.SendCommandRequest> $request) async {
    return sendCommand($call, await $request);
  }

  $async.Future<$0.SendCommandResponse> sendCommand(
      $grpc.ServiceCall call, $0.SendCommandRequest request);

  $async.Future<$0.CommandStatus> getCommand_Pre(
      $grpc.ServiceCall $call, $async.Future<$0.GetCommandRequest> $request) async {
    return getCommand($call, await $request);
  }

  $async.Future<$0.CommandStatus> getCommand($grpc.ServiceCall call, $0.GetCommandRequest request);

  $async.Future<$0.KillList> listKills_Pre(
      $grpc.ServiceCall $call, $async.Future<$0.ListKillsRequest> $request) async {
    return listKills($call, await $request);
  }

  $async.Future<$0.KillList> listKills($grpc.ServiceCall call, $0.ListKillsRequest request);
}

@$pb.GrpcServiceName('guardian.v1.Watch')
class WatchClient extends $grpc.Client {
  /// The hostname for this service.
  static const $core.String defaultHost = '';

  /// OAuth scopes needed for the client.
  static const $core.List<$core.String> oauthScopes = [
    '',
  ];

  WatchClient(super.channel, {super.options, super.interceptors});

  $grpc.ResponseStream<$0.WatchEvent> watch(
    $0.Empty request, {
    $grpc.CallOptions? options,
  }) {
    return $createStreamingCall(_$watch, $async.Stream.fromIterable([request]), options: options);
  }

  // method descriptors

  static final _$watch = $grpc.ClientMethod<$0.Empty, $0.WatchEvent>('/guardian.v1.Watch/Watch',
      ($0.Empty value) => value.writeToBuffer(), $0.WatchEvent.fromBuffer);
}

@$pb.GrpcServiceName('guardian.v1.Watch')
abstract class WatchServiceBase extends $grpc.Service {
  $core.String get $name => 'guardian.v1.Watch';

  WatchServiceBase() {
    $addMethod($grpc.ServiceMethod<$0.Empty, $0.WatchEvent>(
        'Watch',
        watch_Pre,
        false,
        true,
        ($core.List<$core.int> value) => $0.Empty.fromBuffer(value),
        ($0.WatchEvent value) => value.writeToBuffer()));
  }

  $async.Stream<$0.WatchEvent> watch_Pre(
      $grpc.ServiceCall $call, $async.Future<$0.Empty> $request) async* {
    yield* watch($call, await $request);
  }

  $async.Stream<$0.WatchEvent> watch($grpc.ServiceCall call, $0.Empty request);
}
