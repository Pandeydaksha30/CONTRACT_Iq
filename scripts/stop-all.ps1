# Stop the ContractIQ API (port 8000), website (port 3100) and the local database container.
Set-Location (Join-Path $PSScriptRoot "..")
foreach ($port in 8000, 3100) {
    Get-NetTCPConnection -LocalPort $port -State Listen -ErrorAction SilentlyContinue |
        ForEach-Object { Stop-Process -Id $_.OwningProcess -Force -ErrorAction SilentlyContinue }
}
docker compose -f infra/docker-compose.yml stop
Write-Host "Stopped"
