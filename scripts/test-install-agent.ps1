# Tests packaging/online/install-agent.ps1.in on Windows (CI): the script, filled
# in like scripts/package.sh does, downloads a local package (file:// instead of
# GitHub), checks its SHA-256, runs agent-windows\guardian-setup.exe with the
# install arguments and returns its exit code; a damaged package is refused.
# The fake guardian-setup.exe, compiled here, writes its arguments to args.txt
# and exits with 7.
#
#   powershell -NoProfile -ExecutionPolicy Bypass -File scripts/test-install-agent.ps1
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$t = Join-Path ([IO.Path]::GetTempPath()) ('guardian-online-test-' + [Guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Path "$t\pkg\agent-windows" | Out-Null
$argsFile = Join-Path $t 'args.txt'
Add-Type -OutputType ConsoleApplication -OutputAssembly "$t\pkg\agent-windows\guardian-setup.exe" -TypeDefinition @"
public static class FakeSetup {
    public static int Main(string[] a) {
        System.IO.File.WriteAllText(@"$argsFile", string.Join("|", a));
        return 7;
    }
}
"@
Add-Type -AssemblyName System.IO.Compression.FileSystem
[IO.Compression.ZipFile]::CreateFromDirectory("$t\pkg", "$t\agent.zip")

function Run-Installer([string]$sha) {
    $s = Get-Content -Raw (Join-Path $root 'packaging\online\install-agent.ps1.in')
    $s = $s.Replace('@VERSION@', '0.0.0').Replace('@REPO@', 'x/y').Replace('@SHA256@', $sha)
    $s = $s.Replace('https://github.com/x/y/releases/download/$Version/guardian-agent-windows.zip',
        ('file:///' + ("$t\agent.zip" -replace '\\', '/')))
    Set-Content -Encoding Ascii -Path "$t\install-agent.ps1" -Value $s
    # The way the printed command runs it: the script text as a script block.
    & powershell -NoProfile -Command "& ([scriptblock]::Create((Get-Content -Raw '$t\install-agent.ps1'))) -Server 'wss://s:8443' -Code 'C0DE' -CertSha256 'aa'" | Out-Host
    return $LASTEXITCODE
}

$good = (Get-FileHash -Algorithm SHA256 "$t\agent.zip").Hash.ToLower()
$rc = Run-Installer $good
if ($rc -ne 7) { throw "with a good package the installer returned $rc, not the setup's 7" }
$got = Get-Content -Raw $argsFile
if ($got -ne 'install|--server|wss://s:8443|--code|C0DE|--cert-sha256|aa') { throw "the setup got the arguments $got" }
Remove-Item $argsFile
$rc = Run-Installer ('0' * 64)
if ($rc -ne 1) { throw "a damaged package was not refused (exit code $rc)" }
if (Test-Path $argsFile) { throw 'the setup ran from a damaged package' }
$left = Get-ChildItem ([IO.Path]::GetTempPath()) -Directory |
    Where-Object { $_.Name -match '^guardian-[0-9a-f]{32}$' }
if ($left) { throw "the installer left $($left.FullName)" }
Remove-Item -Recurse -Force $t
Write-Host 'install-agent.ps1: ok'
