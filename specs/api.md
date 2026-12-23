# Guardian 3.0 API reference

The server speaks **gRPC** (tonic, HTTP/2, TLS) to consoles, the CLI and scripts, and a **WebSocket** protocol
(`/agent/ws`, protobuf frames) to agents, both on one port (default **8443**). The contract is the `.proto` files
in [`proto/guardian/v1/`](../proto/guardian/v1/); field numbers never change. gRPC reflection is on, so
`grpcurl -insecure` (or with the pinned certificate) lists every service. Behaviour, validation and limits are in
[`server.md`](server.md); the agent side is in [`agent.md`](agent.md).

Authentication: `authorization: Bearer <session token>` metadata, from `Auth.Login` or `Auth.Init`. Sessions last
7 days. Errors are gRPC status codes: `UNAUTHENTICATED` (no or expired session), `PERMISSION_DENIED` (role or
room), `INVALID_ARGUMENT` (validation, with the field in the message), `NOT_FOUND`, `ALREADY_EXISTS`,
`FAILED_PRECONDITION` (e.g. deleting a profile in use, demoting the last admin), `RESOURCE_EXHAUSTED` (rate limit).

## `Auth` (`api.proto`)

| RPC | Session | What |
|---|---|---|
| `Init(InitRequest{bootstrap_code, login, password})` → `LoginResponse` | no | the first administrator, once, with the code from the server log |
| `Login(LoginRequest{login, password})` → `LoginResponse{token, expires_at_unix, user}` | no | rate limited per IP after 10 failures a minute |
| `Logout(Empty)` | yes | ends this session |
| `ChangePassword(ChangePasswordRequest{old_password, new_password})` | yes | ends the user's other sessions |
| `WhoAmI(Empty)` → `User{id, login, role, active, room_ids}` | yes | |
| `EnrollConsole(EnrollConsoleRequest{code, public_key, name})` → `{console_id}` | no | a console code; the key is ed25519, unique |

## `Admin` (administrators only)

| RPC | What |
|---|---|
| `ListUsers`, `CreateUser{login, password, role}`, `UpdateUser{id, role?, active?, new_password?}`, `SetUserRooms{user_id, room_ids}` | accounts; teachers are given rooms |
| `ListRooms`, `CreateRoom{name}`, `RenameRoom{id, name}`, `DeleteRoom{id}` | rooms (a deleted room's computers keep running, without a room) |
| `ListProfiles`, `CreateProfile(Profile)`, `UpdateProfile(Profile)`, `DeleteProfile{id}` | profiles: name, mode (`MODE_FREE`, `MODE_BLACKLIST`, `MODE_WHITELIST`), app names |
| `ListComputers`, `UpdateComputer{id, name?, room_id?, exception_profile_id?}`, `RevokeComputer{id}` | `0` removes a room or an exception; a revoked computer's key is refused |
| `CreateEnrollCode{kind, room_id, max_uses, ttl_seconds}` → `EnrollCode` | `ENROLL_AGENT` (one computer, or a room code) or `ENROLL_CONSOLE` |
| `ListConsoles`, `RevokeConsole{id}` | consoles enrolled for local fallback mode |
| `GetSettings`, `UpdateSettings(Settings{default_profile_id, retention_days})` | school default profile, audit/command retention |
| `GetAgentUpdate()`, `CheckAgentUpdate()` (asks GitHub now), `SetAgentUpdate{version}` → `AgentUpdateInfo{latest, checked_at_unix, check_error, target, server}` | admin | agent self-update: `latest` = the newest GitHub release with signed agent files, `target` = the version every agent is asked to install now (`MAJOR.MINOR.PATCH`, else `INVALID_ARGUMENT`; empty = stop asking; audited `SetAgentUpdate`). Online agents get it at once, the others in their next Welcome. `Computer.update_error` shows a failure ("3.0.2: the release signature is not valid", "3.0.1: rolled back: …") |
| `UpdateServer{version}` → `AgentUpdateInfo` | admin | installs a newer signed release on the server itself (Linux; else `FAILED_PRECONDITION`, also while an update runs); it restarts. Progress in `AgentUpdateInfo.server` = `ServerUpdateInfo{version, supported, latest, state, target, error, at_unix}` (absent before 3.0.7), see [server.md](server.md#updating-the-server) |
| `GetWorksStorage()`, `SetWorksStorage{config, path, clear}` → `WorksStorageInfo{configured, remote_type, path}` | admin | where **Collect works** uploads: an rclone remote (`config`: `key = value` lines with `type`, e.g. `type = drive` + `token = {…}`; a `[name]` line and comments are dropped; ≤ 16 KiB; empty = keep the stored one) and a folder (`path`, plain, no `..`). The secret is never returned or audited. Every connected agent with `files.collect` gets `WorksStorage{config, folder: "<path>/<computer name>"}` at once and in each Welcome; a rename sends the new folder |
| `GetLocalWhitelist(ComputerIdRequest)`, `SetLocalWhitelist{computer_id, apps}` → `LocalWhitelistInfo` | a computer's local `whitelist.txt` (programs allowed there in whitelist mode, on top of the profile's list): `reported`, `apps`, `reported_at_unix` as the agent last reported it; `pending`, `pending_apps` for a change not applied yet; `error` (why the last change failed on the computer); `online`; `editable_now` (online with the `local.whitelist` capability). `Set` validates every name like profile apps (sorted, lowercased, duplicates dropped, at most 2000; a bad name → `INVALID_ARGUMENT`), replaces any change still waiting and sends it now or when the computer connects; unknown computer → `NOT_FOUND` |

## `Control`

| RPC | Who | What |
|---|---|---|
| `SetRoomProfile{room_id, profile_id}` → `Room` | admin, or a teacher of the room | the room's active profile; pushed to its agents at once |
| `SetRoomPower{room_id, power_off}` → `Room` | admin, or a teacher of the room | keeps the room's computers off (`Room.power_off`, `AgentState.power_off`): an agent powers off whenever it gets that state from the server; the agent never saves it, so without the server a computer runs. Audited `SetRoomPower`, `on`/`off` |
| `SendCommand{room_id \| computers, command, ttl_seconds}` → `{command_id}` | admin, or a teacher of every target | one-shot commands (`message`, `program_start`, `site_open`, `shutdown`, `restart`); agents run `shutdown` (`power.shutdown`), `site_open` (`site.open`: `url` must pass `guardian_core::site::check_url`, `http(s)://`, a host, ≤ 2048 characters, no spaces/quotes, else `INVALID_ARGUMENT`; opened by the worker in the signed-in user's default browser, `no_user` when nobody is signed in) and `collect_works` (`files.collect`; refused with `FAILED_PRECONDITION` while the works storage is not set up; give it a long `ttl_seconds`, e.g. 3600, as a target still uploading when it expires becomes `expired`); the other kinds answer `RESULT_UNSUPPORTED` until stage 4 |
| `GetCommand{command_id}` → `CommandStatus` | admin, or the sender | per-computer results |
| `ListKills{computer_id, room_id, since_unix, limit}` → `KillList{kills}` | admin; a teacher for computers now in their rooms | programs the agents closed: `Kill{computer_id, minute_unix, name, user, count}`, one row per computer, minute, program and user (`count` = starts closed: the agent counts kills of the same program and user less than 3 s apart once), newest first; `0` = any computer / room / time; limit default 500, max 5000. Another teacher's computer or room → `PERMISSION_DENIED`; an admin asking for an unknown computer → `NOT_FOUND` |

## `Watch`

`Watch(Empty)` → stream of `WatchEvent`: first a `Snapshot{rooms, computers, profiles}`, then `computer`
(online/offline/changed), `room`, `command_result`, `computer_removed`, `room_removed`. Teachers see only their
rooms; admins also see computers without a room. `Computer.public_key` is the agent's ed25519 key (for local
fallback mode). Profile edits are not streamed: reload them with `Admin.ListProfiles`.

## Agent WebSocket (`agent.proto`)

One protobuf frame per binary message (`AgentFrame` from the agent, `ServerFrame` from the server), at most 1 MiB:

1. `Enroll{code, public_key, info}` → `Enrolled{computer_id}` (first time only).
2. `Hello{computer_id, protocol_version: 1, capabilities, info}` → `Challenge{nonce}` →
   `ChallengeResponse{signature}` (ed25519 over `"guardian/v1/agent-auth" ‖ nonce ‖ computer_id`).
3. `Welcome{state, pending, consoles, users, works_storage}` (`works_storage` only for `files.collect`), then pushes: `State` (higher `version`), `TrustUpdate`, `Command`;
   the agent sends `CommandResult`, `KillReport{entries}` (closed programs, answered by `KillReportAck`),
   `LocalWhitelist{apps, applied_id, error}` (its `whitelist.txt` after Welcome, on every change and as the
   answer to `SetLocalWhitelist{id, apps}`, which the server sends only to agents with the `local.whitelist`
   capability) and, after local fallback mode, `LocalAudit` (answered by `LocalAuditAck`). The server also sends
   `WorksStorage{config, folder}`, only to agents with `files.collect` (when an admin changes it, when the
   computer is renamed; a new connection gets it inside Welcome, before the pending commands); the agent keeps it in memory only.
   Agents announcing `agent.update` get `AgentUpdate{version}` in `Welcome.agent_update` and on every
   `SetAgentUpdate`, and send `UpdateStatus{version, error}` (error empty = running the version asked for).
4. Errors: `ServerError{code}` with `invalid_code`, `unauthorized`, `protocol`, `rate_limited`, `revoked`.

The local channel between consoles and agents (`local.proto`: `LocalRequest`, `LocalReply`, discovery) is in
[`local-fallback.md`](local-fallback.md).

## CLI

`guardian-cli` wraps the gRPC API for scripts (`guardian-cli --help`): `init`, `login`, `logout`, `whoami`,
`passwd`, `user`, `room`, `profile`, `computer`, `code`, `console`, `send`, `command`, `kills`, `watch`,
`settings` (`settings works`, `settings works-set --config-file F|- --path P`, `settings works-clear`,
`settings agent-update [--check] [--set VERSION|latest] [--stop]`,
`settings server-update [--check] [--install VERSION|latest]`;
`send --room R collect-works`, which expires after an hour unless `--ttl` says otherwise). `guardian-cli kills [--computer ID] [--room R] [--hours 24] [--limit 500]` prints time (UTC),
computer, program, user and `×count`; `--hours 0` = everything kept. `guardian-cli computer whitelist ID
[--add NAME…] [--remove NAME…] [--set [NAME…]]` shows a computer's local whitelist and changes it (`--add` and
`--remove` start from the change still waiting, if any; `--set` with no names empties it).
Errors go to stderr with a non-zero exit code. When the reader of stdout goes away (`guardian-cli … | head`),
the CLI stops quietly with exit code 0 instead of panicking.
