#!/usr/bin/env bash
# Prepares the self-update assets of a release (see crates/guardian-core/src/update.rs):
# the agent and worker of each platform under their own names, agent-update.txt
# (SHA-256 and size of each) and, with a key, agent-update.txt.sig (ed25519);
# and, for the server's own update (Linux), guardian-server and guardian-cli with
# server-update.txt and its .sig.
#
#   scripts/agent-update.sh --version V --linux DIR --win64 DIR --win32 DIR --out DIR [--key PEM]
#
# The key is the release signing key (PEM, ed25519): its public half is
# guardian_core::update::RELEASE_PUBLIC_KEY. Without --key no signature is made
# and agents refuse the release. A key whose public half is not that constant is
# refused before anything is written (exit 1).
set -euo pipefail
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

version="" linux="" win64="" win32="" out="" key=""
while [[ $# -gt 0 ]]; do
  case "$1" in
    --version) version="$2"; shift 2 ;;
    --linux) linux="$2"; shift 2 ;;
    --win64) win64="$2"; shift 2 ;;
    --win32) win32="$2"; shift 2 ;;
    --out) out="$2"; shift 2 ;;
    --key) key="$2"; shift 2 ;;
    *) echo "unknown argument: $1" >&2; exit 2 ;;
  esac
done
[[ "$version" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] || { echo "--version must be MAJOR.MINOR.PATCH" >&2; exit 2; }
[[ -n "$out" ]] || { echo "--out is required" >&2; exit 2; }

if [[ -n "$key" ]]; then
  # The public key compiled into the agents: the 32 bytes of RELEASE_PUBLIC_KEY.
  expected="$(sed -n '/pub const RELEASE_PUBLIC_KEY/,/];/p' "$here/../crates/guardian-core/src/update.rs" \
    | grep -o '0x[0-9a-fA-F]\{2\}' | sed 's/^0x//' | tr -d '\n' | tr 'A-F' 'a-f')"
  [[ ${#expected} -eq 64 ]] || { echo "cannot read RELEASE_PUBLIC_KEY from update.rs" >&2; exit 1; }
  # The public half of the key: the last 32 bytes of its DER SubjectPublicKeyInfo.
  actual="$(openssl pkey -in "$key" -pubout -outform DER | tail -c 32 | od -An -v -tx1 | tr -d ' \n')"
  if [[ "$actual" != "$expected" ]]; then
    echo "the signing key does not match RELEASE_PUBLIC_KEY: agents would refuse this release" >&2
    echo "  key:  $actual" >&2
    echo "  code: $expected" >&2
    exit 1
  fi
  echo "signing key matches RELEASE_PUBLIC_KEY"
fi
mkdir -p "$out"
manifest="$out/agent-update.txt"
{
  echo "guardian-agent-update 1"
  echo "version $version"
} > "$manifest"

# add PLATFORM DIR EXT: the agent and worker of one platform.
add() {
  local platform="$1" dir="$2" ext="$3"
  [[ -n "$dir" ]] || return 0
  for name in guardian-agent guardian-worker; do
    local src="$dir/$name$ext" asset="$name-$platform$ext"
    [[ -f "$src" ]] || { echo "missing $src" >&2; exit 1; }
    cp "$src" "$out/$asset"
    local sha size
    sha="$(sha256sum "$out/$asset" | cut -d' ' -f1)"
    size="$(stat -c %s "$out/$asset")"
    echo "file $platform $name$ext $sha $size $asset" >> "$manifest"
  done
}
# add_server: the server and its command line (Linux), in a manifest of their
# own: agents refuse one that names files they do not know.
server_manifest="$out/server-update.txt"
add_server() {
  [[ -n "$linux" ]] || return 0
  {
    echo "guardian-server-update 1"
    echo "version $version"
  } > "$server_manifest"
  for name in guardian-server guardian-cli; do
    local src="$linux/$name" asset="$name-linux-x86_64"
    [[ -f "$src" ]] || { echo "missing $src" >&2; exit 1; }
    cp "$src" "$out/$asset"
    echo "file linux-x86_64 $name $(sha256sum "$src" | cut -d' ' -f1) $(stat -c %s "$src") $asset" >> "$server_manifest"
  done
}
add_server
add linux-x86_64 "$linux" ""
add windows-x86_64 "$win64" ".exe"
add windows-x86 "$win32" ".exe"

if [[ -n "$key" ]]; then
  openssl pkeyutl -sign -rawin -inkey "$key" -in "$manifest" -out "$manifest.sig"
  echo "signed $manifest"
  if [[ -f "$server_manifest" ]]; then
    openssl pkeyutl -sign -rawin -inkey "$key" -in "$server_manifest" -out "$server_manifest.sig"
    echo "signed $server_manifest"
  fi
else
  echo "no --key: $manifest is not signed" >&2
fi
cat "$manifest"
if [[ -f "$server_manifest" ]]; then cat "$server_manifest"; fi
