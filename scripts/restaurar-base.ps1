$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
Set-Location $root
$source = Join-Path $root 'base-demo/rag_storage'
$target = Join-Path $root 'data/rag_storage'
if (-not (Test-Path (Join-Path $source 'kv_store_doc_status.json'))) { throw 'Base demo ausente.' }
New-Item -ItemType Directory -Force $target | Out-Null
$existing = @(Get-ChildItem -LiteralPath $target -Force | Where-Object { $_.Name -ne '.gitkeep' })
if ($existing.Count -gt 0) {
    Write-Host 'Base existente preservada. Restauracao automatica ignorada.'
    return
}
$stage = Join-Path $root ('data/.seed-' + [guid]::NewGuid().ToString('N'))
try {
    New-Item -ItemType Directory $stage | Out-Null
    Copy-Item -Path (Join-Path $source '*') -Destination $stage -Force
    if (-not (Test-Path (Join-Path $stage 'vdb_chunks.json'))) { throw 'Copia da base incompleta.' }
    # Only replace an empty directory (apart from .gitkeep).
    if (@(Get-ChildItem -LiteralPath $target -Force | Where-Object { $_.Name -ne '.gitkeep' }).Count -gt 0) { throw 'Base alterada durante a copia.' }
    if (Test-Path (Join-Path $target '.gitkeep')) { Remove-Item -LiteralPath (Join-Path $target '.gitkeep') }
    Remove-Item -LiteralPath $target
    Move-Item -LiteralPath $stage -Destination $target
    Write-Host 'Base demo restaurada: 5 receitas, 4 chunks.'
} finally {
    if (Test-Path -LiteralPath $stage) { Remove-Item -LiteralPath $stage -Recurse -Force }
}
