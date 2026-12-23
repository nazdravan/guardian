# Guardian 3.0 for Android (`mobile/`, Flutter)

The 2.x app (REST to the Go server: one global blacklist/whitelist, a power switch, lock per computer) was
rewritten for the 3.0 server. It talks the same gRPC API as the console and the CLI ([`api.md`](api.md)) and
shows what the console shows a teacher or an administrator, on a phone. The UI is in five languages (see
[Languages](#languages)); the console stays in English.
Each release carries it as `guardian.apk` next to the zip (not inside it: `scripts/test-package.sh` still refuses
an `.apk` in the archive), built by the `android` job of `.github/workflows/release.yml`: Flutter 3.41.x, Java 17,
`flutter analyze`, `flutter test`, then `build.sh` signed with the release keystore from the secrets
`ANDROID_KEYSTORE_BASE64` / `_PASSWORD`, `ANDROID_KEY_ALIAS`, `ANDROID_KEY_PASSWORD`; without them a release is
refused (a debug-signed APK cannot be updated by the next one). `.github/workflows/mobile.yml` runs `flutter
analyze`, `flutter test` and checks that `lib/l10n/gen/` matches the `.arb` files on every push touching
`mobile/`. Local builds (`mobile/build.sh` without the keystore variables) are debug-signed: uninstall one before
installing a release APK.

Android application ID (and Kotlin namespace) `io.github.nazdravan.guardian`, label "Guardian"; the Dart package is
`guardian_mobile`. A different ID is a different app on the phone, so it does not change.

## Layers (`mobile/lib`)

| Path | What |
|---|---|
| `gen/guardian/v1/` | `api.proto` + `common.proto` compiled with `protoc-gen-dart` (`tool/gen-proto.sh`; generated, not edited, excluded from `flutter analyze`) |
| `api/tls.dart` | `PinnedCredentials`: TLS that trusts **only** the certificate whose SHA-256 (of the DER) is the pin, whatever its chain or name, like `guardian-client`'s `PinVerifier`; `probeCertificate` reads the server's certificate before it is trusted |
| `api/client.dart` | `GuardianApi`: one `ClientChannel` and the `Auth`, `Admin`, `Control`, `Watch` stubs; the token goes into `authorization: Bearer …` through an interceptor; `describeError` turns gRPC codes into words (a pin mismatch is named) |
| `logic/rules.dart` | pure rules mirrored from `guardian-core` / `guardian-console`: program names (`[A-Za-z0-9 ._-]`, 3–64, lowercased), `allowPlan` / `profilePlan` (the console's `kills::allow_plan` / `profile_plan`), `ServerAddress` (port 8443 when missing, `http://` refused), pins, the enrollment commands (`connect_info.rs`), login and password rules |
| `logic/time.dart` | `Period` (last hour, today, last 7 days, everything kept) and local times ("14:05", "Wed 16 Dec 14:05", …; day and month names from `intl` in the language on screen) |
| `l10n/` | the texts: `app_<lang>.arb` (`en` is the template), `gen/` written from them by `flutter gen-l10n` (`l10n.yaml`; committed, formatted), `l10n.dart` (the language list, `context.l`, `currentL10n`, `l10nFor`) |
| `state/session.dart` | `Session`: server, pin, token, user and the chosen language in `SharedPreferencesAsync` (app-private storage); `Init`, `Login`, `Logout`, `ChangePassword`, `WhoAmI`; every call goes through `call`, and `UNAUTHENTICATED` sends the user back to sign-in with the reason |
| `state/fleet.dart` | `Fleet`: rooms, computers and profiles from `Watch.Watch` (snapshot, then changes); reconnects with backoff 1 s → 30 s keeping the last state, and at once when the app comes back to the front; admins reload profiles with `Admin.ListProfiles` (`Watch` does not stream profile edits) |
| `ui/` | theme (Material 3, green seed, light/dark from the system), shared widgets, the program-list editor, the language picker (`language.dart`) |
| `screens/` | the screens below |

## Connecting

1. **Server address** (`192.168.1.10`, `server:8443`, `https://…`) and an optional **certificate SHA-256**.
2. The app opens a TLS connection and reads the certificate: with a pin typed, it must match; a certificate
   trusted by the phone's authorities is used without a pin; otherwise **Trust this server?** shows the
   fingerprint in groups of four, to compare with "Certificate SHA-256" in the console. Trusting saves it as the
   pin; from then on any other certificate is refused and the error says the fingerprint changed.
3. **Sign in** (login, password), or on a brand-new server **Create the administrator** with the bootstrap code
   from the server log (`Auth.Init`).

The session (7 days on the server) is kept until sign-out. With a saved session the app opens at once with the
last known user and reconnects in the background; the banner above the tab bar says "Reconnecting… (attempt N).
Showing the last state." with **Retry**.

## Screens

Tabs: **Rooms** · **Stopped** · **Computers** (admins) · **More**.

- **Rooms:** a card per room: "n of m online" with a bar, the active profile (icon and colour by mode) and
  **Switch** (a sheet of profiles with their mode and program count). A free profile asks "All N computers in
  <room> will run any program. Continue?" (No is the safe answer). Admins also see "Not in a room", **New room**
  and **Add computers**. A room opens its page: profile, **Stopped programs**, **Add computers** (admins),
  rename/delete (admins), **Shut down all** (admins and the room's teachers; shown when the room has computers),
  computers online first.
- **Shut down all:** "Shut down <room>?" with how many online computers power off **now** (unsaved work is lost;
  there is no countdown: Linux desktops show no warning) and how many offline ones are skipped, and **Keep them
  off** (unchecked). **Shut down** (red; off when none is online and Keep is unchecked) first sends
  `SetRoomPower{room_id, power_off: true}` when Keep is checked, then `SendCommand{room_id, shutdown{0},
  ttl_seconds: 30}`: a computer offline now shuts down only if it connects within 30 s. Then "Shutting down
  <room>" re-reads `GetCommand` every second (at most 20 s, until no computer is "Sent…") and lists each
  computer: Shutting down / Sent… / Offline, skipped / Agent too old: update it / Failed: <reason>
  (`shutdownResult`), with "n of m shutting down."
- **Open link** (room page, rooms with computers): a dialog asks for the **Link** (`normalizeUrl`, the same rules
  as `guardian_core::site`: `https://` added when missing, `file://`/`javascript:`/spaces refused under the
  field), then `SendCommand{room_id, site_open, ttl_seconds: 60}`; "Link on <room>" re-reads `GetCommand` every
  0.7 s for up to 15 s with "Opened on n of m." and each computer: Opened / Opening… / Offline, skipped / Nobody
  signed in / Agent too old: update it / Failed: <reason> (`openLinkResult`).
- **Collect works** (room page, rooms with computers): `SendCommand{room_id, collect_works, ttl_seconds: 3600}`;
  an unset storage shows the server's error. "Works of <room>" re-reads `GetCommand` every 2 s while open (until
  no computer is "Uploading…", at most an hour) with a progress bar, "n of m uploaded (N files)." and each
  computer: "12 files uploaded" / "Nothing new to upload" / Uploading… / Offline, skipped / Nobody signed in /
  Agent too old: update it / Failed: <reason> (`collectResult`). The storage itself is set in the console.
- **Kept off** (`Room.power_off`): the room card shows a "Kept off" chip and the room page a red banner "Kept off:
  a computer started here shuts down as soon as it reaches the server." with **Let them start**
  (`SetRoomPower{power_off: false}`). The state lives only on the server: a computer without the server runs.
- **Computer:** status, effective profile, **Stopped programs**; admins: **Local whitelist**, room and exception
  profile (sheets), rename, revoke (confirmed). Details: hostname, OS, agent version, addresses, last seen, id.
- **Stopped** (`Control.ListKills`, at most 2000 rows): filter chips room / computer / period (today by
  default), grouped by day, newest first, `×count` when a program was started more than once in a minute;
  pull to refresh and every 30 s while shown and the app is in front. Tapping a row: **Only <computer>**; for
  admins **Allow on <computer>** (reads the whitelist, `allowPlan`, `SetLocalWhitelist`; a computer that never
  reported its list gets an error, not a blind overwrite) and **Allow in profile <profile>** when its profile
  allows only listed programs (re-read with `ListProfiles` so an edit made meanwhile is kept); for a blocked or
  free profile the sheet explains why allowing does not apply.
- **Local whitelist** (admins): what the computer reported and when, the program list (add several at once,
  remove, search), **Undo changes** / **Save**, "waiting for the computer…" / "offline; it applies when it
  connects" / "agent too old" and the computer's last error; re-read every 3 s while a change waits, else 30 s.
  Leaving with unsaved changes asks first.
- **Computers** (admins): search by name or address, online only, by room.
- **More:** the account; admins: **Profiles** (mode in words, programs, where each is used; create, edit,
  delete), **Users** (create; role, a teacher's rooms, enable/disable, reset password), **Add computers** (a
  room code — 50 uses, 1 day — or one computer — 15 min — and the commands with Copy, with the pin: first the
  online ones, which download the agent from GitHub (`windowsOnlineCommand`, `linuxOnlineCommand`, the same
  text as the console's, see [setup.md](setup.md#installing-from-github)), then, folded under
  "Without internet", the ones for the unpacked release archive), **Consoles** (console codes for local fallback mode, revoke), **Server settings** (school default
  profile, days of history; the **Server** card: its version, the newest one, **Update the server to X** after a question, then the
  progress asked for every 3 s through the restart, or the install command to copy for a server that cannot update
  itself; the **Agent updates** card: agents per version, the newest signed release on
  GitHub, **Update all agents to X** / **Check now** / **Stop updating**, each computer's update error); **Change password**, **Sign out**; **Connection** (everyone): the server address and
  the certificate SHA-256, each with a copy button (the fingerprint is copied without spaces), **Change server**;
  the app version.

## Languages

English, Română, Русский, Español, Deutsch. The app follows the phone's language; a phone in another language
gets English. **More → App → Language** (and the translate button in the corner of the sign-in screens, where
More is out of reach) chooses one of the five or "Phone language"; the choice is kept on the phone
(`language` in the preferences) and applied at once, without a restart.

- Texts are ICU messages in `lib/l10n/app_<lang>.arb`; plurals use each language's forms (Romanian `one` /
  `few` / `other` — "20 de fișiere"; Russian `one` / `few` / `many` — "1 программа", "3 программы",
  "5 программ"). Dart's plural rules give `=1` and `one` the same slot: a language with a `one` form uses only
  `one`.
- Screens take their texts from `context.l`, so they rebuild when the language changes; the pure functions in
  `logic/` get an `AppLocalizations` argument. Messages made outside a widget when something happens (an error
  from `describeError`, `Fleet`'s fallback names) use `currentL10n`, which the app sets before the screens
  rebuild.
- What comes from elsewhere stays as written: names of rooms, profiles, computers and programs, the server's
  explanations of a refused request, an agent's failure reason. The agent's collect summary ("12 files
  uploaded", "nothing new to upload") is recognised and shown in the language on screen.
- Adding a text: put it in `app_en.arb` and in the four others (a test fails when a language misses a key or
  a placeholder), then `flutter gen-l10n` (`flutter pub get` / `flutter build` also run it).

## Not on the phone

- Local fallback mode (Noise IK to the agents while the server is down) stays in the console.
- The other one-shot commands (message, restart, program, site) and shutting down a single computer: no button
  yet (agents answer `unsupported` to all but `shutdown`).

## Tests (`cd mobile && flutter test`)

- `rules_test.dart` — names, allow plans, addresses, pins, commands, times; every language has every text
  with the same placeholders; Romanian and Russian plurals, Romanian dates.
- `ui_test.dart` — every screen with `fake_api.dart` (the four services answering from memory): the server form
  giving way to sign-in and back (ConnectScreen listens to the session itself: `home` builds the same const
  widget for both phases), sign-in errors,
  switching a room to a free profile (confirmation), stopped programs for a teacher (no Allow) and an admin
  (Allow on a computer), the whitelist editor and its save, a teacher shutting a room down (cancel, keep off,
  each computer's answer, let them start), opening a link on a room, collecting a room's works, computers, profiles, users, enrollment commands,
  choosing the language (More → Română, kept in the preferences, back to the phone's; the sign-in screen's
  button).
  `GUARDIAN_SCREENSHOTS=<dir>` also saves each screen as a PNG.
- `live_server_test.dart` — against a real `guardian-server` (skipped without `GUARDIAN_TEST_SERVER=host:port`;
  `GUARDIAN_TEST_CODE` = the bootstrap code on a fresh data dir): certificate probe, a wrong pin refused and
  named, `Init`/`Login`, `Watch` snapshot and a room change, `SetRoomProfile`, `UpdateProfile`, `ListKills`,
  `GetLocalWhitelist` (`NOT_FOUND`), `CreateEnrollCode`, `Logout`.

`flutter analyze` must report no issues. After a `.proto` change run `tool/gen-proto.sh` (needs `protoc` and
`protoc-gen-dart`).
