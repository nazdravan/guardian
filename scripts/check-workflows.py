"""Checks the GitHub workflows: they load, the release has its four jobs in
order (the Android app signed with the release keystore), and nothing still
builds 2.x (Go, the Go tools).

    python3 -I scripts/check-workflows.py
"""

import pathlib
import re
import sys

try:
    import yaml
except ImportError:  # pragma: no cover - CI has PyYAML
    print("PyYAML is needed: pip install pyyaml")
    sys.exit(2)

ROOT = pathlib.Path(__file__).resolve().parent.parent
WF = ROOT / ".github" / "workflows"
FORBIDDEN = [r"setup-go", r"go-version", r"(?<![A-Za-z-])go (vet|test|build|run)\b",
             r"whitelist-gui", r"server-gui", r"-v3/"]

errors = []
loaded = {}
for f in sorted(WF.glob("*.yml")):
    text = f.read_text(encoding="utf-8")
    try:
        loaded[f.name] = yaml.safe_load(text)
    except yaml.YAMLError as e:
        errors.append(f"{f.name}: {e}")
        continue
    for word in FORBIDDEN:
        if re.search(word, text):
            errors.append(f"{f.name}: still mentions {word!r}")

rel = loaded.get("release.yml") or {}
jobs = rel.get("jobs") or {}
for j in ("linux", "windows", "android", "package"):
    if j not in jobs:
        errors.append(f"release.yml: no job {j!r}")
needs = (jobs.get("package") or {}).get("needs") or []
if isinstance(needs, str):
    needs = [needs]
for j in ("linux", "windows", "android"):
    if j not in needs:
        errors.append(f"release.yml: package does not need {j!r}")
on = rel.get("on", rel.get(True)) or {}
branches = ((on.get("push") or {}).get("branches")) if isinstance(on, dict) else None
if branches != ["main"]:
    errors.append(f"release.yml: must run on push to main only, has {branches!r}")
steps = " ".join(str(s) for s in (jobs.get("package") or {}).get("steps") or [])
if "scripts/package.sh" not in steps:
    errors.append("release.yml: package does not run scripts/package.sh")
android = " ".join(str(s) for s in (jobs.get("android") or {}).get("steps") or [])
for need in ("flutter test", "flutter analyze", "build.sh", "ANDROID_KEYSTORE_BASE64",
             "refusing to publish a debug-signed APK"):
    if need not in android:
        errors.append(f"release.yml: the android job never mentions {need!r}")
if "guardian.apk" not in steps:
    errors.append("release.yml: the release does not publish guardian.apk")
mobile = " ".join(str(s) for s in ((loaded.get("mobile.yml") or {}).get("jobs") or {}).get("flutter", {}).get("steps") or [])
for need in ("flutter analyze", "flutter test", "gen-l10n"):
    if need not in mobile:
        errors.append(f"mobile.yml: never runs {need!r}")
win = " ".join(str(s) for s in (jobs.get("windows") or {}).get("steps") or [])
for need in ("guardian-setup", "i686-pc-windows-msvc", "x86_64-pc-windows-msvc", "WINDOWS_CERT_PFX_BASE64"):
    if need not in win:
        errors.append(f"release.yml: the windows job never mentions {need!r}")
rust = " ".join(str(s) for s in ((loaded.get("rust.yml") or {}).get("jobs") or {}).get("windows", {}).get("steps") or [])
if "guardian-setup" not in rust:
    errors.append("rust.yml: the windows job does not test or build guardian-setup")

linux_runner = (jobs.get("linux") or {}).get("runs-on")
if linux_runner != "ubuntu-22.04":
    errors.append(f"release.yml: build Linux binaries on ubuntu-22.04 (older glibc), not {linux_runner!r}")
cargo_cfg = (ROOT / ".cargo" / "config.toml").read_text(encoding="utf-8")
sections = {}
current = None
for line in cargo_cfg.splitlines():
    if line.startswith("["):
        current = line.strip()
        sections[current] = ""
    elif current:
        sections[current] += line + "\n"
for target in ("x86_64-pc-windows-msvc", "i686-pc-windows-msvc"):
    if "crt-static" not in sections.get(f"[target.{target}]", ""):
        errors.append(f".cargo/config.toml: {target} must link the C runtime statically (+crt-static)")

for e in errors:
    print("FAIL:", e)
if errors:
    sys.exit(1)
print("workflows: ok")
