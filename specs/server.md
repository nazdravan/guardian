# Guardian 3.0 Server (Rust)

Status: stage 1 of [`2026-11-17-rust-rewrite-design.md`](2026-11-17-rust-rewrite-design.md), implemented, on `main`
since 3.0.1 (plan: [`plans/2026-11-17-rust-3-stage1-server.md`](plans/2026-11-17-rust-3-stage1-server.md)).
No compatibility with 2.x: new protocol, new database, fresh install.

## Crates

| Crate | Role |
|---|---|
| `guardian-proto` | `proto/guardian/v1/*.proto` compiled with `protox` (no `protoc`): prost types, tonic stubs, `FILE_DESCRIPTOR_SET` for reflection |
| `guardian-core` | OS- and network-free logic: profiles and the effective-profile rule, protected process lists, the kill/allow decision, ed25519 challenge keys, enrollment codes, feature registry |
| `guardian-server` | Library (`start(ServerConfig) -> ServerHandle`) + binary `guardian-server` |
| `guardian-client` | TLS with optional certificate pin, gRPC channel, bearer-token interceptor, WebSocket connector |
| `guardian-cli` | `guardian-cli`, the admin/teacher command line |

`.proto` files are the contract. `guardian-core` is the only place policy logic lives (server, agent and
console all call it).

## Server modules (`crates/guardian-server/src`)

| Module | Purpose |
|---|---|
| `lib.rs` | `start()`, `ServerHandle` (`local_addr`, `bootstrap_code`, `cert_sha256`, `state`, `shutdown`), background tasks |
| `config.rs` | `ServerConfig` (data dir, listen, TLS mode, timeouts, auth rate), `TlsMode` |
| `db/` | `Db { read, write }`, migrations, one file per table group |
| `batch.rs` | `Batcher`: command results, audit entries and `kill_log` rows written every 500 ms or 100 items, one transaction per batch |
| `auth.rs` | argon2id, session tokens, `Caller`, per-IP `RateLimiter`, login/password rules |
| `state.rs` | `AppState` and the hooks `policy_changed`, `trust_changed`, `computer_revoked`, command delivery/results/expiry |
| `hub.rs` | connected agents (`Hub`), `HubEvent` bus for `Watch`, `build_agent_state`, `build_trust` |
| `ws.rs` | `/agent/ws`: enrollment, challenge handshake, connection loop |
| `grpc/` | `Auth`, `Admin` (+ `admin_users`, `admin_computers`, `admin_whitelist`), `Control` (+ `commands`), `Watch` |
| `tls.rs` | certificate from files or self-signed (rcgen), SHA-256 pin |
| `net.rs` | one listener: optional TLS (ALPN `h2` + `http/1.1`), hyper-util auto (HTTP/2 for gRPC, HTTP/1.1 upgrade for WebSocket) |
| `retention.rs` | daily pruning |
| `updates.rs` | agent self-update: `newest_signed` (GitHub's releases list → the newest non-draft, non-prerelease version tag carrying a signature: `agent-update.txt.sig` for agents, `server-update.txt.sig` for the server), `fetch_latest` (`guardian_client::https::Fetcher`) |
| `self_update.rs` | the server's own update (Linux): the request, the database saved and restored around it, and the root helper `run_helper` (see "Updating the server") |
| `testing.rs` | feature `testing`: `TestServer`, `SimAgent` |
| `main.rs`, `service_windows.rs` | binary, clap options, Windows service |

## Database (`migrations/0001_init.sql` … `0006_agent_update.sql`)

`settings.agent_update` is the release every agent is asked to run (`''` = none); `computers.update_error` the
last update that failed there (`"3.0.1: …"`, `''` once it runs the version it was asked for).
`settings` also holds the works storage (`works_config`: the rclone remote with its secret, never returned by
the API; `works_path`, default `Guardian`).
Tables: `users`, `sessions`, `profiles`, `profile_apps`, `rooms` (with `power_off`: the room is kept off, sent
as `AgentState.power_off`; changing it bumps `state_version`), `user_rooms`, `settings` (single row:
`default_profile_id`, `retention_days`, `state_version`), `computers`, `consoles`, `enroll_codes`,
`commands` (payload = encoded `CommandEnvelope`), `command_targets` (status `pending`, `delivered`, `ok`,
`failed`, `no_user`, `unsupported`, `expired`), `audit_log`, `kill_log` (programs the agents closed:
`computer_id`, `seq`, `minute`, `name`, `user`, `count`; key `(computer_id, seq)`, deleted with the computer),
`local_whitelist` (one row per computer, deleted with it: `apps` as last reported (`NULL` = never),
`reported_at`, the console's change not applied yet `pending` + `pending_id`, and `error`; lists are names
joined by `\n`).
All times are Unix seconds.

IO rules: one writer connection, a 4-connection read-only pool, `journal_mode=WAL`, `synchronous=NORMAL`,
`busy_timeout=5000`, `auto_vacuum=INCREMENTAL`, `foreign_keys=ON`. `last_seen` is written on connect, on
disconnect and at most every 5 minutes; "online" comes from the hub. Final command statuses are never
overwritten.

First start seeds "Free" (`free`), "Lesson" (`blacklist`) and "Exam" (`whitelist`); the school default
is "Lesson". They are ordinary profiles: rename them as you like (servers seeded before 3.0.6 keep the
Romanian "Liber", "Lecție", "Examen" until renamed). With no user yet, a one-time **bootstrap code** is generated and logged.

## Accounts and roles

- `Auth.Init` (bootstrap code, once), `Login`, `Logout`, `ChangePassword` (ends other sessions), `WhoAmI`,
  `EnrollConsole`. Login errors never reveal which part was wrong; unknown logins still cost one argon2.
- Sessions: 32 random bytes (base64url), stored as SHA-256, valid 7 days. The caller and their rooms are
  re-read from the database on every call.
- Rate limit: `Init`, `Login`, `EnrollConsole` and agent enrollment are refused for an IP after **10
  failed attempts** in the last minute; successful attempts do not count, so a room enrolling behind one
  NAT/proxy address, or every teacher logging in, is never blocked.

| RPC | Who |
|---|---|
| `Admin.*` | admin |
| `Control.SetRoomProfile`, `Control.SetRoomPower`, `Control.SendCommand` | admin, or a teacher for their rooms (every target must be in them) |
| `Control.GetCommand` | admin, or the teacher who sent it |
| `Control.ListKills` | admin; a teacher for computers now in their rooms (the rows follow the computer's current room) |
| `Watch.Watch` | any user; teachers see only their rooms, admins also see computers without a room |

Validation: logins `[a-z0-9._-]` 3–32; passwords ≥ 8; room/profile names 1–64, unique; app names
`[A-Za-z0-9 ._-]` 3–64, lowercased; a profile in use (room, exception, school default) cannot be deleted;
the last active admin cannot be demoted or disabled.

## Enrollment codes

8 characters from `ABCDEFGHJKMNPQRSTVWXYZ23456789`, compared ignoring case, spaces and `-`. Agent code
without a room: 1 use, 15 min. Room code: 1–500 uses (required), TTL 60 s–7 days (default 24 h). Console
code: 1 use, 15 min. Consumption is one atomic `UPDATE … RETURNING`. Unknown, used and expired codes all
answer `invalid or expired enrollment code`.

## Agent WebSocket protocol (`/agent/ws`)

Every binary message is one protobuf frame (`AgentFrame` / `ServerFrame`), at most 1 MiB.

1. The handshake must finish within 10 s.
2. `Enroll{code, public_key, info}`: rate limited; the key must be valid and new and the code valid
   (otherwise `ServerError{invalid_code}`); the computer is created in the code's room; reply
   `Enrolled{computer_id}`, then continue at step 3.
3. `Hello{computer_id, protocol_version, capabilities, info}`: version ≠ 1 → `protocol`; unknown id →
   `unauthorized`; otherwise `Challenge{nonce: 32 bytes}`.
4. `ChallengeResponse{signature}` over `"guardian/v1/agent-auth" ‖ nonce ‖ computer_id (u64 LE)`, verified
   strictly; failure → `unauthorized`.
5. The connection replaces any previous one for that id (the old socket is closed; the computer never
   appears offline). The server sends `Welcome{state, pending, consoles, users, works_storage}` first; `pending` holds
   unexpired commands not yet finished for this computer that its capabilities support — `pending` ones
   and also `delivered` ones (the previous connection may have died before reading them), so **agents
   must dedupe commands by id**. Unsupported pending ones become `unsupported`.
   `State.version` is read before the state's data, so an agent that applies only a strictly newer
   version always converges on the latest policy.
6. Loop: ping every 20 s, dropped after 60 s without traffic. `State` (on any policy change, with a
   higher `version`), `TrustUpdate` (consoles + authorized users: active admins and the room's teachers),
   `Command` are pushed; the agent sends `CommandResult` (`ok`, `failed`, `no_user`, `unsupported` only,
   and only for commands targeting it).
7. Revocation: `ServerError{revoked}`, the socket closes, the key is no longer accepted.
8. `LocalAudit{entries}` (after local fallback mode): at most 1000 entries per frame go to `audit_log` with
   `source = 'local'`, the action's own time, `target = computer:<id>`, texts cut to 200 characters; the server
   answers `LocalAuditAck{up_to_seq}` once they are queued for writing. A lost ack makes the agent send them
   again (possible duplicate rows).

9. `KillReport{entries}`: programs the agent closed (`KillEntry{seq, minute_unix, name, user, count}`). At most
   1000 entries per frame; names and users trimmed and cut to 200 characters; the minute rounded down to a
   multiple of 60; entries with seq 0 or above `i64::MAX`, an empty name or count 0 are skipped. Rows go to
   `kill_log` (one per `(computer_id, seq)`; a resend replaces the count, so resends never double anything);
   the server answers `KillReportAck{up_to_seq}` (the highest seq in the frame, skipped ones included) only
   after the rows are written. Rows of a computer revoked meanwhile are dropped.

10. `LocalWhitelist{apps, applied_id, error}`: the agent's `whitelist.txt` (after Welcome, when the file changes,
   and as the answer to `SetLocalWhitelist`). Bad names are skipped, at most 2000 kept, stored as
   `local_whitelist.apps`. When `applied_id` is the waiting change's id, the change is over (`pending` cleared,
   `error` stored). `SetLocalWhitelist` (Admin RPC) stores the change with a new UUID and audits it
   (`SetLocalWhitelist`, `computer:<id>`); the frame `SetLocalWhitelist{id, apps}` is queued at once if the
   agent is online with the `local.whitelist` capability, and again after every Welcome while it waits.

11. `WorksStorage{config, folder}` (`AppState::works_storage_for` / `push_works_storage`): to agents with
   `files.collect`, inside every `Welcome` (`works_storage`, so the `pending` commands find it), to all of them on `SetWorksStorage`, and to one computer when it is renamed. `folder` =
   `guardian_core::works::computer_folder(works_path, name or hostname)`; `config` empty = not set up.

12. Agent self-update (`agent.update` capability): `Welcome.agent_update` and, on `SetAgentUpdate`,
   `AgentUpdate{version}` to every connected agent with the capability (`AppState::agent_update_for` /
   `push_agent_update_all`). The agent answers `UpdateStatus{version, error}` (stored in
   `computers.update_error`, `ComputerChanged` emitted). GitHub is asked every 6 h (first a minute after start;
   `ServerConfig::update_check_url` = `updates::RELEASES_URL`, `None` in `TestServer`, `update_check_interval`)
   and on `CheckAgentUpdate`; the answer is kept in memory (`AppState::updates`: latest, checked_at, error). The
   server never downloads the binaries: each agent fetches and verifies them itself.

`AgentState.exception_profile_id` tells the agent it has its own profile (a local room switch must not
override it), and `Computer.public_key` (Admin and `Watch`) gives consoles the agents' keys for the local
channel. See [`local-fallback.md`](local-fallback.md).

The list of peer computers in `Welcome` (spec §9.4) is not sent: nothing consumes it before stage 3.

## Commands

`SendCommand` targets a room or a list of computer ids. Arguments are validated (message title ≤ 100, text
1–2000; program path 1–1024, ≤ 32 args; site URL `http(s)://` ≤ 2048; countdown 0–3600). TTL default
600 s, max 86400 s. Per target: online with the feature → sent (`delivered`); online without it →
`unsupported`; offline → `pending` (re-checked right after the rows are written, in case the agent
connected meanwhile). Every 10 s unfinished targets of expired commands become `expired`; an
agent that comes back later does not get them. `collect_works` needs the works storage set up
(`FAILED_PRECONDITION` otherwise).

## Watch

First event: `Snapshot` (visible rooms, their computers with `online` and effective profile, all
profiles); then `Computer`, `Room`, `ComputerResultEvent`, `computer_removed`, `room_removed`, filtered to
what the user may see. When the user's rooms or role change, the stream re-reads them and sends a new
`Snapshot`; a disabled user or expired session ends the stream with `UNAUTHENTICATED`. If the stream falls
behind the event bus it gets a fresh `Snapshot`.

## Network and TLS

One port (default **8443**) for gRPC and WebSocket. `TlsMode::Files` (PEM), `SelfSigned` (generated once
in `data_dir/tls/`, key `0600`, valid 10 years, for `localhost`, `127.0.0.1` and the hostname) or
`InsecurePlaintext` (tests / behind a TLS proxy only). The pin is the lowercase SHA-256 hex of the served
certificate. `guardian-client` accepts either the system roots or exactly the pinned certificate (names
and chain ignored, handshake signature still checked).

## Binary

```
guardian-server [--data-dir DIR] [--listen ADDR] [--tls-cert PEM --tls-key PEM]
                [--insecure-plaintext] [--log FILTER]
guardian-server service install|uninstall|run        # Windows only
guardian-server self-update                          # Linux, hidden: the root helper, started by systemd
```

Environment: `GUARDIAN_DATA_DIR`, `GUARDIAN_LISTEN`, `GUARDIAN_TLS_CERT`, `GUARDIAN_TLS_KEY`,
`GUARDIAN_INSECURE_PLAINTEXT=1`, `GUARDIAN_LOG`. Defaults: data dir `/var/lib/guardian` (Linux) or
`%ProgramData%\Guardian Server` (Windows), listen `0.0.0.0:8443`, self-signed TLS. Logs (stderr) always
contain `listening on <addr>`, `certificate sha256: <hex>` and, until the first admin exists,
`bootstrap code: <code>`. SIGINT/SIGTERM or a service stop shut it down cleanly.

- Linux: `packaging/server-linux/guardian-server.service` (user `guardian`, `StateDirectory=guardian`,
  `NoNewPrivileges`, `ProtectSystem=strict`, `ProtectHome`, `PrivateTmp`, `CAP_NET_BIND_SERVICE`) and
  `install.sh` (idempotent; prints the pin and bootstrap code from the journal).
- One command from GitHub (`packaging/online/install-server.{sh,ps1}.in`, release assets `install-server.sh` /
  `install-server.ps1` with the packages `guardian-server-linux.tar.gz` / `guardian-server-windows.zip`; see
  `specs/setup.md`, "Installing from GitHub"): Linux `curl -fsSL …/releases/latest/download/install-server.sh |
  sudo sh` runs `install.sh`; Windows copies `guardian-server.exe` and `guardian-cli.exe` to
  `C:\Program Files\Guardian Server` and runs `service install`, or, when `GuardianServer` exists, stops it,
  replaces the exe it runs (wherever that is) and starts it again; then prints the new log lines with the pin
  and the bootstrap code. Running either again upgrades and keeps the data (same pin).
- Windows: `service install` gives the data directory a protected ACL (SYSTEM + Administrators only),
  registers `GuardianServer` (automatic start, LocalSystem) with the current options and adds the
  firewall rule `Guardian Server` for the port; `uninstall` removes service and rule. As a service the
  log goes to `<data dir>\guardian-server.log` (pin and bootstrap code are there); the service reports
  Running only once the port is bound, and stops with a non-zero exit code if start-up fails. Install
  from an admin-only folder such as `Program Files`: the service runs that exe as LocalSystem.

## Retention

Daily (first run one minute after start): finished commands, audit entries and `kill_log` rows older than
`retention_days` (default 90), expired or used-up codes, expired sessions; then `PRAGMA
incremental_vacuum`. Commands with a `pending`/`delivered` target are kept.

## Safety properties

- Fail-secure defaults: the school default is "Lesson", never "Free"; a revoked agent keeps its last state.
- Every authorization check runs on the server, on every call, from the database.
- Constant-time comparison for the bootstrap code; tokens are compared by SHA-256 lookup.
- Message limits: 1 MiB WebSocket, 4 MiB gRPC.

## Updating the server

`Admin.UpdateServer{version}` (phone app, console, `guardian-cli settings server-update --install`) works on Linux
servers installed by `install.sh`, with the default data directory (`ServerConfig::update_state_dir`, set when
`guardian-server-update.path` and `/var/lib/guardian-update` exist). Elsewhere (`ServerUpdateInfo.supported` =
false: Windows, embedded, older servers) the install command is run again.

The server runs as `guardian` and cannot write `/usr/local/bin`, so there are two sides:

| Side | Directory | Files |
|---|---|---|
| the server (`guardian`) | `/var/lib/guardian/update/` | `request` (`<id> <version>`), `ready` (`<version> <pid>`, written once it listens), `before-<id>.db` (the database before the last update) |
| the helper (root) | `/var/lib/guardian-update/` | `status` (id, state, from, to, at, error), read by the server |

1. `request`: a newer version only, one update at a time. `guardian-server-update.path` sees the file and starts
   `guardian-server-update.service` = `guardian-server self-update` as root. A request not taken within 60 s is
   shown as failed.
2. The helper takes only the version number from the request (regular file, newer than itself, each id once),
   downloads `server-update.txt` + `.sig` of that release, checks the signature with `RELEASE_PUBLIC_KEY`, then
   `guardian-server` and `guardian-cli` (size, SHA-256). Any problem → `failed`, nothing replaced.
3. It keeps the old programs as `.old` (hard links), writes `starting`, renames the new ones over them and
   restarts `guardian-server`.
4. The new version saves the database before opening it (`before_open`), migrates, listens and writes `ready`.
   When `ready` names the new version and the service's main process for 10 s → `done`, `.old` removed.
5. Not ready within 180 s, or a fourth process → the old programs return, `rolled_back` is written and the service
   restarted; the old version puts the saved database back (the other one stays as `guardian.db.failed`).
6. The service also runs at boot: an update cut short by a power loss is finished or undone the same way.

The helper never writes in the server's directory and treats everything there as untrusted: a hijacked server can
at most ask for a genuine newer release. `server-update.txt` is a file of its own with its own first line
(`guardian-server-update 1`), because agents refuse a manifest naming files they do not know. An update replaces
the two programs only; a change to the systemd units needs the install command. Tests: `tests/self_update.rs`
(a local "GitHub" and a fake service).
