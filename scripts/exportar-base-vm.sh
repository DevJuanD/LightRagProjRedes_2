#!/usr/bin/env bash
# Rodar na VM original somente quando nao houver indexacao/consulta em andamento.
set -Eeuo pipefail
cd "$HOME/LightRAG-Local"
backup="$HOME/lightrag-base-$(date +%Y%m%d-%H%M%S).tar.gz"
umask 077
sudo -v
running=$(sudo docker inspect --format '{{.State.Running}}' lightrag-local)
restore() {
  if [[ "$running" == true ]]; then sudo docker start lightrag-local >/dev/null; fi
}
trap restore EXIT
if [[ "$running" == true ]]; then sudo docker stop -t 60 lightrag-local >/dev/null; fi
# Nao inclui inputs, .env, backups ou modelos.
sudo tar -czf - -C data rag_storage > "$backup"
tar -tzf "$backup" >/dev/null
printf 'Backup criado: %s\n' "$backup"
printf 'Revise os dados indexados antes de compartilhar. Nao publique o arquivo automaticamente.\n'
