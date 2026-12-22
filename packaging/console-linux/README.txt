Guardian 3.0 console for Linux
==============================

guardian-console is the teacher's window (64-bit x86, X11 or Wayland, OpenGL).
It runs without root; only installing it needs sudo.

Install (adds "Guardian Console" to the applications menu):
    sudo ./install.sh
or run it from this folder without installing:
    ./guardian-console

- "Connect to a server": the address of your Guardian server and, for a
  self-signed certificate, its SHA-256 (from the server's log).
- "Run the server on this computer": the console starts the server itself while
  it is open (TCP port 8443 must be open in this computer's firewall).

Rooms, profiles, computers and users are managed from the console. "Connection
info..." gives the command that installs the agent on a student computer.
When the server cannot be reached, "Local fallback..." lets teachers switch a
room's profile directly over the school network.

Settings: ~/.config/guardian/console.toml. Remove: sudo ./install.sh --uninstall
