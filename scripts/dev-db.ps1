# Start the local ContractIQ database (PostgreSQL + pgvector in Docker) and wait until it accepts connections.
$ErrorActionPreference = "Continue"
Set-Location (Join-Path $PSScriptRoot "..")
docker info *> $null
if ($LASTEXITCODE -ne 0) {
    $desktop = "C:\Program Files\Docker\Docker\Docker Desktop.exe"
    if (Test-Path $desktop) { Write-Host "Starting Docker Desktop..."; Start-Process $desktop }
    for ($i = 0; $i -lt 60; $i++) { Start-Sleep 3; docker info *> $null; if ($LASTEXITCODE -eq 0) { break } }
    if ($LASTEXITCODE -ne 0) { Write-Host "Docker is not running. Open Docker Desktop and try again."; exit 1 }
}
docker compose -f infra/docker-compose.yml up -d postgres
for ($i = 0; $i -lt 30; $i++) {
    docker exec infra-postgres-1 pg_isready -U nyayasim *> $null
    if ($LASTEXITCODE -eq 0) { Write-Host "Database ready"; exit 0 }
    Start-Sleep 2
}
Write-Host "Database did not become ready"; exit 1
