#!/usr/bin/env bash
# Packs the Guardian 3.0 release archive from binaries that are already built
# (CI builds them on Linux and Windows):
#
#   guardian-<VERSION>.zip
#     guardian-<VERSION>/
#       server-linux/    guardian-server, guardian-cli, guardian-server.service,
#                        guardian-server-update.{path,service}, install.sh
#       server-windows/  guardian-server.exe, guardian-cli.exe (64-bit), README.txt
#       console-windows/ guardian-console.exe (32-bit), README.txt
#       console-linux/   guardian-console, README.txt, install.sh, guardian-console.desktop, guardian-console.png
#       agent-windows/   guardian-setup.exe (32-bit), README.txt, bin/x64/…, bin/x86/…
#       agent-linux/     guardian-agent, guardian-worker, guardian-agent.service, install.sh, uninstall.sh
#
# and, for installing the server or an agent straight from GitHub (one command,
# no unpacking), plus the console on its own:
#
#   guardian-server-windows.zip   server-windows/ alone
#   guardian-server-linux.tar.gz  server-linux/ alone
#   guardian-agent-windows.zip    agent-windows/ alone
#   guardian-agent-linux.tar.gz   agent-linux/ alone
#   guardian-console-linux.tar.gz console-linux/ alone
#   install-server.ps1, install-server.sh, install-agent.ps1, install-agent.sh,
#   install-console.sh
#                                 packaging/online/*.in with this version and the
#                                 SHA-256 of the package each one downloads
#   guardian-console.exe          console-windows/guardian-console.exe
#
#   scripts/package.sh --linux DIR --win64 DIR --win32 DIR [--out DIR]
#
# The version comes from ./VERSION; the templates from packaging/.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
LINUX="" WIN64="" WIN32="" OUTDIR="$ROOT/dist"
while [ $# -gt 0 ]; do
  case "$1" in
    --linux) LINUX="$2"; shift 2 ;;
    --win64) WIN64="$2"; shift 2 ;;
    --win32) WIN32="$2"; shift 2 ;;
    --out) OUTDIR="$2"; shift 2 ;;
    *) echo "usage: $0 --linux DIR --win64 DIR --win32 DIR [--out DIR]" >&2; exit 2 ;;
  esac
done
for d in "$LINUX" "$WIN64" "$WIN32"; do
  [ -n "$d" ] && [ -d "$d" ] || { echo "usage: $0 --linux DIR --win64 DIR --win32 DIR [--out DIR]" >&2; exit 2; }
done

VERSION="$(tr -d '[:space:]' < "$ROOT/VERSION")"
NAME="guardian-$VERSION"
OUT="$OUTDIR/$NAME"

need() { # <dir> <file>
  [ -f "$1/$2" ] || { echo "error: $1/$2 is missing" >&2; exit 1; }
}
for f in guardian-server guardian-cli guardian-agent guardian-worker guardian-console; do need "$LINUX" "$f"; done
for f in guardian-server.exe guardian-cli.exe guardian-agent.exe guardian-worker.exe; do need "$WIN64" "$f"; done
for f in guardian-agent.exe guardian-worker.exe guardian-console.exe guardian-setup.exe; do need "$WIN32" "$f"; done

ONLINE=(guardian-server-windows.zip guardian-server-linux.tar.gz guardian-agent-windows.zip
  guardian-agent-linux.tar.gz install-server.ps1 install-server.sh install-agent.ps1 install-agent.sh
  guardian-console-linux.tar.gz install-console.sh guardian-console.exe)
mkdir -p "$OUTDIR"
OUTDIR="$(cd "$OUTDIR" && pwd)" # absolute: the packing steps below change directory
OUT="$OUTDIR/$NAME"
rm -rf "$OUT" "$OUTDIR/$NAME.zip"
for f in "${ONLINE[@]}"; do rm -f "$OUTDIR/$f"; done
mkdir -p "$OUT"
for d in server-linux server-windows console-windows console-linux agent-windows agent-linux; do
  cp -R "$ROOT/packaging/$d" "$OUT/"
done

install -m 0755 "$LINUX/guardian-server" "$LINUX/guardian-cli" "$OUT/server-linux/"
install -m 0755 "$LINUX/guardian-agent" "$LINUX/guardian-worker" "$OUT/agent-linux/"
install -m 0755 "$LINUX/guardian-console" "$OUT/console-linux/"
cp "$WIN64/guardian-server.exe" "$WIN64/guardian-cli.exe" "$OUT/server-windows/"
cp "$WIN32/guardian-console.exe" "$OUT/console-windows/"
cp "$WIN32/guardian-setup.exe" "$OUT/agent-windows/"
mkdir -p "$OUT/agent-windows/bin/x64" "$OUT/agent-windows/bin/x86"
cp "$WIN64/guardian-agent.exe" "$WIN64/guardian-worker.exe" "$OUT/agent-windows/bin/x64/"
cp "$WIN32/guardian-agent.exe" "$WIN32/guardian-worker.exe" "$OUT/agent-windows/bin/x86/"

(cd "$OUTDIR" && zip -qr "$NAME.zip" "$NAME")

# The server and the agent alone, and the scripts that fetch them (the
# repository is the one agents update from: guardian_core::update::REPO).
REPO="nazdravan/guardian"
for c in server agent; do
  (cd "$OUT" && zip -qr "$OUTDIR/guardian-$c-windows.zip" "$c-windows")
  tar -C "$OUT" --owner=0 --group=0 -czf "$OUTDIR/guardian-$c-linux.tar.gz" "$c-linux"
done
tar -C "$OUT" --owner=0 --group=0 -czf "$OUTDIR/guardian-console-linux.tar.gz" console-linux
cp "$OUT/console-windows/guardian-console.exe" "$OUTDIR/"
sha() { sha256sum "$1" | cut -d' ' -f1; }
fill() { # <template> <package> <output>
  sed -e "s|@VERSION@|$VERSION|g" -e "s|@REPO@|$REPO|g" -e "s|@SHA256@|$(sha "$OUTDIR/$2")|g" \
    "$ROOT/packaging/online/$1" > "$OUTDIR/$3"
}
for c in server agent; do
  fill "install-$c.ps1.in" "guardian-$c-windows.zip" "install-$c.ps1"
  fill "install-$c.sh.in" "guardian-$c-linux.tar.gz" "install-$c.sh"
done
fill install-console.sh.in guardian-console-linux.tar.gz install-console.sh
for f in "${ONLINE[@]}"; do echo "$OUTDIR/$f"; done
echo "$OUTDIR/$NAME.zip"
