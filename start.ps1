$ErrorActionPreference = 'Stop'
Set-Location $PSScriptRoot
if (-not (Test-Path '.env' -PathType Leaf)) { throw 'Execute install.ps1 primeiro.' }
& docker compose --profile download rm -sf ollama-download
if ($LASTEXITCODE -ne 0) { throw 'Falha ao remover o bootstrap.' }
& docker compose up -d --pull never ollama lightrag
if ($LASTEXITCODE -ne 0) { throw 'Falha ao iniciar os servicos.' }
& docker compose ps
if ($LASTEXITCODE -ne 0) { throw 'Falha ao consultar os servicos.' }
Write-Host 'Interface: http://127.0.0.1:9621/webui/ (quando o servidor terminar de iniciar)'
