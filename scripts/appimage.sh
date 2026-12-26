#!/usr/bin/env bash
# Packs the already built Linux console as one file that runs without being
# installed:
#
#   scripts/appimage.sh --linux DIR [--out DIR]   (default: dist/)
#     → <out>/guardian-console-x86_64.AppImage
#
# Runs on Linux x86_64. appimagetool and the AppImage runtime are downloaded at
# a pinned version and checked by SHA-256. No FUSE needed to build. Like the
# plain binary, the AppImage takes OpenGL and X11/Wayland from the system.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
TOOL_URL=https://github.com/AppImage/appimagetool/releases/download/1.9.1/appimagetool-x86_64.AppImage
TOOL_SHA=ed4ce84f0d9caff66f50bcca6ff6f35aae54ce8135408b3fa33abfc3cb384eb0
RUNTIME_URL=https://github.com/AppImage/type2-runtime/releases/download/20251108/runtime-x86_64
RUNTIME_SHA=2fca8b443c92510f1483a883f60061ad09b46b978b2631c807cd873a47ec260d

usage() { echo "usage: $0 --linux DIR [--out DIR]" >&2; exit 2; }
LINUX="" OUTDIR="$ROOT/dist"
while [ $# -gt 0 ]; do
  [ $# -ge 2 ] || usage
  case "$1" in
    --linux) LINUX="$2"; shift 2 ;;
    --out) OUTDIR="$2"; shift 2 ;;
    *) usage ;;
  esac
done
[ -n "$LINUX" ] || usage
[ -f "$LINUX/guardian-console" ] || { echo "error: $LINUX/guardian-console is missing" >&2; exit 1; }

VERSION="$(tr -d '[:space:]' < "$ROOT/VERSION")"
T="$(mktemp -d)"
trap 'rm -rf "$T"' EXIT

fetch() { # <url> <sha256> <file>
  curl -fsSL --retry 3 -o "$3" "$1"
  echo "$2  $3" | sha256sum -c --quiet - || { echo "error: $1 does not have the expected SHA-256" >&2; exit 1; }
}
fetch "$TOOL_URL" "$TOOL_SHA" "$T/appimagetool"
fetch "$RUNTIME_URL" "$RUNTIME_SHA" "$T/runtime"
chmod +x "$T/appimagetool"

APP="$T/AppDir"
SRC="$ROOT/packaging/console-linux"
install -D -m 0755 "$LINUX/guardian-console" "$APP/usr/bin/guardian-console"
ln -s usr/bin/guardian-console "$APP/AppRun"
install -m 0644 "$SRC/guardian-console.png" "$APP/guardian-console.png"
ln -s guardian-console.png "$APP/.DirIcon"
# Inside an AppImage the program and the icon are named without a path.
sed -e 's|^Exec=.*|Exec=guardian-console|' -e 's|^Icon=.*|Icon=guardian-console|' \
  "$SRC/guardian-console.desktop" > "$APP/guardian-console.desktop"

mkdir -p "$OUTDIR"
OUT="$(cd "$OUTDIR" && pwd)/guardian-console-x86_64.AppImage"
rm -f "$OUT"
ARCH=x86_64 VERSION="$VERSION" APPIMAGE_EXTRACT_AND_RUN=1 TMPDIR="$T" \
  "$T/appimagetool" --no-appstream --runtime-file "$T/runtime" "$APP" "$OUT"
chmod 0755 "$OUT"
echo "$OUT"
