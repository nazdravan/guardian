# Guardian for Android

The Guardian 3.0 app for teachers and administrators: rooms and their profile, stopped programs (and allowing
them), each computer's local whitelist, and for administrators profiles, users, enrollment codes and server
settings. It talks gRPC over TLS to `guardian-server`, trusting the server's own certificate by its SHA-256
fingerprint.

Details: [`../specs/mobile.md`](../specs/mobile.md).

```sh
flutter analyze
flutter test
bash build.sh        # → ../dist/guardian.apk
tool/gen-proto.sh    # after a change in ../proto
```
