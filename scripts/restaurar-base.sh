#!/usr/bin/env bash
set -Eeuo pipefail
cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.."
source_dir=base-demo/rag_storage
target=data/rag_storage
[[ -f "$source_dir/kv_store_doc_status.json" ]] || { echo 'Base demo ausente.' >&2; exit 1; }
mkdir -p "$target"
if [[ -n $(find "$target" -mindepth 1 -maxdepth 1 ! -name .gitkeep -print -quit) ]]; then
  echo 'Base existente preservada. Restauracao automatica ignorada.'
  exit 0
fi
stage=$(mktemp -d data/.seed-XXXXXXXX)
trap 'rm -rf -- "$stage"' EXIT
cp -a "$source_dir/." "$stage/"
[[ -f "$stage/vdb_chunks.json" ]]
[[ -z $(find "$target" -mindepth 1 -maxdepth 1 ! -name .gitkeep -print -quit) ]] || { echo 'Base alterada durante a copia.' >&2; exit 1; }
rm -f -- "$target/.gitkeep"
rmdir -- "$target"
mv -- "$stage" "$target"
echo 'Base demo restaurada: 5 receitas, 4 chunks.'
