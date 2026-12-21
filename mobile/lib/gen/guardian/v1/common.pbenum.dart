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

import 'package:protobuf/protobuf.dart' as $pb;

class Mode extends $pb.ProtobufEnum {
  static const Mode MODE_UNSPECIFIED = Mode._(0, _omitEnumNames ? '' : 'MODE_UNSPECIFIED');
  static const Mode MODE_FREE = Mode._(1, _omitEnumNames ? '' : 'MODE_FREE');
  static const Mode MODE_BLACKLIST = Mode._(2, _omitEnumNames ? '' : 'MODE_BLACKLIST');
  static const Mode MODE_WHITELIST = Mode._(3, _omitEnumNames ? '' : 'MODE_WHITELIST');

  static const $core.List<Mode> values = <Mode>[
    MODE_UNSPECIFIED,
    MODE_FREE,
    MODE_BLACKLIST,
    MODE_WHITELIST,
  ];

  static final $core.List<Mode?> _byValue = $pb.ProtobufEnum.$_initByValueList(values, 3);
  static Mode? valueOf($core.int value) =>
      value < 0 || value >= _byValue.length ? null : _byValue[value];

  const Mode._(super.value, super.name);
}

class ResultStatus extends $pb.ProtobufEnum {
  static const ResultStatus RESULT_STATUS_UNSPECIFIED =
      ResultStatus._(0, _omitEnumNames ? '' : 'RESULT_STATUS_UNSPECIFIED');
  static const ResultStatus RESULT_PENDING =
      ResultStatus._(1, _omitEnumNames ? '' : 'RESULT_PENDING');
  static const ResultStatus RESULT_DELIVERED =
      ResultStatus._(2, _omitEnumNames ? '' : 'RESULT_DELIVERED');
  static const ResultStatus RESULT_OK = ResultStatus._(3, _omitEnumNames ? '' : 'RESULT_OK');
  static const ResultStatus RESULT_FAILED =
      ResultStatus._(4, _omitEnumNames ? '' : 'RESULT_FAILED');
  static const ResultStatus RESULT_NO_USER =
      ResultStatus._(5, _omitEnumNames ? '' : 'RESULT_NO_USER');
  static const ResultStatus RESULT_UNSUPPORTED =
      ResultStatus._(6, _omitEnumNames ? '' : 'RESULT_UNSUPPORTED');
  static const ResultStatus RESULT_EXPIRED =
      ResultStatus._(7, _omitEnumNames ? '' : 'RESULT_EXPIRED');

  static const $core.List<ResultStatus> values = <ResultStatus>[
    RESULT_STATUS_UNSPECIFIED,
    RESULT_PENDING,
    RESULT_DELIVERED,
    RESULT_OK,
    RESULT_FAILED,
    RESULT_NO_USER,
    RESULT_UNSUPPORTED,
    RESULT_EXPIRED,
  ];

  static final $core.List<ResultStatus?> _byValue = $pb.ProtobufEnum.$_initByValueList(values, 7);
  static ResultStatus? valueOf($core.int value) =>
      value < 0 || value >= _byValue.length ? null : _byValue[value];

  const ResultStatus._(super.value, super.name);
}

const $core.bool _omitEnumNames = $core.bool.fromEnvironment('protobuf.omit_enum_names');
