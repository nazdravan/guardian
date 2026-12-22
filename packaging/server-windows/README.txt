Guardian 3.0 server for Windows
===============================

guardian-server.exe is the Guardian server as a Windows service (64-bit).
Use it when the server should run all the time on a Windows machine. To run
the server only while the teacher's window is open, use guardian-console.exe
("Run the server on this computer") instead.

Install with one command (downloads the newest release; administrator prompt)
------------------------------------------------------------------------------
    powershell -NoProfile -Command "[Net.ServicePointManager]::SecurityProtocol='Tls12'; & ([scriptblock]::Create((New-Object Net.WebClient).DownloadString('https://github.com/nazdravan/guardian/releases/latest/download/install-server.ps1')))"

It installs or upgrades the service below and shows the certificate SHA-256
and the bootstrap code.

Install by hand (in an administrator prompt, from this folder)
--------------------------------------------------------------
    copy guardian-server.exe "C:\Program Files\Guardian Server\"
    "C:\Program Files\Guardian Server\guardian-server.exe" service install

The service is GuardianServer (automatic start). Its data, the database and a
self-signed certificate, is in C:\ProgramData\Guardian Server\ (SYSTEM and
Administrators only). Install the exe from a folder only administrators can
write, such as Program Files: the service runs it as LocalSystem.

service install adds the firewall rule "Guardian Server" for TCP port 8443.
To allow only the school network:
    netsh advfirewall firewall set rule name="Guardian Server" new remoteip=localsubnet

First administrator
-------------------
The service log shows the certificate SHA-256 and, until the first
administrator exists, a bootstrap code. Create the administrator with
    guardian-cli.exe init --server https://<THIS-COMPUTER>:8443 --cert-sha256 <sha256> --code <bootstrap code> --login admin
(the password is read from the prompt)
or from guardian-console.exe ("Connect to a server").

Remove: guardian-server.exe service uninstall
