# Loads every KEY=VALUE line from .env into this PowerShell session,
# so dbt can read them with env_var(). Run once per new terminal:
#     .\load_env.ps1
Get-Content .env | ForEach-Object {
    if ($_ -match '^\s*([A-Za-z_][A-Za-z0-9_]*)\s*=\s*(.*)\s*$') {
        [Environment]::SetEnvironmentVariable($matches[1], $matches[2], 'Process')
    }
}
Write-Host "Environment variables loaded from .env"
