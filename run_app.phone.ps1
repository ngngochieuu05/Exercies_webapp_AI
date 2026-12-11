param(
    [string]$DeviceId,
    [string]$HostIp,
    [int]$BackendPort
)

$ErrorActionPreference = 'Stop'
$runner = Join-Path $PSScriptRoot 'run_app.ps1'

# An explicit LAN address keeps the Wi-Fi mode available.
if ($HostIp) {
    & $runner -Target Phone @PSBoundParameters
    exit $LASTEXITCODE
}

$flutter = if (Test-Path 'C:\flutter\bin\flutter.bat') { 'C:\flutter\bin\flutter.bat' } else { 'flutter' }
if (-not $DeviceId) {
    $device = & $flutter devices --machine | ConvertFrom-Json |
        Where-Object { $_.targetPlatform -match '^android' -and -not $_.emulator } |
        Select-Object -First 1
    if (-not $device) { throw 'No physical Android phone detected over USB.' }
    $DeviceId = $device.id
}

if ($BackendPort -eq 0) {
    if ($env:PORT -match '^\d+$') {
        $BackendPort = [int]$env:PORT
    } else {
        $envFile = Join-Path $PSScriptRoot 'backend\.env'
        if (Test-Path $envFile) {
            foreach ($line in [System.IO.File]::ReadAllLines($envFile)) {
                if ($line -match '^\s*PORT\s*=\s*(\d+)\s*$') {
                    $BackendPort = [int]$Matches[1]
                    break
                }
            }
        }
    }
}
if ($BackendPort -eq 0) { $BackendPort = 8081 }
if ($BackendPort -lt 1 -or $BackendPort -gt 65535) { throw "Invalid backend port: $BackendPort" }
$BackendPort = [int](& (Join-Path $PSScriptRoot 'resolve_backend_port.ps1') -PreferredPort $BackendPort)

$adb = Get-Command adb -ErrorAction SilentlyContinue
if (-not $adb) { throw 'adb was not found. Install Android SDK Platform Tools.' }
& $adb.Source -s $DeviceId reverse "tcp:$BackendPort" "tcp:$BackendPort"
if ($LASTEXITCODE -ne 0) { throw 'adb reverse failed. Check USB debugging authorization on the phone.' }

Write-Host "USB forwarding: phone 127.0.0.1:$BackendPort -> PC localhost:$BackendPort"
& $runner -Target Phone -DeviceId $DeviceId -HostIp '127.0.0.1' -BackendPort $BackendPort
exit $LASTEXITCODE
