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

import 'package:protobuf/protobuf.dart' as $pb;

class Role extends $pb.ProtobufEnum {
  static const Role ROLE_UNSPECIFIED = Role._(0, _omitEnumNames ? '' : 'ROLE_UNSPECIFIED');
  static const Role ROLE_ADMIN = Role._(1, _omitEnumNames ? '' : 'ROLE_ADMIN');
  static const Role ROLE_TEACHER = Role._(2, _omitEnumNames ? '' : 'ROLE_TEACHER');

  static const $core.List<Role> values = <Role>[
    ROLE_UNSPECIFIED,
    ROLE_ADMIN,
    ROLE_TEACHER,
  ];

  static final $core.List<Role?> _byValue = $pb.ProtobufEnum.$_initByValueList(values, 2);
  static Role? valueOf($core.int value) =>
      value < 0 || value >= _byValue.length ? null : _byValue[value];

  const Role._(super.value, super.name);
}

class EnrollCodeKind extends $pb.ProtobufEnum {
  static const EnrollCodeKind ENROLL_CODE_KIND_UNSPECIFIED =
      EnrollCodeKind._(0, _omitEnumNames ? '' : 'ENROLL_CODE_KIND_UNSPECIFIED');
  static const EnrollCodeKind ENROLL_AGENT =
      EnrollCodeKind._(1, _omitEnumNames ? '' : 'ENROLL_AGENT');
  static const EnrollCodeKind ENROLL_CONSOLE =
      EnrollCodeKind._(2, _omitEnumNames ? '' : 'ENROLL_CONSOLE');

  static const $core.List<EnrollCodeKind> values = <EnrollCodeKind>[
    ENROLL_CODE_KIND_UNSPECIFIED,
    ENROLL_AGENT,
    ENROLL_CONSOLE,
  ];

  static final $core.List<EnrollCodeKind?> _byValue = $pb.ProtobufEnum.$_initByValueList(values, 2);
  static EnrollCodeKind? valueOf($core.int value) =>
      value < 0 || value >= _byValue.length ? null : _byValue[value];

  const EnrollCodeKind._(super.value, super.name);
}

class ServerUpdateState extends $pb.ProtobufEnum {
  static const ServerUpdateState SERVER_UPDATE_NONE =
      ServerUpdateState._(0, _omitEnumNames ? '' : 'SERVER_UPDATE_NONE');

  /// Asked for; the update service has not started yet.
  static const ServerUpdateState SERVER_UPDATE_REQUESTED =
      ServerUpdateState._(1, _omitEnumNames ? '' : 'SERVER_UPDATE_REQUESTED');
  static const ServerUpdateState SERVER_UPDATE_DOWNLOADING =
      ServerUpdateState._(2, _omitEnumNames ? '' : 'SERVER_UPDATE_DOWNLOADING');

  /// Installed and starting; not confirmed yet.
  static const ServerUpdateState SERVER_UPDATE_STARTING =
      ServerUpdateState._(3, _omitEnumNames ? '' : 'SERVER_UPDATE_STARTING');
  static const ServerUpdateState SERVER_UPDATE_DONE =
      ServerUpdateState._(4, _omitEnumNames ? '' : 'SERVER_UPDATE_DONE');

  /// Nothing was replaced.
  static const ServerUpdateState SERVER_UPDATE_FAILED =
      ServerUpdateState._(5, _omitEnumNames ? '' : 'SERVER_UPDATE_FAILED');

  /// The new version did not start: the old one and its database are back.
  static const ServerUpdateState SERVER_UPDATE_ROLLED_BACK =
      ServerUpdateState._(6, _omitEnumNames ? '' : 'SERVER_UPDATE_ROLLED_BACK');

  static const $core.List<ServerUpdateState> values = <ServerUpdateState>[
    SERVER_UPDATE_NONE,
    SERVER_UPDATE_REQUESTED,
    SERVER_UPDATE_DOWNLOADING,
    SERVER_UPDATE_STARTING,
    SERVER_UPDATE_DONE,
    SERVER_UPDATE_FAILED,
    SERVER_UPDATE_ROLLED_BACK,
  ];

  static final $core.List<ServerUpdateState?> _byValue =
      $pb.ProtobufEnum.$_initByValueList(values, 6);
  static ServerUpdateState? valueOf($core.int value) =>
      value < 0 || value >= _byValue.length ? null : _byValue[value];

  const ServerUpdateState._(super.value, super.name);
}

const $core.bool _omitEnumNames = $core.bool.fromEnvironment('protobuf.omit_enum_names');
