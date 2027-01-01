# Guardian 3.0 Agent (Rust)

Status: stage 2 of [`2026-11-17-rust-rewrite-design.md`](2026-11-17-rust-rewrite-design.md) (§10), implemented, on `main`
since 3.0.1 (plan: [`plans/2026-11-18-rust-3-stage2-agent.md`](plans/2026-11-18-rust-3-stage2-agent.md)).
It talks to the stage 1 server described in [`server.md`](server.md). No compatibility with the 2.x Go agent.

## Crates

| Crate | Role |
|---|---|
| `guardian-platform` | Everything the agent needs from the OS behind the `Platform` trait: processes, kill, process-start events, trusted roots, system info, active user session, spawning in that session, powering off (`power`: the `shutdown` command line per OS); local IPC (`ipc`). Feature `testing` = `FakePlatform` |
| `guardian-agent` | Library (enroll, connection, engine, worker manager, files, self-update) + binary `guardian-agent` |
| `guardian-worker` | Library `run(endpoint, connect_timeout)` / `run_with(…, opener)` + binary `guardian-worker`, started in the user session: hello, ping/pong, opening links (`site.open`) |
| `guardian-core` | Unchanged role: the kill/allow decision (`enforce::decide`) and `TrustedRoots` live here |

`guardian-platform` modules: `linux/` (`procs.rs` — `/proc`; `events.rs` — proc connector via `netlink-sys`;
`session.rs` — `loginctl` + spawn as the user), `windows/` (`procs.rs` + `ffi_procs.rs` — ToolHelp, verified kill
on one handle; `events.rs` — ETW via `ferrisetw`; `session.rs` + `ffi_session.rs` — WTS + `CreateProcessAsUserW`;
`ffi_pipe.rs` — pipe client PID), `unsupported.rs` (macOS dev), `fake.rs`, `ipc.rs`. `unsafe` exists only in
`windows/ffi_*.rs`; Linux has none.

`guardian-agent` modules: `config.rs` (`AgentConfig`, `AgentPaths`), `store.rs` (atomic writes, key, state,
`SeenIds`, local whitelist), `local_whitelist.rs` (`WhitelistSync`: reports `whitelist.txt` to the server,
writes the console's changes), `kills.rs` (closed programs), `engine.rs` (enforcement), `conn.rs` (enroll + WebSocket with backoff), `agent.rs`
(`run`, `AgentHandle`, state/command rules), `worker.rs` (`WorkerManager`), `local.rs` (local fallback rules,
switch and journal), `listener.rs` (the local fallback listener), `main.rs`, `service_windows.rs`. Local fallback
mode is described in [`local-fallback.md`](local-fallback.md).

## Files

| | Linux | Windows |
|---|---|---|
| Binaries | `/opt/guardian-agent/` | `%ProgramFiles%\Guardian\` (64-bit agent on 64-bit Windows) |
| Config `agent.toml` | `/etc/guardian-agent/` (0600, root) | `%ProgramData%\Guardian Agent\` |
| Data dir | `/var/lib/guardian-agent/` (0700, root) | `%ProgramData%\Guardian Agent\` (ACL: SYSTEM + Administrators) |
| Worker IPC | `/run/guardian-agent/worker.sock` (dir 0711, socket 0666) | `\\.\pipe\guardian-agent-worker` |

`agent.toml`: `server` (`wss://host:port`), `cert_sha256` (optional pin), `computer_id` (set by `enroll`),
`local_port` (optional: local fallback TCP + UDP port, default 11500, `0` = off; kept by a re-enrollment).
Data dir: `agent.key` (ed25519 seed, 32 bytes, private), `state.pb` (`StoredState`: last `AgentState`, trusted
consoles and users, save time, computer id), `seen.txt` (last 1000 command ids), `whitelist.txt` (local, one name
per line, `#` comments; invalid names are skipped and logged once per change of the file, not on every
5 s check; when missing at start, the agent writes it from the programs running then), `local.pb` (`LocalStore`: the local profile switch and the journal of local actions,
private), `kills.pb` (`KillStore`: closed programs the server has not acked yet, private), `agent.log` (Windows
service only). Every state write is temp file + `sync_all` + `rename`.

## Startup and state rules

1. Load the config (no `computer_id` → `NotEnrolled`), the key, and `state.pb`. Without a saved state the default
   applies: profile `Lesson`, blacklist, empty list, id 0 — kills nothing, is not `free`.
2. The engine starts enforcing that state **before** any connection attempt (the Windows service reports `Running`
   at this point).
3. The connection starts (backoff 1 s → 60 s with ±20 % jitter, back to 1 s after an authenticated connection).
4. A received `AgentState` is applied only if its `version` is strictly greater than the current one (or the
   current one is the default, version 0); it is then saved and the engine rescans at once.
5. `Welcome` and trust updates replace the saved consoles/users.
6. Commands are deduplicated by id (`SeenIds`, 1000, saved before the command runs, so a shutdown never runs
   again after the reboot). The agent announces `capabilities = ["local.whitelist", "power.shutdown", "files.collect"]`;
   each new command id gets exactly one `CommandResult` (`run_command`):
   - `shutdown{countdown_seconds}` → `Platform::power_off` (countdown capped at 3600): `ok` "shutting down in
     N s" once the system's `shutdown` accepted it, `failed` with its error otherwise. Windows:
     `%SystemRoot%\System32\shutdown.exe /s /f /t N /d p:0:0` (Windows shows the user its own countdown).
     Linux: the first of `/usr/sbin/shutdown`, `/sbin/shutdown`, `/usr/bin/shutdown` with `-P now` or
     `-P +M`, the countdown rounded **up** to whole minutes (logged-in users get the system's notice). The
     command line is built by `guardian_platform::power::shutdown_command`.
   - a command whose `expires_at_unix` has passed (clock skew, a late resend) → `failed` "expired before it
     arrived", nothing runs;
   - `collect_works` → see "Collect works" below (the result comes when the upload ends);
   - every other command (message, program start, site, restart) → `unsupported`.
   The local fallback channel still runs no commands: it answers `unsupported` and its `Status` reports
   `LOCAL_CAPABILITIES = ["local.whitelist"]`.
   A second `shutdown` while the computer is already powering off answers `ok` "already shutting down".
6a. **Kept off** (`AgentState.power_off`, the room's `SetRoomPower`): after every server state (Welcome or a
   push) with `power_off` the agent powers off at once (`Platform::power_off(0)`, once). The flag is **never
   saved**: `state.pb` is written with `power_off = false` and a saved `true` is dropped when loaded, so a
   computer that starts without the server runs normally; with the server it powers off as soon as it is
   connected, until the room is let start again.
7. `revoked` from the server: the connection stops, the last policy keeps being enforced.
8. A saved state whose `computer_id` is not this enrollment's is ignored (another server, or a re-enrollment),
   and a successful `enroll` deletes `state.pb`, `seen.txt`, `local.pb` and `kills.pb`.
9. Offline = no authenticated connection for 60 s; only then are local fallback requests accepted.
10. A local profile switch (`local.pb`) applies on top of the server state, also after a restart, until the
    server answers again: then the journal is sent (`LocalAudit`), the switch is dropped and the server state
    is re-applied even when its version did not change. Journal entries are deleted on `LocalAuditAck`.

## Enforcement (`engine.rs`)

- **Events mode**: Linux proc connector (exec events; needs root/`CAP_NET_ADMIN` on older kernels and the host
  network namespace — inside a container without `--network host` it is refused), Windows ETW
  (`Microsoft-Windows-Kernel-Process`, keyword `0x10`, event 1, session `GuardianAgentProcessTrace`; needs admin).
  Each start is looked up and judged at once.
- **Reconciliation**: full scan at start, on every new state and every 10 s.
- **Polling fallback**: if the event source cannot start or dies, a full scan every 1 s; the source is retried
  every 60 s; each switch logs one `warn!`. Lost events (`ENOBUFS`) trigger a full scan.
- Kill: re-read name, executable and start marker for the PID and kill only if unchanged (Linux `SIGKILL` after the
  check; Windows checks and terminates on the same handle) — no PID-reuse kills.
- Never killed: the agent itself, the current worker PID, protected processes (`guardian-core::protected`).
- A protected name counts only for an executable under the OS's **trusted roots** (`TrustedRoots`), so renaming a
  game to `svchost.exe` in Downloads does not protect it:
  - Linux: `/usr`, `/bin`, `/sbin`, `/lib`, `/lib64`, `/opt/guardian-agent`. The path counts only if
    `/proc/<pid>/exe` is the same file (device + inode) as that path in the agent's own mount namespace — a
    process in its own namespace can make the link text say `/usr/bin/bash` for any file; otherwise the trust
    path is the untrusted `/proc/<pid>/exe` (the name still comes from the link text). A deleted executable
    (after a package upgrade) counts if it has no links left and sits on the reported directory's filesystem.
    Kernel threads (`PF_KTHREAD` in `/proc/<pid>/stat`) are never reported; a user process whose exe cannot be
    read is protected only by name, so an agent without `CAP_SYS_PTRACE` still enforces Exam (it just loses
    the trusted-path check). Lab machines should also disable unprivileged user namespaces.
  - Windows (`trusted_roots_from`): recursively `%SystemRoot%\System32`, `SysWOW64`, `SystemApps`,
    `ImmersiveControlPanel`, `%ProgramFiles%\WindowsApps`, `PowerShell`, `Windows Defender`, `Guardian`,
    `%ProgramData%\Microsoft\Windows Defender\Platform`; files directly in `%SystemRoot%`; excluded (users can
    write there): `System32\spool`, `System32\Tasks`, `System32\com\dmp`, `System32\Microsoft\Crypto`,
    `System32\Tasks_Migrated`, `System32\FxsTmp`, `SysWOW64\Tasks`, `SysWOW64\Tasks_Migrated`,
    `SysWOW64\com\dmp`, `SysWOW64\FxsTmp`, `Temp`, `Tracing`. Case-insensitive, `/` = `\`, `..` never trusted. A
    process that cannot be opened is protected only by name.
- Process names come from the executable's file name (Linux `comm` is cut to 15 bytes).
- On an OS without process control (macOS dev) the engine logs
  `process control is not supported on this OS` once and idles; the connection still works.

## Closed programs (`kills.rs`)

Every kill is noted in `kills.pb` (`KillLog`) with the program name and the account that ran it, asked from the
platform just before the kill (`Platform::process_user`: Linux the owner of `/proc/<pid>`, by name or uid;
Windows the user of the process's WTS session, none for session-0 services). Entries are grouped by minute,
name and user (`count`); an entry grows until it is sent, after that a kill in the same minute opens a new one.
`seq` follows the clock in milliseconds (at least the last seq + 1), so it keeps growing if `kills.pb` is lost.
`count` is starts, not processes: kills of the same name and user less than 3 s apart (`SAME_START_GAP_MS`) count
once, for at most 10 s from the first (`MAX_START_MS`, so a program restarted in a loop keeps counting). One start
often ends in several kills — e.g. GNOME's search starts `firefox --dbus-service` in the background on every
keystroke, and helper or child processes of the same program. Only the log line `killed X (pid N)` is per process.

- Every 5 s: new entries are sent as `KillReport` (at most 1000 per frame) while online, and `kills.pb` is
  written if it changed (also on shutdown). On every new connection all unacked entries are sent again.
- `KillReportAck{up_to_seq}` deletes the entries up to that seq. Offline the journal keeps growing; at most 5000
  entries, the oldest dropped first. Names and users are cut to 200 characters.

## Collect works (`works.rs`)

This is the upload to a storage. A console can also copy the files over the school network (`works_local.rs`, also on
Windows): see [`local-fallback.md`](local-fallback.md#collecting-works).

The agent announces `files.collect`. `WorksStorage{config, folder}` from the server is kept **in memory only**
(`WorksCtx`); a new one replaces it. It comes in `Welcome.works_storage`, applied before `Welcome.pending`,
so a collection sent while the computer was off finds it, and as a `WorksStorage` frame on a change. `CollectWorksCmd` (deduped and expiry-checked like every command) runs in
a background task, one at a time ("a collection is already running" otherwise):

1. No storage → `failed` "the works storage is not set up on the server"; no rclone → `failed` "rclone is not
   installed next to the agent" (`find_rclone`: next to `guardian-agent`, then on Linux `/usr/bin`,
   `/usr/local/bin`, `/snap/bin`; `AgentOptions.rclone` overrides it in tests).
2. The signed-in user (`Platform::active_session`; none → `no_user` "nobody is signed in") and their Documents
   folder (`Platform::documents_dir`; Linux: `XDG_DOCUMENTS_DIR` from `~/.config/user-dirs.dirs` or
   `~/.configtde/user-dirs.dirs`, else `~/Documents`; Windows: not yet, it answers `failed`). A missing folder →
   `ok` "nothing to upload: no folder …".
3. `rclone copy <Documents> guardianworks:<folder> --config <data>/rclone-works.conf --use-json-log --log-level
   INFO --stats 0 --max-size 30M --retries 2 --low-level-retries 10` (`works::copy_flags`; files over 30 MB —
   films, games, ISO images — are skipped so a free 15 GB Google account does not fill up; a `drive` remote also
   gets `--tpslimit 2`, as Drive takes only about 2 new files a second per account and the whole room uploads to
   one account at once), the remote given as `RCLONE_CONFIG_GUARDIANWORKS_<KEY>`
   environment variables (`guardian_core::works::rclone_env`); the config file only catches a refreshed token
   and is deleted afterwards. Only new or changed files are uploaded; nothing is deleted on either side.
4. The JSON log on stderr is summarised (`LogSummary`: "Copied…" lines, the last error): `ok` "N files
   uploaded" / "nothing new to upload", or `failed` with the last error; stopped after 50 min.

## Self-update (`update.rs`, `agent.update`)

The installed agent (`main.rs`: `UpdateOptions::production(<exe dir>)`) announces `agent.update`. An admin picks
a release in the console or the app (`SetAgentUpdate`); the server sends `AgentUpdate{version}`, and only the
version, never an address or a file:

1. Same as the running version → `UpdateStatus{version, error: ""}`. A version rolled back here before
   (`update-failed.txt`) is not tried again ("rolled back: …"). One update at a time.
2. `install`: downloads `https://github.com/nazdravan/guardian/releases/download/<version>/agent-update.txt` and
   `.sig` (`guardian_client::https::Fetcher`: system + Mozilla roots, https only, redirects followed, size
   limits, 10 min per file), checks the ed25519 signature against the compiled
   `guardian_core::update::RELEASE_PUBLIC_KEY` and that the manifest is for that version, takes this platform's
   files (`this_platform()`: `linux-x86_64`, `windows-x86_64`, `windows-x86`; only `guardian-agent[.exe]` and
   `guardian-worker[.exe]`), downloads each to `<name>.new` and checks size and SHA-256 (Unix mode 0755). Any
   failure → `UpdateStatus{version, error}` and nothing changes.
3. Writes `update.txt` in the data dir (`from`, `to`, `starts`), renames `<name>` → `<name>.old` and
   `<name>.new` → `<name>` (a running program may be renamed on both systems; a failed rename puts back what
   was swapped), then asks to restart: `run_until` returns `RunEnd::Restart`, the agent stops cleanly and exits
   with code 3 — systemd (`Restart=always`) or the Windows service manager (restart on non-crash failures,
   5 s) starts the new files. The profile is enforced again from `state.pb` before connecting, as on any start.
4. `on_start`: a marker for this version → its start is counted; the first Welcome confirms it (`.old` files and
   marker removed, `UpdateStatus{version, ""}`). More than 3 starts, or no connection within 2 min
   (`confirm_within`) → the `.old` files are put back (the new ones become `.bad`), the version is written to
   `update-failed.txt`, and the agent restarts on the old version. A marker for another version is dropped.

The release (`.github/workflows/release.yml`) carries these files: `scripts/agent-update.sh` writes
`agent-update.txt` and signs it with the GitHub secret `AGENT_UPDATE_SIGNING_KEY`, the PEM of the ed25519 key.
Before signing, the script compares the key's public half with `RELEASE_PUBLIC_KEY` in `update.rs` and stops
with an error when they differ, so a wrong secret fails the release instead of publishing files every agent
refuses. Without that secret a release has no update files. Losing the key means agents can only be updated by
reinstalling them with a new public key.

## Open a link (`site.open`)

The agent announces `site.open`. A `SiteOpenCmd{url}` (deduped and expiry-checked like every command) is
checked with `guardian_core::site::check_url` (`http://`/`https://`, a host, ≤ 2048 characters, no whitespace,
quotes, `<>` or control characters) and handed to the worker, which runs as the signed-in user with the session's
environment and so opens the user's own default browser:

1. No worker configured → `unsupported`; no worker connected → `no_user` "nobody is signed in" (or `failed` "the
   user session is still starting; try again" while one is starting).
2. `WorkerLink::open_url` sends `OpenUrl{id, url}` and waits up to 20 s for `OpenUrlResult{id, error}`; the
   worker checks the address again and runs `guardian_platform::browser::open_url_here` on a blocking thread:
   Linux `xdg-open <url>` (first of `/usr/bin`, `/usr/local/bin`, `/bin`), Windows
   `%SystemRoot%\System32\rundll32.exe url.dll,FileProtocolHandler <url>`. A non-zero exit is the error; a
   program still running after 5 s (a browser started in the foreground) counts as opened.
3. Result: `ok` "opened", or `failed` "cannot open the link: …". The agent's own profile still applies: a browser
   the room's profile blocks is closed right after it starts (the result still says "opened").

## Local whitelist from the console (`local_whitelist.rs`)

The agent announces the `local.whitelist` capability. After every Welcome, and every 5 s when the names in
`whitelist.txt` differ from what was last sent (edits by `guardian-setup` or by hand included), it sends
`LocalWhitelist{apps}`. `SetLocalWhitelist{id, apps}` replaces the names in the file (atomic write; the leading
`#` comments are kept, a new file gets a "edited from Guardian Console" header), the engine reloads it at once
(`Engine::reload_whitelist`) and the agent answers `LocalWhitelist{apps, applied_id: id}`, or with `error` and
the unchanged names when the file cannot be written. The list counts only in whitelist mode.

When `whitelist.txt` does not exist at start (installs without `guardian-setup`, e.g. Linux),
`write_if_missing` writes it before the engine starts from the programs running then, with the rule
`guardian-setup` uses at install (`guardian_core::whitelist::generate`): every process except those started
from a user's folders (`C:\Users\…`; `/home`, `/root`, `/tmp`, `/var/tmp`, `/run/user`, `/dev/shm`) and those
protected anyway; header "written by guardian-agent …". Without it an exam (whitelist) profile would close
every service not on the short protected list. If the processes cannot be listed, no file is written and the
next start tries again; an existing file (also an empty one) is never regenerated.

## Worker (`worker.rs`, `guardian-worker`)

- The agent listens on the IPC endpoint and checks the active session every 2 s:
  - Linux: `loginctl`, first session with `Active=yes`, `Remote=no`, `Class=user` (or `Class=greeter` with uid ≥ 1000: TDM on Q4OS keeps the greeter's session for the user who signs in), `Type` x11/wayland. The
    worker is spawned with the user's uid/gid, a clean environment (`XDG_RUNTIME_DIR`, `DBUS_SESSION_BUS_ADDRESS`,
    `DISPLAY`/`WAYLAND_DISPLAY`, `GUARDIAN_SESSION`, `USER`), cwd `/`, stdio to `/dev/null`.
  - Windows: `WTSGetActiveConsoleSessionId` + user name; `WTSQueryUserToken` → primary token → environment block
    → `CreateProcessAsUserW` on `winsta0\default`, no window.
- Only the PID returned by the spawn is accepted (peer PID from `SO_PEERCRED` / `GetNamedPipeClientProcessId`);
  any other connection is closed with a `warn!` (spec §10.4). The first frame must be `WorkerHello` within 5 s.
- Ping every 5 s; no pong for 10 s → the connection closes and a new worker starts at the next check. A started
  worker that never connects within 15 s is replaced. No session / logout → the connection closes (the worker
  exits); a different session → restart in the new one.
- Windows pipe instances carry an explicit security descriptor
  (`D:P(D;;GA;;;NU)(A;;GA;;;SY)(A;;GA;;;BA)(A;;0x12019b;;;IU)`: no network logons, interactive users read/write
  without creating pipe instances). The PID check is the real gate; anything the worker sends stays untrusted,
  since the worker runs as the student.
- Frames: big-endian u32 length + protobuf (`proto/guardian/v1/worker.proto`), at most 64 KiB. Agent → worker:
  `Ping`, `OpenUrl{id, url}`; worker → agent: `WorkerHello`, `Pong`, `OpenUrlResult{id, error}` (answers run in
  their own task, so pings keep flowing while a browser starts).
- The worker runs only if `guardian-worker` sits next to the agent binary. Its exit codes: 0 when the agent closes
  the connection, 2 when it cannot reach the agent within `--connect-timeout` (10 s).

## Binary

```
guardian-agent [--config PATH] [--data-dir DIR] [--log FILTER] <command>
  enroll --server wss://host:port --code CODE [--cert-sha256 HEX]   # exit 1 if already enrolled
  run                                                               # foreground until SIGINT/SIGTERM
  status                                                            # saved config/state, local switch, no IPC
  service install|uninstall|run                                     # Windows only
```

Every option also reads `GUARDIAN_AGENT_*` (`CONFIG`, `DATA_DIR`, `LOG`, `SERVER`, `CODE`, `CERT_SHA256`).
To re-enroll, delete `agent.key` and the config.

## Install

**Linux** (`packaging/agent-linux/`): `sudo ./install.sh wss://server:8443 CODE [CERT_SHA256]` copies
`guardian-agent` and `guardian-worker` to `/opt/guardian-agent/`, enrolls only if the config has no
`computer_id`, installs `guardian-agent.service` (root, `Restart=always`, `ProtectSystem=full`,
`NoNewPrivileges`, State/Configuration directories 0700, Runtime directory 0711, bounding set `CAP_KILL`
`CAP_NET_ADMIN` `CAP_SETUID` `CAP_SETGID` `CAP_SYS_PTRACE` `CAP_DAC_READ_SEARCH`). No `ProtectHome`/`PrivateTmp`:
the worker inherits the unit's mount namespace and needs the real home and `/tmp`. `uninstall.sh [--purge]`
keeps the enrollment and state unless `--purge`.

**Windows:** `guardian-setup.exe` does it (see [`setup.md`](setup.md)): it copies the agent and worker for the
OS's architecture to `C:\Program Files\Guardian`, runs `guardian-agent enroll …`, writes `whitelist.txt`, opens
port 11500 for the local network and runs `guardian-agent service install` — service `GuardianAgent`
("Guardian Agent"), automatic start, LocalSystem, recovery: restart after 5 s three times (counter reset after
a day). Both `enroll` (before the key is written) and `service install` give the data and config directories
owner Administrators and the protected ACL (a student may have pre-created the folder in `%ProgramData%`);
`service install` refuses an unenrolled computer.

## Tests

- macOS/any: `cargo test --workspace --all-features` (fake platform, `TestServer`; the Unix worker and binary tests).
- Linux container (`podman`, image with clippy): the same, plus `tests/linux.rs`; with
  `--cap-add NET_ADMIN --network host --pid host` and `-- --include-ignored`, the real proc connector test.
- Real run: `cargo build --workspace --bins && cargo test -p guardian-agent --test real_linux` — real server, CLI
  and agent, a copy of `sleep` named `guardian-test-game` killed, kept alive under `Free`, killed again with the
  server down. Passes as root, with the host network and as a non-root user (polling fallback).
- Windows: `tests/windows.rs` and the ETW test run only in CI (`.github/workflows/rust.yml`, job `windows`, which
  also builds the 32/64-bit `.exe` as the `agent-windows` artifact). Until the branch is pushed they have only
  been compiled and linted (`x86_64`/`i686-pc-windows-gnu`).

## Manual checks on Windows (before release)

1. Install the service with the 64-bit agent on 64-bit Windows and the 32-bit one on 32-bit Windows; both start
   and come online in the console/CLI.
2. `agent.log` shows events mode (ETW active), not the polling warning.
3. After a user logs in, `guardian-worker.exe` runs in that user's session (Task Manager → user column); after
   switching users it moves to the new session; after logout it is gone.
4. A blacklisted program is closed within a second.
5. In the exam profile, a program copied to Downloads and renamed `svchost.exe` is killed.
6. Reboot with the network unplugged: the saved state is enforced from boot (blacklisted program still closed).
