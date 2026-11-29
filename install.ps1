$ErrorActionPreference = 'Stop'
Set-Location $PSScriptRoot
function Invoke-Docker {
    & docker @args
    if ($LASTEXITCODE -ne 0) { throw "Docker falhou (codigo $LASTEXITCODE)." }
}
if (-not (Get-Command docker -ErrorAction SilentlyContinue)) { throw 'Instale e inicie o Docker Desktop.' }
Invoke-Docker info --format '{{.ServerVersion}}'
Invoke-Docker compose version
if (-not (Test-Path '.env' -PathType Leaf)) { Copy-Item '.env.example' '.env' }
New-Item -ItemType Directory -Force 'data/inputs','data/rag_storage' | Out-Null
Invoke-Docker compose config -q
Invoke-Docker compose pull ollama lightrag
Invoke-Docker compose stop lightrag ollama
& "$PSScriptRoot/scripts/restaurar-base.ps1"
try {
    Invoke-Docker compose --profile download up -d --no-deps ollama-download
    $ready = $false
    for ($i = 0; $i -lt 60; $i++) {
        & docker compose --profile download exec -T ollama-download ollama list 2>$null | Out-Null
        if ($LASTEXITCODE -eq 0) { $ready = $true; break }
        Start-Sleep -Seconds 2
    }
    if (-not $ready) { throw 'Ollama nao iniciou.' }
    Invoke-Docker compose --profile download exec -T ollama-download ollama pull qwen2.5:3b
    Invoke-Docker compose --profile download exec -T ollama-download ollama pull nomic-embed-text:latest
} finally {
    Invoke-Docker compose --profile download rm -sf ollama-download
}
& "$PSScriptRoot/start.ps1"
