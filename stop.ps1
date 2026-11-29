$ErrorActionPreference = 'Stop'
Set-Location $PSScriptRoot
& docker compose stop lightrag ollama
if ($LASTEXITCODE -ne 0) { throw 'Falha ao parar os servicos.' }
