#!/usr/bin/env bash
# Regenerates lib/gen/ from proto/guardian/v1/{api,common}.proto.
# Needs protoc (or `python -m grpc_tools.protoc` via PROTOC) and protoc-gen-dart
# (`dart pub global activate protoc_plugin`, ~/.pub-cache/bin on PATH).
set -euo pipefail
cd "$(dirname "$0")/.."
PROTOC=${PROTOC:-protoc}
rm -rf lib/gen && mkdir -p lib/gen
$PROTOC -I../proto --dart_out=grpc:lib/gen ../proto/guardian/v1/api.proto ../proto/guardian/v1/common.proto
rm -f lib/gen/guardian/v1/*.pbjson.dart
