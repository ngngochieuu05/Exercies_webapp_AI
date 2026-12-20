param([string]$DeviceId, [int]$BackendPort)
& (Join-Path $PSScriptRoot 'run_app.ps1') -Target Emulator @PSBoundParameters
exit $LASTEXITCODE
