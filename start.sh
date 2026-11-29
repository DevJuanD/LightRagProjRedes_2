#!/usr/bin/env bash
set -Eeuo pipefail
cd -- "$(dirname -- "${BASH_SOURCE[0]}")"
[[ -f .env ]] || { echo 'Execute install.sh primeiro.' >&2; exit 1; }
# Remove eventual bootstrap interrompido, antes de montar o mesmo volume.
docker compose --profile download rm -sf ollama-download
docker compose up -d --pull never ollama lightrag
docker compose ps
echo 'Interface: http://127.0.0.1:9621/webui/ (quando o servidor terminar de iniciar)'
