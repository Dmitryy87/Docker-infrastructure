param(
  [int]$Port = 8080
)
$ErrorActionPreference = 'Stop'

function Assert($Condition, $Message) {
  if (-not $Condition) { throw "FAIL: $Message" }
  Write-Host "PASS: $Message" -ForegroundColor Green
}

Write-Host '1. Validating Compose configuration'
docker compose config | Out-Null
Assert ($LASTEXITCODE -eq 0) 'docker compose config'

docker compose up -d | Out-Null
Start-Sleep -Seconds 5

$status = docker compose ps --format json | ConvertFrom-Json
Assert (($status | Where-Object { $_.Service -eq 'db' -and $_.Health -eq 'healthy' }) -ne $null) 'PostgreSQL is healthy'
Assert (($status | Where-Object { $_.Service -eq 'backend' -and $_.Health -eq 'healthy' }) -ne $null) 'Backend is healthy'
Assert (($status | Where-Object { $_.Service -eq 'nginx' -and $_.Health -eq 'healthy' }) -ne $null) 'Nginx is healthy'

$health = Invoke-RestMethod "http://localhost:$Port/health"
Assert ($health.status -eq 'ok' -and $health.database -eq 'ok') 'HTTP health endpoint and database connection'
$items = Invoke-RestMethod "http://localhost:$Port/items"
Assert ($items.Count -ge 1) 'Items endpoint returns database data'

$backendDns = docker compose exec -T nginx getent hosts backend
Assert ($backendDns -match 'backend') 'Docker DNS resolves backend from nginx'

$published = docker compose ps --format '{{.Service}} {{.Ports}}'
Assert (($published | Where-Object { $_ -match '^nginx .*8080' }) -ne $null) 'Only Nginx publishes the host port'
Assert (($published | Where-Object { $_ -match '^backend .*0\.0\.0\.0|^db .*0\.0\.0\.0' }) -eq $null) 'Backend and PostgreSQL are not published'

$probe = docker run --rm --network praktika_frontend_net alpine:3.20 sh -c 'apk add --no-cache busybox-extras >/dev/null 2>&1; nc -z -w 3 db 5432'
Assert ($LASTEXITCODE -ne 0) 'Frontend-only container cannot reach PostgreSQL'

Write-Host 'All acceptance checks passed.' -ForegroundColor Cyan
