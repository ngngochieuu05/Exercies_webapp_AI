# Copy this file to run_backend.other-machine.ps1. Put machine-specific values in backend/.env.
# Requires PostgreSQL running locally (default database: fitapp).
$env:PORT = '8081'
$env:POSTGRES_JDBC_URL = 'jdbc:postgresql://localhost:5432/fitapp'
$env:POSTGRES_DB_USER = 'postgres'
$env:POSTGRES_DB_PASSWORD = 'postgres'
$env:SEED_ENABLED = 'false'
$env:SEED_DATA_DIR = '../assets/data'
$env:FIREBASE_CREDENTIALS_PATH = ''
$env:REMINDER_CRON = '0 0 8 * * *'
$env:REMINDER_ZONE = 'Asia/Ho_Chi_Minh'
$env:REMINDER_TITLE = 'Đến giờ tập luyện!'
$env:REMINDER_BODY = 'Dành vài phút tập luyện hôm nay nhé.'

# Parse only backend settings. Legacy SUPABASE_* variables stay in .env for migration.
$allowedSettings = @(
    'PORT', 'POSTGRES_JDBC_URL', 'POSTGRES_DB_USER', 'POSTGRES_DB_PASSWORD',
    'SEED_ENABLED', 'SEED_DATA_DIR', 'FIREBASE_CREDENTIALS_PATH',
    'REMINDER_CRON', 'REMINDER_ZONE', 'REMINDER_TITLE', 'REMINDER_BODY'
)
$envFile = Join-Path $PSScriptRoot 'backend/.env'
if (Test-Path -LiteralPath $envFile) {
    foreach ($line in Get-Content -LiteralPath $envFile) {
        if ($line -match '^\s*([A-Za-z_][A-Za-z0-9_]*)\s*=\s*(.*)$') {
            $name = $Matches[1]
            if ($name -in $allowedSettings) {
                $value = $Matches[2].Trim()
                if ($value.Length -ge 2 -and (($value.StartsWith('"') -and $value.EndsWith('"')) -or ($value.StartsWith("'") -and $value.EndsWith("'")))) {
                    $value = $value.Substring(1, $value.Length - 2)
                }
                [Environment]::SetEnvironmentVariable($name, $value, 'Process')
            }
        }
    }
}

Push-Location (Join-Path $PSScriptRoot 'backend')
try {
    & '.\mvnw.cmd' 'spring-boot:run'
} finally {
    Pop-Location
}
