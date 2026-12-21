#!/usr/bin/env bash
# Release APK → ../dist/guardian.apk (signed with ANDROID_KEYSTORE_* when set, else the debug key).
set -euo pipefail
cd "$(dirname "$0")"
mkdir -p ../dist
flutter build apk --release
cp build/app/outputs/flutter-apk/app-release.apk ../dist/guardian.apk
