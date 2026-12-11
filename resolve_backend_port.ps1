param([int]$PreferredPort = 8081)

$ErrorActionPreference = 'Stop'

# Only probe TCP listeners. A stale PORT in backend/.env must not block detection.
$listenerPorts = @(netstat -ano -p TCP | ForEach-Object {
    if ($_ -match '^\s*TCP\s+(?:0\.0\.0\.0|127\.0\.0\.1|\[::\]|\[::1\]):(\d+)\s+\S+\s+LISTENING\s+\d+') {
        [int]$Matches[1]
    }
} | Sort-Object -Unique)

$ports = @($PreferredPort, 8081, 8080, 8082, 8090) +
    @($listenerPorts | Where-Object { $_ -ge 8000 -and $_ -lt 9000 }) +
    @($listenerPorts | Where-Object { $_ -lt 8000 -or $_ -ge 9000 })
$ports = @($ports | Where-Object { $_ -ge 1 -and $_ -le 65535 -and $_ -in $listenerPorts } | Select-Object -Unique)

foreach ($port in $ports) {
    try {
        $api = Invoke-RestMethod -UseBasicParsing -TimeoutSec 2 "http://127.0.0.1:${port}/exercises?page=1&limit=1"
        if ($null -ne $api.PSObject.Properties['data'] -and
            $null -ne $api.PSObject.Properties['total']) {
            Write-Output $port
            return
        }
    } catch {
        # An unrelated local web service is not the exercise backend.
    }
}
throw 'No healthy exercise backend found. Start run.bat and check SQL Server.'
