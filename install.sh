#!/usr/bin/env bash
set -Eeuo pipefail
cd -- "$(dirname -- "${BASH_SOURCE[0]}")"
docker info --format '{{.ServerVersion}}'
docker compose version >/dev/null
[[ -f .env ]] || cp .env.example .env
mkdir -p data/inputs data/rag_storage
docker compose config -q
docker compose pull ollama lightrag
# Nunca compartilhe o volume de modelos entre dois servidores ativos.
docker compose stop lightrag ollama
bash scripts/restaurar-base.sh
cleanup() { docker compose --profile download rm -sf ollama-download; }
trap 'cleanup || true' EXIT
docker compose --profile download up -d --no-deps ollama-download
ready=0
for ((i=0;i<60;i++)); do
  if docker compose --profile download exec -T ollama-download ollama list >/dev/null 2>&1; then ready=1; break; fi
  sleep 2
done
((ready)) || { echo 'Ollama nao iniciou.' >&2; exit 1; }
docker compose --profile download exec -T ollama-download ollama pull qwen2.5:3b
docker compose --profile download exec -T ollama-download ollama pull nomic-embed-text:latest
cleanup
trap - EXIT
bash ./start.sh
