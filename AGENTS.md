# AGENTS.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

Guardian 3.0 (formerly ProcSentinel) controls which programs run on the computers of a school class. It is
written in Rust (on `main` since 3.0.1; the 2.x Go code was removed in stage 3c and is kept on branch `old-main`):

- **Server** (`guardian-server`) — gRPC API + WebSocket hub for agents + SQLite; a Linux systemd service, a
  Windows service, or embedded in the console
- **Agent** (`guardian-agent` + `guardian-worker`) — Windows (32/64-bit) and Linux service that enforces the
  computer's profile (blacklist/whitelist) and keeps doing so offline; the worker runs in the user's session
- **Console** (`guardian-console`) — the teacher's egui window: remote or embedded server, rooms, profiles,
  computers, users, enrollment, local fallback mode
- **Setup** (`guardian-setup`) — Windows installer/diagnostics for the agent, window + command line
- **CLI** (`guardian-cli`) — the gRPC API for scripts
- **Mobile** (`mobile/`, Flutter) — the Android app, rewritten for 3.0, in five languages: the gRPC API over pinned TLS (rooms,
  profile switch, opening a link on a room, shutting a room down, collecting works, stopped programs, local whitelist, admin screens); each release carries `guardian.apk`

Design: [`specs/2026-11-17-rust-rewrite-design.md`](specs/2026-11-17-rust-rewrite-design.md). Per component:
[`specs/server.md`](specs/server.md), [`specs/agent.md`](specs/agent.md), [`specs/console.md`](specs/console.md),
[`specs/local-fallback.md`](specs/local-fallback.md), [`specs/setup.md`](specs/setup.md),
[`specs/mobile.md`](specs/mobile.md), API reference
[`specs/api.md`](specs/api.md). Plans in `specs/plans/`.

## Workspace

Cargo workspace at the repo root (`Cargo.toml`, `crates/*`, `proto/`), Rust edition 2024, MSRV 1.95 (egui 0.37):

| Crate | What |
|---|---|
| `crates/guardian-proto` | `proto/guardian/v1/*.proto` compiled with `protox` in `build.rs` (no `protoc`) |
| `crates/guardian-core` | policy, local fallback rules, protected processes, kill/allow decision, ed25519 keys, codes, feature registry, the local `whitelist.txt` format, the works storage (rclone remote) rules, the links a teacher may open, agent self-update (signed manifest, `RELEASE_PUBLIC_KEY`, versions) |
| `crates/guardian-server` | server library + `guardian-server` binary; feature `testing` = `TestServer`, `SimAgent` |
| `crates/guardian-client` | TLS with certificate pin, gRPC channel, token interceptor, WebSocket connector, `https::Fetcher` (public downloads: system + Mozilla roots, redirects, size limits) |
| `crates/guardian-local` | local channel (fallback mode, collecting works): Noise IK over TCP with the ed25519 keys, signed UDP discovery |
| `crates/guardian-cli` | `guardian-cli` |
| `crates/guardian-platform` | OS access behind the `Platform` trait (Linux `/proc` + proc connector + `loginctl`, Windows ToolHelp + ETW + WTS, powering off with the system's `shutdown`, the user's Documents folder read safely, opening a link with `xdg-open` / `rundll32 url.dll`), local IPC, Windows elevation/console helpers; feature `testing` = `FakePlatform` |
| `crates/guardian-agent` | agent library + `guardian-agent` (`enroll`, `run`, `status`, Windows `service`), local fallback listener |
| `crates/guardian-worker` | `guardian-worker`, started by the agent in the user session; opens links in the user's default browser |
| `crates/guardian-console` | `guardian-console` (egui); feature `testing` = `FakeBackend` for `egui_kittest` |
| `crates/guardian-setup` | `guardian-setup` (egui + CLI, Windows); feature `testing` = `FakeHost` |
| `crates/guardian-applog` | log rotation and the panic hook of the desktop programs |

```sh
cargo build --workspace
cargo test --workspace --all-features
cargo clippy --workspace --all-targets --all-features -- -D warnings
cargo fmt --all --check
cargo deny check
```

- The dev profile builds with `debug = "line-tables-only"` (backtraces with line numbers, no variables in a
  debugger) to keep `target/` small; Cargo never deletes old builds, so run `cargo clean` now and then.
- UI tests need `--features testing` (`cargo test -p guardian-console --features testing`,
  `cargo test -p guardian-setup --features testing`); `--all-features` above covers them. The console's
  `real_embedded` and `real_fallback` (~75 s) tests need `cargo build --workspace --bins` first.
- Linux-only tests run in a container from macOS (repo mounted at `/w`, `CARGO_TARGET_DIR=/w/target/linux`,
  image = `rust` + clippy/rustfmt); the real proc connector test needs `--cap-add NET_ADMIN --network host
  --pid host` and `-- --include-ignored`. The full real run: `cargo build --workspace --bins && cargo test -p
  guardian-agent --test real_linux`.
- Windows code is checked locally with `cargo clippy --target x86_64-pc-windows-gnu` / `i686-pc-windows-gnu`;
  its tests (incl. ETW and `guardian-setup`'s `winhost`) run in the CI `windows` job.
- Scripts: `bash scripts/agent-update.sh` (a release's signed agent and server self-update assets), `bash scripts/test-package.sh` (archive layout, the online installers and the AppImage),
  `bash scripts/appimage.sh --linux DIR [--out DIR]` (the Linux console's AppImage → `dist/guardian-console-x86_64.AppImage`),
  `powershell -File scripts/test-install-agent.ps1` and `scripts/test-install-server.ps1` (Windows CI:
  `install-agent.ps1`; `install-server.ps1` installs and removes the real service, after `cargo build`), `python3 -I scripts/check-workflows.py`,
  `bash scripts/check-no-go.sh --docs`, `bash scripts/check-docs.sh` (links and the landing page's i18n keys).

## Android app (`mobile/`)

Flutter (Dart ≥ 3.9), Material 3, in five languages (en, ro, ru, es, de: `lib/l10n/app_<lang>.arb`, English is
the template; `lib/l10n/gen/` is written by `flutter gen-l10n` from `l10n.yaml` and committed; a new text goes
into all five files). `lib/gen/` is generated from `proto/guardian/v1/{api,common}.proto` by
`mobile/tool/gen-proto.sh` (`protoc` + `protoc-gen-dart` from `dart pub global activate protoc_plugin`; commit
the result, never edit it); a proto change needs it rerun. Layers and screens: [`specs/mobile.md`](specs/mobile.md).

```sh
cd mobile
flutter analyze                 # no issues allowed
flutter test                    # rules, every screen on a fake API; live test skipped
GUARDIAN_TEST_SERVER=127.0.0.1:18443 GUARDIAN_TEST_CODE=<bootstrap code> flutter test test/live_server_test.dart
GUARDIAN_SCREENSHOTS=/some/dir flutter test test/ui_test.dart   # PNG of every screen
bash build.sh                   # release APK → dist/guardian.apk
```

CI: `.github/workflows/mobile.yml` (analyze, test, generated translations up to date) on every push touching
`mobile/`; the `android` job of `release.yml` builds the signed APK (secrets `ANDROID_KEYSTORE_BASE64`,
`ANDROID_KEYSTORE_PASSWORD`, `ANDROID_KEY_ALIAS`, `ANDROID_KEY_PASSWORD`; a release without them fails).

## Rules

- The `.proto` files are the contract: field numbers never change.
- `guardian-core` is the only place policy logic lives (also the local fallback rules).
- Libraries and binaries are `#![forbid(unsafe_code)]`; `unsafe` only in `guardian-platform/src/windows/ffi_*.rs`,
  with a `// SAFETY:` comment on each block.
- No `unwrap`/`expect`/`panic` outside tests (the single exception is `guardian_core::random::random_bytes`);
  anything from the network must never panic.
- Dependencies must pass `cargo deny` (no GPL/MPL).
- System tools (`netsh`, `icacls`, `powershell`, …) are started by absolute path under `%SystemRoot%\System32`.
- **Update the specs with the code:** after any change, update the matching file in `specs/` (`server.md`,
  `agent.md`, `console.md`, `local-fallback.md`, `setup.md`, `mobile.md`, `api.md`) and this `AGENTS.md` (file structure,
  commands, build output paths).

## Release

`VERSION` (repo root) is the release version and matches `version` in `Cargo.toml`. `dist/` is build output and
not tracked. `scripts/package.sh --linux DIR --win64 DIR --win32 DIR [--out DIR]` packs already built binaries
with the templates in `packaging/`:

```
guardian-<VERSION>.zip
└── guardian-<VERSION>/
    ├── server-linux/    # guardian-server, guardian-cli, guardian-server.service, guardian-server-update.{path,service}, install.sh
    ├── server-windows/  # guardian-server.exe, guardian-cli.exe (64-bit), README.txt
    ├── console-windows/ # guardian-console.exe (32-bit), README.txt
    ├── console-linux/   # guardian-console, README.txt, install.sh, guardian-console.desktop, guardian-console.png
    ├── agent-windows/   # guardian-setup.exe (32-bit), README.txt, bin/x64/ and bin/x86/ (agent + worker)
    └── agent-linux/     # guardian-agent, guardian-worker, guardian-agent.service, install.sh, uninstall.sh
```

`.github/workflows/release.yml` runs **only on push to `main`**: a `linux`, a `windows` and an `android` job build and test,
`package` packs the zip and publishes a GitHub Release only when `VERSION` names a version with no tag yet.
Windows binaries are signed (Authenticode) only when the `WINDOWS_CERT_PFX_BASE64` / `WINDOWS_CERT_PASSWORD`
secrets exist. Next to the zip, a release carries the online installers (`guardian-{server,agent}-windows.zip`,
`guardian-{server,agent,console}-linux.tar.gz`, `install-{server,agent}.ps1`, `install-{server,agent,console}.sh`, from
`packaging/online/*.in`; `README.md` gives the server's one-line commands, the phone app and the console print
the agent's, see `specs/setup.md`), `guardian-console.exe` alone, `guardian-console-x86_64.AppImage` (`scripts/appimage.sh`), `guardian.apk` (the Android app) and the agents' self-update files (`scripts/agent-update.sh`:
`guardian-agent-<platform>[.exe]`, `guardian-worker-<platform>[.exe]` for `linux-x86_64`, `windows-x86_64`,
`windows-x86`, and `agent-update.txt` + `.sig`; for the server `guardian-server-linux-x86_64`,
`guardian-cli-linux-x86_64`, `server-update.txt` + `.sig`), signed with the secret `AGENT_UPDATE_SIGNING_KEY` (PEM of the
ed25519 key whose public half is `guardian_core::update::RELEASE_PUBLIC_KEY`; the maintainer keeps a copy
outside the repo; `scripts/agent-update.sh` refuses a key whose public half differs, which fails the release). Without the secret the release has no update files and agents cannot update to it. `.github/workflows/rust.yml` runs the checks on every push touching Rust, packaging or scripts.

Install paths: the Linux console `/usr/local/bin/guardian-console` (menu entry
`/usr/local/share/applications/guardian-console.desktop`), the Linux server binary `/usr/local/bin/guardian-server` (data `/var/lib/guardian`; its update helper runs as root, status in `/var/lib/guardian-update`, see `specs/server.md`), the Linux
agent `/opt/guardian-agent/` (config `/etc/guardian-agent/agent.toml`, data `/var/lib/guardian-agent`), the
Windows agent `C:\Program Files\Guardian` (data `%ProgramData%\Guardian Agent`), the Windows server data
`%ProgramData%\Guardian Server`, the embedded server data `%ProgramData%\Guardian\server`.

## Landing page (`docs/`)

- Static marketing page: one self-contained `docs/index.html`, Tailwind via CDN (config inlined), fonts from
  Google Fonts (Space Grotesk / Inter / JetBrains Mono), dark "terminal" look with an animated hero (vanilla JS,
  respects `prefers-reduced-motion`); served by GitHub Pages from `docs/`
- Texts are i18n keys in five languages (en, ro, ru, es, de) in the `I18N` object; `scripts/check-docs.sh`
  checks every key exists in all five
- Brand assets in `docs/assets/` (also used by `README.md`); the `#app` section's screenshots are the 2.x Android
  app (`docs/assets/screenshots/`), the `#video` section the 2.x Windows install (YouTube `CkksD9YpDVw`, in
  Romanian), both labelled as 2.x
- `docs/privacy.html` and `docs/terms.html` (English and Romanian, style in `docs/legal.css`): the public links on
  the Google OAuth consent screen; keep them true when what is stored or the Google Drive use changes
- `docs/google*.html` and the `google-site-verification` meta tag prove to Google that the site is ours: keep both
- Preview locally: `cd docs && python3 -m http.server 8099` → http://localhost:8099
