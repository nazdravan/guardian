<div align="center">

<p align="center">
  <img src="docs/assets/guardian-mark.png" alt="Guardian" width="130">
</p>

<img src="docs/assets/guardian-banner.png" alt="Guardian shield" />


**Guardian 3.0 controls which programs run on the computers of a class: profiles per room (free, blacklist,
whitelist), a teacher's console, agents on Windows and Linux that keep enforcing offline, and a local fallback
mode for when the internet is down.**

[![License](https://img.shields.io/badge/license-MIT-3b82f6?style=flat-square)](LICENSE)
[![Rust](https://img.shields.io/badge/built%20with-Rust-B7410E?style=flat-square&logo=rust&logoColor=white)](Cargo.toml)
[![Agent](https://img.shields.io/badge/agent-Windows_%7C_Linux-0078D6?style=flat-square&logo=windows&logoColor=white)](specs/agent.md)

[**Quick Start**](#quick-start) · [How it works](#how-it-works) · [Build](#build) · [Docs](#documentation) · [Issues](../../issues)

</div>

<br />

## What it does

- **Profiles per room.** A profile is a mode plus a list of programs: *free* (nothing is closed), *blacklist*
  (the listed programs are closed) or *whitelist* (everything else is closed; system programs are always
  spared). Every room has an active profile; the teacher switches it with one click. A computer can have its own
  exception (the teacher's desk on "Free"), and computers without a room get the school default.
- **Agents that act at once and keep going offline.** The agent sees every program start (ETW on Windows, the
  proc connector on Linux) and closes a forbidden one within a second; a full check every 10 s catches the
  rest. Without the server it keeps the last profile it got.
- **A console for the teacher.** `guardian-console` connects to a server, or runs the server itself while it is
  open. Rooms, profiles, computers, users and the enrollment codes are managed there.
- **Local fallback mode.** When the server cannot be reached, a teacher switches a room's profile directly over
  the school network (encrypted, mutually authenticated channel on port 11500). The switch is undone and
  written to the audit log when the server is back.
- **Stopped programs.** Every program an agent closes is reported to the server with the time and the account
  that ran it (kept on the computer while it is offline). The teacher sees them per room or per computer in
  the console (**Stopped programs…**), or with `guardian-cli kills`.
- **Per-computer whitelist.** Each computer can allow extra programs in exam (whitelist) mode
  (`whitelist.txt`); administrators see and edit it from the console (**Whitelist…** in the Computers tab), even
  for computers that are off — the change is applied when they connect.
- **Accounts and roles.** Administrators manage everything; teachers control only their rooms.

## Quick Start

Everything installs with one command that downloads the newest release from GitHub and checks its SHA-256. On
Windows, open **Command Prompt or PowerShell as administrator** (works on Windows 8.1 and later); on Linux the
commands need `sudo`, `curl` and a 64-bit x86 machine (without curl: `sudo apt install curl`, or `wget -nv -O-` in
place of `curl -fsSL`). If a download fails, the error is printed and nothing is installed.

### 1. Server

The server runs all the time on one machine of the school network (port 8443, self-signed certificate).

**Linux** (a systemd service; data in `/var/lib/guardian`):

```sh
curl -fsSL https://github.com/nazdravan/guardian/releases/latest/download/install-server.sh | sudo sh
```

**Windows** (64-bit; the `GuardianServer` service in `C:\Program Files\Guardian Server`, data in
`C:\ProgramData\Guardian Server`, firewall rule for port 8443 included):

```bat
powershell -NoProfile -Command "[Net.ServicePointManager]::SecurityProtocol='Tls12'; & ([scriptblock]::Create((New-Object Net.WebClient).DownloadString('https://github.com/nazdravan/guardian/releases/latest/download/install-server.ps1')))"
```

Both print what you need next:

```
listening on 0.0.0.0:8443
certificate sha256: 3f9a…   ← the pin: the console, the phone app and the agents check it
bootstrap code: K7QX-…      ← one-time, only until the first administrator exists
```

The lines are also in the server's log: `journalctl -u guardian-server` on Linux,
`C:\ProgramData\Guardian Server\guardian-server.log` on Windows. **Upgrade:** run the same command again; the
database and the certificate are kept, so the pin does not change. From 3.0.7 on, a Linux server is also updated
from the phone app (*More → Server settings*) or the console (*Settings → Server*): only signed releases, and the
old version and its database come back by themselves if the new one does not start.

**No separate server:** on the teacher's PC, skip this step and choose *Run the server on this computer* in the
console; the server then runs only while the console is open.

### 2. Console and the first administrator

- **Windows:** download
  [`guardian-console.exe`](https://github.com/nazdravan/guardian/releases/latest/download/guardian-console.exe)
  (no install needed) and run it.
- **Linux** (adds *Guardian Console* to the applications menu; X11 or Wayland):

  ```sh
  curl -fsSL https://github.com/nazdravan/guardian/releases/latest/download/install-console.sh | sudo sh
  ```

  Or without installing (no `sudo`): download
  [`guardian-console-x86_64.AppImage`](https://github.com/nazdravan/guardian/releases/latest/download/guardian-console-x86_64.AppImage),
  make it executable (`chmod +x guardian-console-x86_64.AppImage`) and open it. Where FUSE is missing, start it
  with `--appimage-extract-and-run`.

In the console, choose *Connect to a server*, enter `SERVER:8443`, the certificate
SHA-256 and the bootstrap code, and create the first administrator. Then create rooms and profiles, and give
teachers their rooms.

From a terminal instead: `guardian-cli init --server https://SERVER:8443 --cert-sha256 SHA256 --code BOOTSTRAP
--login admin` (installed next to the server; the password is read from standard input).

### 3. Agents (student computers)

In the console, **Connection info…** (or in the phone app, *More → Add computers*) creates an enrollment code for
a room and shows the exact command with the server, the code and the pin filled in, ready to copy. It looks like
this:

**Windows:**

```bat
powershell -NoProfile -Command "[Net.ServicePointManager]::SecurityProtocol='Tls12'; & ([scriptblock]::Create((New-Object Net.WebClient).DownloadString('https://github.com/nazdravan/guardian/releases/latest/download/install-agent.ps1'))) -Server 'wss://SERVER:8443' -Code 'CODE' -CertSha256 'SHA256'"
```

**Linux:**

```sh
curl -fsSL https://github.com/nazdravan/guardian/releases/latest/download/install-agent.sh | sudo sh -s -- wss://SERVER:8443 CODE SHA256
```

The Windows installer finds and, if you agree, removes Guardian 2.x. The computer appears in the console, in the
room of its code, and follows the room's profile. One code can enroll a whole room. Agents update themselves:
*Settings → Agent updates* in the console.

### 4. Android app

Download [`guardian.apk`](https://github.com/nazdravan/guardian/releases/latest/download/guardian.apk) on the
phone and open it (allow installing from this source when Android asks; Android 7 or newer). Sign in with the
server address, the pin and your account; on a brand-new server the app can also create the first administrator
with the bootstrap code. Teachers switch profiles, open a link, shut a room down and collect works;
administrators also add computers. The app speaks English, Română, Русский, Español and Deutsch (*More → App →
Language*). A newer release installs over it and keeps the sign-in.

To build it yourself: `cd mobile && bash build.sh` (Flutter; the APK is written to `dist/guardian.apk`).

### Collecting works

In the console, **Collect works…** on a room copies the Documents folder of whoever is signed in on each computer
(Linux and Windows) into a folder on your computer, over the school network: no cloud account, no internet. Only new
or newer files are copied and nothing is deleted. Your computer must reach the students' ones on TCP port 11500 (the
Windows installer opens it). A teacher who is not an administrator enters a console code once, in *Local fallback…*.
Uploading to Google Drive or another rclone storage is optional (*Settings → Works storage*).

### Without internet on the computers

Download `guardian-<version>.zip` from the [releases](../../releases) on another machine, copy it over and unpack
it:

- **Server, Linux:** `cd server-linux && sudo ./install.sh`
- **Server, Windows:** see `server-windows/README.txt` (`guardian-server.exe service install`)
- **Console:** `console-windows/guardian-console.exe` (Windows); `cd console-linux && sudo ./install.sh`, or
  just `./guardian-console` (Linux)
- **Agent, Windows:** run `agent-windows/guardian-setup.exe` as administrator (fill in the server, the
  certificate SHA-256 and the code), or in an administrator `cmd`:
  `start "" /wait guardian-setup.exe install --server wss://SERVER:8443 --code CODE [--cert-sha256 SHA256]`
  (`start /wait` makes the prompt wait for the setup and keep its exit code)
- **Agent, Linux:** `cd agent-linux && sudo ./install.sh wss://SERVER:8443 CODE [SHA256]`

The console's Connection info shows these commands too, under *Without internet*.

### Removing

- **Agent, Windows:** from the unpacked `agent-windows/` (the release zip or
  [`guardian-agent-windows.zip`](https://github.com/nazdravan/guardian/releases/latest/download/guardian-agent-windows.zip)),
  run `guardian-setup.exe` as administrator → *Uninstall…*, or `guardian-setup.exe uninstall --yes` (add
  `--purge` to delete its enrollment, key and whitelist too)
- **Agent, Linux:** from the unpacked `agent-linux/` (the release zip or
  [`guardian-agent-linux.tar.gz`](https://github.com/nazdravan/guardian/releases/latest/download/guardian-agent-linux.tar.gz)):
  `sudo sh uninstall.sh`
- **Server, Windows:** `"C:\Program Files\Guardian Server\guardian-server.exe" service uninstall`
- **Server, Linux:** `sudo systemctl disable --now guardian-server
  guardian-server-update.path guardian-server-update.service`
- **Console, Linux:** `sudo sh console-linux/install.sh --uninstall` (from the release zip or
  [`guardian-console-linux.tar.gz`](https://github.com/nazdravan/guardian/releases/latest/download/guardian-console-linux.tar.gz));
  on Windows just delete `guardian-console.exe`, and for the AppImage its file

## How it works

```
                 guardian-server (gRPC + WebSocket, SQLite, TLS, port 8443)
              ▲ wss (agents keep one connection)     ▲ gRPC (console, CLI)
 ┌────────────┴───────────┐               ┌──────────┴──────────────┐
 │ guardian-agent          │               │ guardian-console         │
 │  └ guardian-worker      │◄──────────────┤ (or the server inside it)│
 └─────────────────────────┘  LAN, only when the agent is offline:    │
                              Noise channel, port 11500               │
```

The server pushes the effective profile to each agent the moment it changes; the agent saves it and enforces it
from boot, before any connection. Agents and consoles prove who they are with ed25519 keys created at
enrollment. The full design is in [`specs/2026-11-17-rust-rewrite-design.md`](specs/2026-11-17-rust-rewrite-design.md).

## Build

Rust 1.95 or newer:

```sh
cargo build --workspace
cargo test --workspace --all-features
cargo clippy --workspace --all-targets --all-features -- -D warnings
```

Windows release binaries are built for `x86_64-pc-windows-msvc` (server, CLI, 64-bit agent) and
`i686-pc-windows-msvc` (32-bit agent, console, setup); CI builds them and `scripts/package.sh` packs the archive
(`.github/workflows/release.yml`).

## Documentation

| | |
|---|---|
| [`specs/server.md`](specs/server.md) | the server: accounts, rooms, profiles, enrollment, the agent protocol, TLS |
| [`specs/agent.md`](specs/agent.md) | the agent and worker: enforcement, offline state, install |
| [`specs/console.md`](specs/console.md) | the teacher's console |
| [`specs/local-fallback.md`](specs/local-fallback.md) | local fallback mode |
| [`specs/setup.md`](specs/setup.md) | `guardian-setup` on Windows |
| [`specs/mobile.md`](specs/mobile.md) | the Android app |
| [`specs/api.md`](specs/api.md) | the gRPC API reference |

Guardian 3.0 does not work with 2.x agents, servers or the 2.x Android app. The Android app in `mobile/` is
rewritten for 3.0 ([`specs/mobile.md`](specs/mobile.md)); each release carries it as `guardian.apk`. The
2.x video walkthrough (in Romanian) is still on [YouTube](https://www.youtube.com/watch?v=CkksD9YpDVw).

## License

[MIT](LICENSE)
