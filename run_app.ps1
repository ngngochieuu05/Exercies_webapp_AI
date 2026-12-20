param(
    [ValidateSet('Emulator', 'Phone')]
    [string]$Target,
    [string]$DeviceId,
    [string]$HostIp,
    [int]$BackendPort
)

$ErrorActionPreference = 'Stop'
$projectRoot = $PSScriptRoot
$flutter = if (Test-Path 'C:\flutter\bin\flutter.bat') { 'C:\flutter\bin\flutter.bat' } else { 'flutter' }

if ($BackendPort -eq 0) {
    if ($env:PORT -match '^\d+$') {
        $BackendPort = [int]$env:PORT
    } else {
        $envFile = Join-Path $projectRoot 'backend\.env'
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
Write-Host "Detected exercise backend on port $BackendPort"

try {
    $response = Invoke-WebRequest -UseBasicParsing -TimeoutSec 5 "http://127.0.0.1:$BackendPort/exercises?page=1&limit=1"
    if ($response.StatusCode -ne 200) { throw "HTTP $($response.StatusCode)" }
} catch {
    throw "Backend is not responding on localhost:$BackendPort. Start the backend first. $($_.Exception.Message)"
}

if ($Target -eq 'Emulator') {
    $backendHost = '10.0.2.2'
} else {
    if ($HostIp) {
        if ($HostIp -notmatch '^\d{1,3}(\.\d{1,3}){3}$') { throw "Invalid IPv4 address: $HostIp" }
        $backendHost = $HostIp
    } else {
        $adapters = Get-NetAdapter | Where-Object Status -eq 'Up'
        $candidates = foreach ($adapter in $adapters) {
            if ($adapter.Name -match 'VPN|Tailscale|Radmin|Virtual|vEthernet|Loopback') { continue }
            Get-NetIPAddress -InterfaceIndex $adapter.ifIndex -AddressFamily IPv4 -ErrorAction SilentlyContinue |
                Where-Object { $_.IPAddress -notmatch '^(127\.|169\.254\.)' }
        }
        $preferred = $candidates | Where-Object InterfaceAlias -match 'Wi-Fi|Wireless|WLAN' | Select-Object -First 1
        if (-not $preferred) { $preferred = $candidates | Select-Object -First 1 }
        if (-not $preferred) { throw 'No LAN IPv4 address found. Connect the PC to the same network as the phone.' }
        $backendHost = $preferred.IPAddress
    }
}

if (-not $DeviceId) {
    $devices = & $flutter devices --machine | ConvertFrom-Json
    if ($Target -eq 'Emulator') {
        $device = $devices | Where-Object { $_.id -match '^emulator-' } | Select-Object -First 1
    } else {
        $device = $devices | Where-Object {
            $_.targetPlatform -match '^android' -and $_.id -notmatch '^emulator-'
        } | Select-Object -First 1
    }
    if (-not $device) { throw "No $Target Android device detected by Flutter." }
    $DeviceId = $device.id
}

$configPath = if ($Target -eq 'Emulator') { 'app_config.json' } else { 'app_config.phone.json' }
$flutterArgs = @('run', '-d', $DeviceId)
$fullConfigPath = Join-Path $projectRoot $configPath
if (Test-Path $fullConfigPath) {
    $config = Get-Content $fullConfigPath -Raw | ConvertFrom-Json
    foreach ($property in $config.PSObject.Properties) {
        if ($property.Name -ne 'API_BASE_URL') {
            $flutterArgs += "--dart-define=$($property.Name)=$($property.Value)"
        }
    }
}
$apiUrl = "http://${backendHost}:${BackendPort}"
$flutterArgs += "--dart-define=API_BASE_URL=$apiUrl"
Write-Host "Device: $DeviceId"
Write-Host "Backend: $apiUrl"
if ($Target -eq 'Phone' -and $backendHost -ne '127.0.0.1') {
    Write-Host 'Keep the phone on the same LAN. Re-run after the PC IP or backend port changes.'
} elseif ($Target -eq 'Phone') {
    Write-Host 'USB forwarding is active. Re-run after reconnecting the phone or changing the backend port.'
}
Push-Location $projectRoot
try {
    & $flutter @flutterArgs
    exit $LASTEXITCODE
} finally {
    Pop-Location
}
