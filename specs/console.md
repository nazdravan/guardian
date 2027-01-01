# Guardian 3.0 Console (Rust, egui)

Status: stage 3a of [`2026-11-17-rust-rewrite-design.md`](2026-11-17-rust-rewrite-design.md) (§9.6, §14 point 3),
implemented, on `main` since 3.0.1 (plan: [`plans/2026-11-18-rust-3-stage3a-console.md`](plans/2026-11-18-rust-3-stage3a-console.md)).
It replaces `tools/server-gui` (Go). It talks to the server of [`server.md`](server.md); agents are
described in [`agent.md`](agent.md). The UI is in English.

## Layers (`crates/guardian-console`)

| Module | What | Depends on egui |
|---|---|---|
| `settings` | `console.toml`, `Mode` (remote / embedded), `Secret`, file locations, URL and pin validation | no |
| `fleet` | `Fleet`: rooms, computers, profiles built from `Watch` events; `RoomView`, `ComputerView`, `connection_text` | no |
| `connect_info` | `AgentTarget`, the Windows/Linux enrollment commands, LAN fallback addresses, the "no agent yet" rule | no |
| `embedded` | `start_embedded` (the `guardian-server` library in process), `EmbeddedState`, data-dir ACL | no |
| `kills` | the "Stopped programs" query (`KillsQuery`, `Period`) and local times (`chrono`; `cargo deny` ignores its "unmaintained" advisory RUSTSEC-2026-0543 until it is replaced with `jiff`) | no |
| `instance` | single instance: `console.lock` taken with `File::try_lock` | no |
| `firewall` | the Windows Firewall rule (`netsh`, elevated through `Start-Process -Verb RunAs` when needed) | no |
| `backend` | a thread with its own tokio runtime: `Action` in, `Event` out; connection, login, `Watch`, admin calls | no |
| `ui` | `ConsoleApp<B: Backend>`: draws only from events, sends only actions | yes |
| `logging` | `console.log` rotation (1 MiB, two old files), panic hook | no |
| `fallback` | local fallback mode: `key` (`console.key`), `cache` (`FallbackCache`, `Reach`), `client` (`LocalClient`: probe, switch, discovery) | no |
| `testing` (feature) | `FakeBackend` for UI tests | no |

Every `Action` runs under `catch_unwind`: a panic becomes `Event::Error("Internal error in …")` and the window
stays up. No `unsafe` in the crate.

## Files

| | Windows | Other OS (development) |
|---|---|---|
| Settings `console.toml` (0600) | `%APPDATA%\Guardian\console.toml` | `<config dir>/guardian/console.toml` |
| Lock `console.lock` | next to the settings | next to the settings |
| Embedded server data | `%ProgramData%\Guardian\server\` (ACL: SYSTEM, Administrators, the creating user; not the 2.x `Guardian Server` folder, whose `guardian.db` has another schema) | `<data dir>/guardian-server/` (0700) |
| Log | `%LOCALAPPDATA%\Guardian\console.log` | `<cache dir>/guardian/console.log` |
| Fallback key `console.key`, cache `fallback.pb` (0600) | next to the settings | next to the settings |

`console.toml` keys: `mode` (`remote` | `embedded`), `server` and `cert_sha256` (remote), `port` (embedded,
default 8443), `login` (last login), `token` (the session; removed on sign-out and when the server ends the
session), `fallback_port` (agents' local fallback port, default 11500). The token never reaches the log or the
screen.

**Local fallback** (remote mode only): the **Local fallback…** window enrolls this console (a console code, or
**Enable (create a code)** for an admin). While the server cannot be reached the sign-in screen offers
**Work locally (fallback mode)…** and a signed-in user gets a banner with **Work locally (fallback mode)**; in
fallback mode the room cards come from the computers' own answers, free profiles are not offered, admin tabs
are hidden and the banner says changes are undone when the server is back. See
[`local-fallback.md`](local-fallback.md).

## Modes

- **Remote:** `https://host:port` (port 8443 added when missing; `http://` is refused) and an optional
  certificate SHA-256 (64 hex digits, `:` and spaces ignored). A brand-new remote server is initialised from
  `guardian-cli init`.
- **Embedded:** the console starts `guardian-server` on `0.0.0.0:<port>` with a self-signed certificate and
  talks to it on `https://127.0.0.1:<port>` with that certificate's pin. On the first start the console asks for
  the first administrator itself (it holds the bootstrap code). The server stops when the window closes; agents
  then keep their last state. If the port is taken the card says so in words and never shows "running".
  On Windows, when the firewall rule `Guardian Console server` (TCP inbound, any profile,
  `remoteip=localsubnet`) is missing, a banner offers **Open firewall port…**: one UAC prompt runs
  `cmd /c netsh … delete & netsh … add`. System tools (`netsh`, `icacls`, `whoami`, `cmd`, `powershell`) are
  started by absolute path under `%SystemRoot%\System32`, never by bare name.
- The sign-in screen always has **Change mode…** (and **Retry** when the embedded server failed), so a typo in
  the address or a busy port never leaves the console stuck, whatever the user's role.
- Connect, sign-in, sign-out, server start/stop and Change mode run one at a time, in order; admin calls run in
  parallel. `UNAUTHENTICATED` on any call ends the session like it does on `Watch`.
- Both modes reconnect with backoff 1 s → 30 s and keep showing the last state with "Reconnecting… (attempt N)".
  `UNAUTHENTICATED` (expired session, disabled user) sends the user back to sign-in with the reason.

## Screens

```
┌ Guardian Console ─────────────────────────────────────────────────────────┐
│ ▇ Server running on this computer · port 8443            (green/amber/red)│
│ ▁ No computer has connected yet… [Connection info…]           (banners)   │
│ Overview  Rooms  Profiles  Computers  Users  Settings     (admin only)    │
│ ┌ Sala 1   12/14 online        Profile [Lesson ▾] ┐                        │
│ │ pc-01   ● Online             Lesson             │                        │
│ │ pc-02   ● Offline · 5 min ago Lesson             │                        │
│ └──────────────────────────────────────────────────┘                        │
│ Signed in as prof (teacher) [Change password…] [Sign out] [Connection info…]│
└───────────────────────────────────────────────────────────────────────────┘
```

- **Setup** (no mode yet): **Connect to a server** or **Run the server on this computer**.
- **Sign in** / **Create the administrator account** (embedded first run; passwords of 8+ characters, typed
  twice).
- **Overview** (everyone): rooms by name with "n/m online", the active profile switch, computers (online first).
  With the server (not in fallback mode) each room with computers has a red **Shut down all…**: a modal "Shut down
  <room>?" says how many online computers power off **now** (unsaved work is lost) and how many offline ones are
  skipped, with **Keep them off** (unchecked) and **Cancel** / **Shut down** (off when none is online and Keep is
  unchecked). It sends `Action::ShutdownRoom{room_id, name, keep_off}`: `SetRoomPower{power_off: true}` first when
  kept off, then `SendCommand{room_id, shutdown{0}, ttl_seconds: 30}`, then `GetCommand` every 500 ms (at most
  10 s, until no target is `delivered`); the green message reads "Sala 1: 5 of 8 shutting down (2 offline, 1 with
  an agent too old); kept off". A kept-off room (`Room.power_off`) shows in red "Kept off: a computer started here
  shuts down as soon as it reaches the server." with **Let them start** (`Action::SetRoomPower{power_off:
  false}`). Kept off lives only on the server: a computer without the server runs.
  **Collect works…** (every room with computers, also in fallback mode; `ui/works.rs`) asks for a folder on this
  computer (typed or picked; the last one is `works_dir` in `console.toml`, first `~/Guardian works`). **Collect to
  this computer** sends `Action::CollectWorksLocal{room_id, name, folder}`: the copy over the school network
  ([`local-fallback.md`](local-fallback.md#collecting-works)), followed in a window with one row per computer
  (`Event::Works`). **Upload to the works storage** (with the server) sends `Action::CollectWorks{room_id, name}`:
  `SendCommand{room_id, collect_works, ttl_seconds: 3600}` ("Sala 1: collecting works…"), then `GetCommand`
  every 2 s (at most 55 min, until no target is `delivered`) and the green message "Sala 1 works: 5 uploaded
  (37 files), 2 offline, 1 nobody signed in, 1 failed (pc-02: …)" (`collect_summary`). While the storage is not
  set up the server's `FAILED_PRECONDITION` text shows as the error.
  **Open link…** (every room with computers, with the server) asks for the address in a dialog ("Open a link on
  Sala 1", field **Link**, Cancel / Open or Enter); `guardian_core::site::normalize_url` adds `https://` when it is
  missing and shows why a link is refused (e.g. `file://`) under the field. Then `Action::OpenLink{room_id, name,
  url}`: `SendCommand{room_id, site_open, ttl_seconds: 60}` (`OPEN_LINK_TTL_SECONDS`), `GetCommand` every 500 ms
  for up to 15 s, and "Sala 1: link opened on 5 of 8 (2 offline, 1 nobody signed in, 1 failed (pc-02: …))"
  (`open_link_summary`).
  Admins also see "Not in a room".
- **Stopped programs** (everyone, not in fallback mode) — the programs the agents closed, newest first: time in
  the console's local time zone ("14:05" today, "Wed 16 Dec 14:05" this week, a full date before), computer,
  program, user ("—" when unknown) and **Starts** `×count` per minute (starts, not processes: the agent counts
kills less than 3 s apart once; the header's hover text says so); filters **Computer** (all / one) and **Period**
  (last hour, today (default), last 7 days, everything kept), **Refresh**, and a refresh every 30 s while shown
  (`Control.ListKills`, at most 2000 rows; rows follow the computer's current room). Shown:
  - as a tab next to **Overview** (teachers see the tab bar too), with a **Room** filter (all rooms, each room,
    "Not in a room" for admins);
  - in a window from **Stopped programs…** on each room card and on "Not in a room", from a computer's name in
    the overview, and from **Stopped programs…** on each row of the Computers tab. The server has no "without
    a room" filter, so "Not in a room" asks for every computer and keeps the unassigned ones.
  - Admins get **Allow** on each row (a11y "Allow <program> on <computer>"): `Action::AllowProgram` reads the
    computer's whitelist (`GetLocalWhitelist`), adds the program to the change still waiting, else to the
    reported list (`kills::allow_plan`), and sends it (`SetLocalWhitelist`; applied now, or when the computer
    connects). A computer that never reported its list gets an error instead of a blind overwrite. Once the
    console has seen the program in that whitelist the row shows "In whitelist". It helps only in whitelist
    mode: a program on a blocked (blacklist) list is still stopped. Teachers have no button (admin RPCs).
  - Admins also get **Allow in profile** (a11y "Allow <program> in profile <profile>") on rows whose computer's
    effective profile allows only listed apps: `Action::AllowInProfile` reads the profile fresh from the server
    (`ListProfiles`, so an edit made meanwhile is kept), adds the program (`kills::profile_plan`) and saves it
    (`UpdateProfile`); every computer using that profile, in every room, gets it. The hover text names the rooms
    using it now. Not shown for blocked-list or free profiles (adding would block the program or change
    nothing; the backend refuses too); "In profile" once the profile has the program.
- **Admin tabs:** Rooms (add, rename, delete) · Profiles (mode in words, application list, new/delete) ·
  Computers (room, exception, stopped programs, whitelist, rename, revoke) · Users (add, role, rooms, disable/enable, reset password) ·
  Settings (default profile, retention days; **Works storage (optional)**: "Set up: drive — folder …" or
  "Not set up.", **Folder**, **rclone remote** (a hidden multi-line field; empty keeps the stored remote), the
  `rclone authorize "drive"` / `"dropbox"` hint and the advice to use an account only for works, **Save works
  storage** / **Remove** (`Action::LoadWorksStorage`, `Action::SaveWorksStorage`); **Server**: its version, **Update the server to 3.0.8**
  (`Action::UpdateServer{version}`, after a question) and the progress, asked for every 3 s while it runs; **Agent updates**: "Agents:
  3.0.0 on 12, 3.0.1 on 2" (from the fleet), "Newest release on GitHub: 3.0.1" with **Check now**
  (`Action::CheckAgentUpdate`; its error in red), **Update all agents to 3.0.1** while that is not the target,
  "Agents are asked to run …" and **Stop updating** (`Action::SetAgentUpdate{version}`, "" = stop), and each
  computer's `update_error` in red (`Action::LoadAgentUpdate` when the tab opens); the console's mode, port,
  data dir, and the server address and the certificate SHA-256 with **Copy address** / **Copy fingerprint**;
  **Change mode…**).
- **Whitelist…** (admin, each row of the Computers tab; `ui/whitelist.rs`): the computer's local
  `whitelist.txt` — programs allowed there in whitelist mode on top of the profile's list. Shows how many
  programs the computer reported and when, an editor with one program per line (bad lines named in red, **Save**
  only when changed and valid, **Undo changes**, **Refresh**), "waiting for the computer to apply the change"
  (or "offline; it applies it when it connects", or "agent too old") and the last error from the computer.
  `GetLocalWhitelist` again every 3 s while a change waits, else every 30 s. Closed on logout and in fallback mode.
- **Connection info…:** a room code (50 uses, 1 day) or a single-computer code (15 min), then the exact
  commands with **Copy** (`connect_info.rs`). First the online installers, which download the agent from the
  newest GitHub release, so nothing has to be unpacked on the student computer (see
  [Installing from GitHub](setup.md#installing-from-github)):
  - Windows (command prompt or PowerShell opened as administrator): `powershell -NoProfile -Command
    "[Net.ServicePointManager]::SecurityProtocol='Tls12'; & ([scriptblock]::Create((New-Object
    Net.WebClient).DownloadString('https://github.com/nazdravan/guardian/releases/latest/download/install-agent.ps1')))
    -Server 'wss://<host>:<port>' -Code '<code>' [-CertSha256 '<pin>']"`;
  - Linux: `curl -fsSL https://github.com/nazdravan/guardian/releases/latest/download/install-agent.sh | sudo sh
    -s -- wss://<host>:<port> <code> [<pin>]`;
  - folded under "Without internet: from the unpacked release archive": `start "" /wait guardian-setup.exe
    install --server wss://<host>:<port> [--cert-sha256 <pin>] --code <code>` (in `agent-windows`) and
    `sudo ./install.sh wss://<host>:<port> <code> [<pin>]` (in `agent-linux`);
  - embedded: the PC's private IPv4 addresses as a fallback when agents cannot resolve its name.

## Roles and confirmations

A teacher sees only their rooms (the server filters `Watch`) and only the profile switch. Every refused call
shows the server's answer ("You are not allowed to do that."). Confirmations, all with **No** as the safe
answer: switching a room to a `free` profile ("All N computers in <room> will run anything. Continue?"),
deleting a room or profile, revoking a computer, disabling a user, changing the console's mode.

## Rendering and clipboard

- Renderer: OpenGL (`glow`) first on Linux, like furnica (wgpu on Vulkan garbled the window and lost the device
  on a laptop with an NVIDIA MX150 under NVK, `VK_ERROR_DEVICE_LOST`); wgpu first elsewhere (on Windows it falls
  back to WARP on a PC without a GPU driver, where OpenGL does not start). The other one is tried when the first
  fails; `GUARDIAN_RENDERER=gl|wgpu` picks the first. wgpu asks for the **integrated** GPU
  (`PowerPreference::LowPower`; `WGPU_POWER_PREF=low|high|none` overrides); `guardian-setup` uses the same
  options (wgpu first, `GUARDIAN_RENDERER=gl` forces OpenGL).
- The window's app id (Wayland) / class (X11) is `guardian-console`, the `StartupWMClass` of the menu entry
  that `packaging/console-linux/install.sh` installs.
- eframe is built with its `clipboard` feature (it is off with `default-features = false`); without it copy and
  paste did nothing in any text field. On GNOME Wayland arboard logs that it falls back to the X11 clipboard.

## Known limitations

- `Watch` does not send profile edits: another admin's profile changes appear when the Profiles tab is opened
  again (the console reloads profiles on opening it and after its own edits).
- The other one-shot commands (message, restart, program, site) have no buttons yet, and fallback mode runs no
  commands; shutting a room down (above) is the only one, with the server.
- After the server returns the console can take up to 30 s (its reconnect backoff) to leave fallback mode.
- The window was opened on macOS and on Linux (Fedora, GNOME Wayland); it has not been seen on Windows.
- The `●` glyph is not in egui's bundled fonts, so the online dot is drawn as a shape.

## Tests

`cargo test -p guardian-console --features testing`:
- `settings`, `fleet`, `connect_info`, `logging`, `binary` — pure;
- `backend_conn`, `backend_actions`, `embedded` — `RealBackend` against `TestServer` / the embedded server;
- `ui_main`, `ui_admin`, `ui_kills`, `ui_whitelist` — `egui_kittest` with `FakeBackend`, headless. kittest also fails on
  missing glyphs;
- `real_embedded` (Unix) — the embedded server and the real `guardian-agent` (enroll, run); on Linux a copy of
  `sleep` named `guardian-test-game` is killed under "Lesson" and lives under "Free". Needs
  `cargo build --workspace --bins`.
- `fallback_cache`, `fallback_client`, `backend_fallback`, `ui_fallback` — local fallback mode (agents from the
  `guardian-agent` library on `127.0.0.1`);
- `real_fallback` (Unix, ~75 s) — the real `guardian-agent` binary follows a local switch while the server is
  stopped, and the server's profile wins when it is back.

CI: the `linux` job runs them all; the `windows` job runs the crate's tests and builds
`guardian-console.exe` for `i686-pc-windows-msvc` (artifact `console-windows`).

Release: `console-windows/guardian-console.exe` (also published alone) and, from the release's `linux` job
(ubuntu-22.04, so it runs on Ubuntu 22.04 / Debian 12 and newer), `console-linux/`: `guardian-console`,
`install.sh` (root; `/usr/local/bin/guardian-console`, the menu entry
`/usr/local/share/applications/guardian-console.desktop` and its icon in `/usr/local/share/pixmaps`; `--uninstall`
removes them, the users' settings stay), `README.txt`. `guardian-console-linux.tar.gz` holds that folder alone and
`install-console.sh` fetches it (`curl -fsSL …/releases/latest/download/install-console.sh | sudo sh`, see
`specs/setup.md`). `guardian-console-x86_64.AppImage` (`scripts/appimage.sh`, from the same binary) runs without
being installed: `AppRun` is the program itself, no libraries are bundled (OpenGL and X11/Wayland come from the
system), the settings are the same `~/.config/guardian`. Without FUSE: `--appimage-extract-and-run`.

## Manual checks on Windows (before release)

1. As a user **without** administrator rights: remote mode connects, signs in, switches a room profile.
2. Embedded mode: the firewall banner appears; **Open firewall port…** shows exactly **one** UAC prompt; afterwards
   `netsh advfirewall firewall show rule name="Guardian Console server"` shows `remoteip=LocalSubnet`.
3. An agent on another PC enrolls with the command from Connection info and appears online.
4. Closing the window stops the server; the agent keeps its last profile.
5. A second start shows "Guardian Console is already running."
6. Names with diacritics (a profile or room renamed to "Lecție", "Sală") display correctly.
7. Start `guardian-console.exe` from Downloads, and on a PC that still has a 2.x `Guardian Server` data folder:
   both work (the 3.0 data goes to `%ProgramData%\Guardian\server`).
8. On a PC without a GPU driver the window still opens (wgpu WARP or the glow fallback); otherwise the error
   dialog names the log file.
