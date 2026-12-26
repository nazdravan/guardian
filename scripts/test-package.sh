#!/usr/bin/env bash
# Tests scripts/package.sh with fake binaries: the archive's layout, nothing
# from 2.x in it, and a clear failure when a binary is missing.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
VERSION="$(tr -d '[:space:]' < "$ROOT/VERSION")"
T="$(mktemp -d)"
trap 'rm -rf "$T"' EXIT

fake() { # <dir> <names...>
  local d="$1"; shift
  mkdir -p "$d"
  for n in "$@"; do printf 'fake %s/%s\n' "$(basename "$d")" "$n" > "$d/$n"; done
}
fake "$T/linux" guardian-server guardian-cli guardian-agent guardian-worker guardian-console
fake "$T/win64" guardian-server.exe guardian-cli.exe guardian-agent.exe guardian-worker.exe
fake "$T/win32" guardian-agent.exe guardian-worker.exe guardian-console.exe guardian-setup.exe

"$ROOT/scripts/package.sh" --linux "$T/linux" --win64 "$T/win64" --win32 "$T/win32" --out "$T/out" > "$T/log" 2>&1 \
  || { cat "$T/log"; echo "FAIL: package.sh failed"; exit 1; }

ZIP="$T/out/guardian-$VERSION.zip"
[ -f "$ZIP" ] || { echo "FAIL: $ZIP missing"; exit 1; }
LIST="$(unzip -Z1 "$ZIP")"
N="guardian-$VERSION"
for p in \
  server-linux/guardian-server server-linux/guardian-cli server-linux/guardian-server.service server-linux/install.sh \
  server-linux/guardian-server-update.service server-linux/guardian-server-update.path \
  server-windows/guardian-server.exe server-windows/guardian-cli.exe server-windows/README.txt \
  console-windows/guardian-console.exe console-windows/README.txt \
  console-linux/guardian-console console-linux/README.txt console-linux/install.sh \
  console-linux/guardian-console.desktop console-linux/guardian-console.png \
  agent-windows/guardian-setup.exe agent-windows/README.txt \
  agent-windows/bin/x64/guardian-agent.exe agent-windows/bin/x64/guardian-worker.exe \
  agent-windows/bin/x86/guardian-agent.exe agent-windows/bin/x86/guardian-worker.exe \
  agent-linux/guardian-agent agent-linux/guardian-worker agent-linux/guardian-agent.service \
  agent-linux/install.sh agent-linux/uninstall.sh
do
  grep -qx "$N/$p" <<<"$LIST" || { echo "FAIL: $N/$p is not in the archive"; echo "$LIST"; exit 1; }
done
if grep -Eq '\.apk$|\.ps1$|\.bat$|\.env$|procsentinel' <<<"$LIST"; then
  echo "FAIL: 2.x files in the archive:"; grep -E '\.apk$|\.ps1$|\.bat$|\.env$|procsentinel' <<<"$LIST"; exit 1
fi
# The 64-bit and 32-bit agents are the right ones.
X64="$(unzip -p "$ZIP" "$N/agent-windows/bin/x64/guardian-agent.exe")"
[ "$X64" = "fake win64/guardian-agent.exe" ] || { echo "FAIL: x64 agent: $X64"; exit 1; }
X86="$(unzip -p "$ZIP" "$N/agent-windows/bin/x86/guardian-agent.exe")"
[ "$X86" = "fake win32/guardian-agent.exe" ] || { echo "FAIL: x86 agent: $X86"; exit 1; }

# The online install: the server and agent packages alone and the scripts that
# fetch them, filled in with this version and each package's SHA-256; the console alone.
O="$T/out"
for f in guardian-server-windows.zip guardian-server-linux.tar.gz guardian-agent-windows.zip \
  guardian-agent-linux.tar.gz install-server.ps1 install-server.sh install-agent.ps1 install-agent.sh \
  guardian-console-linux.tar.gz install-console.sh guardian-console.exe; do
  [ -f "$O/$f" ] || { echo "FAIL: $f missing"; exit 1; }
done
cmp -s "$O/guardian-console.exe" "$T/win32/guardian-console.exe" || { echo "FAIL: guardian-console.exe differs"; exit 1; }
zip_has() { # <zip> <top dir> <paths...>
  local z="$1" top="$2" list; shift 2
  list="$(unzip -Z1 "$O/$z")"
  for p in "$@"; do
    grep -qx "$p" <<<"$list" || { echo "FAIL: $p not in $z"; echo "$list"; exit 1; }
  done
  if grep -qv "^$top/" <<<"$list"; then echo "FAIL: $z holds more than $top/"; exit 1; fi
}
zip_has guardian-agent-windows.zip agent-windows agent-windows/guardian-setup.exe \
  agent-windows/bin/x64/guardian-agent.exe agent-windows/bin/x86/guardian-worker.exe
zip_has guardian-server-windows.zip server-windows server-windows/guardian-server.exe \
  server-windows/guardian-cli.exe server-windows/README.txt
tar_has() { # <tar.gz> <top dir> <executable> <paths...>
  local z="$1" top="$2" x="$3" list; shift 3
  list="$(tar -tzf "$O/$z")"
  for p in "$@"; do
    grep -qx "$p" <<<"$list" || { echo "FAIL: $p not in $z"; echo "$list"; exit 1; }
  done
  if grep -qv "^$top/" <<<"$list"; then echo "FAIL: $z holds more than $top/"; exit 1; fi
  tar -tvzf "$O/$z" "$x" | grep -q '^-rwxr-xr-x' || { echo "FAIL: $x is not executable in $z"; exit 1; }
}
tar_has guardian-agent-linux.tar.gz agent-linux agent-linux/guardian-agent agent-linux/install.sh \
  agent-linux/guardian-agent agent-linux/guardian-worker agent-linux/guardian-agent.service
tar_has guardian-server-linux.tar.gz server-linux server-linux/guardian-server server-linux/install.sh \
  server-linux/guardian-server server-linux/guardian-cli server-linux/guardian-server.service \
  server-linux/guardian-server-update.service server-linux/guardian-server-update.path
tar_has guardian-console-linux.tar.gz console-linux console-linux/guardian-console console-linux/install.sh \
  console-linux/guardian-console console-linux/guardian-console.desktop console-linux/guardian-console.png
for pair in install-console.sh:guardian-console-linux.tar.gz install-agent.ps1:guardian-agent-windows.zip install-agent.sh:guardian-agent-linux.tar.gz \
  install-server.ps1:guardian-server-windows.zip install-server.sh:guardian-server-linux.tar.gz; do
  s="${pair%%:*}" pkg="${pair##*:}"
  if grep -q '@[A-Z0-9]*@' "$O/$s"; then echo "FAIL: $s keeps a placeholder"; grep '@[A-Z0-9]*@' "$O/$s"; exit 1; fi
  grep -q "$(sha256sum "$O/$pkg" | cut -d' ' -f1)" "$O/$s" || { echo "FAIL: $s lacks the SHA-256 of $pkg"; exit 1; }
  grep -q "releases/download/\$VERSION/$pkg\|releases/download/\$Version/$pkg" "$O/$s" \
    || { echo "FAIL: $s does not download $pkg"; exit 1; }
  grep -q "'$VERSION'\|=$VERSION\$" "$O/$s" || { echo "FAIL: $s is not for $VERSION"; exit 1; }
done
for s in "$O/install-agent.sh" "$O/install-server.sh" "$O/install-console.sh" "$ROOT/packaging/console-linux/install.sh"; do
  sh -n "$s" || { echo "FAIL: $s is not valid sh"; exit 1; }
done
for s in install-agent.ps1 install-server.ps1; do
  if LC_ALL=C grep -q '[^ -~[:space:]]' "$O/$s"; then echo "FAIL: $s is not ASCII"; exit 1; fi
done

# The self-update assets: each manifest names its files with their SHA-256.
bash "$ROOT/scripts/agent-update.sh" --version "$VERSION" --linux "$T/linux" --win64 "$T/win64" --win32 "$T/win32" \
  --out "$T/update" > "$T/log3" 2>&1 || { cat "$T/log3"; echo "FAIL: agent-update.sh failed"; exit 1; }
for n in guardian-server guardian-cli; do
  grep -q "^file linux-x86_64 $n $(sha256sum "$T/linux/$n" | cut -d' ' -f1) [0-9]* $n-linux-x86_64$" "$T/update/server-update.txt" \
    || { cat "$T/update/server-update.txt"; echo "FAIL: server-update.txt lacks $n"; exit 1; }
  if grep -q "$n" "$T/update/agent-update.txt"; then echo "FAIL: agent-update.txt names $n"; exit 1; fi
done
[ "$(head -1 "$T/update/server-update.txt")" = "guardian-server-update 1" ] || { echo "FAIL: server-update.txt header"; exit 1; }

# The console's AppImage (downloads the pinned appimagetool): the program, the
# menu entry without absolute paths and the icon are inside.
if [ "$(uname -sm)" = "Linux x86_64" ]; then
  bash "$ROOT/scripts/appimage.sh" --linux "$T/linux" --out "$T/appimage" > "$T/log4" 2>&1 \
    || { cat "$T/log4"; echo "FAIL: appimage.sh failed"; exit 1; }
  A="$T/appimage/guardian-console-x86_64.AppImage"
  [ -x "$A" ] || { echo "FAIL: the AppImage is missing or not executable"; exit 1; }
  (cd "$T/appimage" && "$A" --appimage-extract > /dev/null) || { echo "FAIL: the AppImage does not unpack"; exit 1; }
  R="$T/appimage/squashfs-root"
  cmp -s "$R/AppRun" "$T/linux/guardian-console" && [ -x "$R/AppRun" ] \
    || { echo "FAIL: AppRun is not the console"; exit 1; }
  grep -qx 'Exec=guardian-console' "$R/guardian-console.desktop" && grep -qx 'Icon=guardian-console' "$R/guardian-console.desktop" \
    || { cat "$R/guardian-console.desktop"; echo "FAIL: the AppImage's menu entry"; exit 1; }
  cmp -s "$R/.DirIcon" "$ROOT/packaging/console-linux/guardian-console.png" || { echo "FAIL: the AppImage's icon"; exit 1; }
else
  echo "skipped: appimage.sh needs Linux x86_64"
fi

# A missing binary stops the script with its name.
rm "$T/win32/guardian-setup.exe"
if "$ROOT/scripts/package.sh" --linux "$T/linux" --win64 "$T/win64" --win32 "$T/win32" --out "$T/out2" > "$T/log2" 2>&1; then
  echo "FAIL: package.sh succeeded without guardian-setup.exe"; exit 1
fi
grep -q "guardian-setup.exe" "$T/log2" || { cat "$T/log2"; echo "FAIL: the error does not name the binary"; exit 1; }
echo "package.sh: ok"
