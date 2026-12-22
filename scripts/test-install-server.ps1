# Tests packaging/online/install-server.ps1.in on Windows (CI, as administrator):
# the script, filled in like scripts/package.sh does, downloads a local package
# (file:// instead of GitHub) holding the guardian-server.exe that cargo built,
# installs the GuardianServer service and shows the certificate SHA-256 and the
# bootstrap code; run again it upgrades and keeps the certificate; a damaged
# package is refused. The service is removed at the end.
#
#   cargo build -p guardian-server -p guardian-cli
#   powershell -NoProfile -ExecutionPolicy Bypass -File scripts/test-install-server.ps1
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$bin = Join-Path $root 'target\debug'
$t = Join-Path ([IO.Path]::GetTempPath()) ('guardian-server-test-' + [Guid]::NewGuid().ToString('N'))
$install = Join-Path $t 'Program Files\Guardian Server'
New-Item -ItemType Directory -Path "$t\pkg\server-windows" | Out-Null
foreach ($f in 'guardian-server.exe', 'guardian-cli.exe') { Copy-Item (Join-Path $bin $f) "$t\pkg\server-windows\" }
Copy-Item (Join-Path $root 'packaging\server-windows\README.txt') "$t\pkg\server-windows\"
Add-Type -AssemblyName System.IO.Compression.FileSystem
[IO.Compression.ZipFile]::CreateFromDirectory("$t\pkg", "$t\server.zip")

function Run-Installer([string]$sha) {
    $s = Get-Content -Raw (Join-Path $root 'packaging\online\install-server.ps1.in')
    $s = $s.Replace('@VERSION@', '0.0.0').Replace('@REPO@', 'x/y').Replace('@SHA256@', $sha)
    $s = $s.Replace('https://github.com/x/y/releases/download/$Version/guardian-server-windows.zip',
        ('file:///' + ("$t\server.zip" -replace '\\', '/')))
    Set-Content -Encoding Ascii -Path "$t\install-server.ps1" -Value $s
    # The way the printed command runs it: the script text as a script block.
    # Windows PowerShell turns a native program's redirected stderr into errors.
    $ErrorActionPreference = 'Continue'
    $out = & powershell -NoProfile -Command "& ([scriptblock]::Create((Get-Content -Raw '$t\install-server.ps1'))) -InstallDir '$install'" 2>&1 | Out-String
    Write-Host $out
    return @{ Code = $LASTEXITCODE; Out = $out }
}
function Pin([string]$out) {
    if ($out -match 'certificate sha256: ([0-9a-f]{64})') { return $Matches[1] }
    throw "no certificate sha256 in the installer's output"
}

$good = (Get-FileHash -Algorithm SHA256 "$t\server.zip").Hash.ToLower()
try {
    $r = Run-Installer $good
    if ($r.Code -ne 0) { throw "the first install returned $($r.Code)" }
    $pin = Pin $r.Out
    if ($r.Out -notmatch 'bootstrap code: ') { throw 'no bootstrap code in the output' }
    if ((Get-Service GuardianServer).Status -ne 'Running') { throw 'the service is not running' }
    if (-not (Test-Path "$install\guardian-cli.exe")) { throw 'guardian-cli.exe was not installed' }

    $r = Run-Installer $good
    if ($r.Code -ne 0) { throw "the upgrade returned $($r.Code)" }
    if ((Pin $r.Out) -ne $pin) { throw 'the upgrade changed the certificate' }
    if ((Get-Service GuardianServer).Status -ne 'Running') { throw 'the service is not running after the upgrade' }

    $r = Run-Installer ('0' * 64)
    if ($r.Code -ne 1) { throw "a damaged package was not refused (exit code $($r.Code))" }
    $left = Get-ChildItem ([IO.Path]::GetTempPath()) -Directory |
        Where-Object { $_.Name -match '^guardian-[0-9a-f]{32}$' }
    if ($left) { throw "the installer left $($left.FullName)" }
} finally {
    $ErrorActionPreference = 'Continue'
    & "$install\guardian-server.exe" service uninstall
    Remove-Item -Recurse -Force (Join-Path $env:ProgramData 'Guardian Server') -ErrorAction SilentlyContinue
    Remove-Item -Recurse -Force $t -ErrorAction SilentlyContinue
}
Write-Host 'install-server.ps1: ok'
