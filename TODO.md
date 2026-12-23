# TODO

Ideas agreed on but not started. Move an item to `CHANGELOG.md` when it ships.

## Short install command from the school's own server

`curl -fsSL https://guardian.example.org:8443/i/CODE | sudo sh`: only the server address and the temporary code.

- `GET /i/<code>` on the existing port checks the code **without using it up** (rate limited like `Enroll`) and
  answers with a script that has the address and the code filled in; a Windows (PowerShell) variant too.
- The server also hands out the agent packages, so student computers do not need GitHub (a school network may
  block it); GitHub stays as the fallback.
- Needs a certificate `curl` trusts: a domain (a free DuckDNS name works) and Let's Encrypt through DNS
  validation (`acme.sh`, no port 80). Never `curl -k … | sudo sh`: anyone on the school network could run
  commands as root.
- A Let's Encrypt certificate changes every few months: agents, console and app must then check the domain, not
  a pin. The server reads the certificate only at start, so a renewal must restart it (or it learns to reload).
- Computers enrolled with the self-signed pin have to be enrolled again after the switch.

## Installing over an agent enrolled on another server

`install-agent.sh` keeps an existing enrollment even when the command names another server, and still ends
successfully. It should enroll on the new server and put the old enrollment back if that fails (the Windows setup
has `reenroll`); with the same server it only upgrades, as now.
