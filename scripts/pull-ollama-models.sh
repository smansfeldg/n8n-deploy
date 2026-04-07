#!/usr/bin/env bash
set -euo pipefail

if ! docker ps --filter "name=n8n-ollama" --filter "status=running" --format '{{.Names}}' | grep -q '^n8n-ollama$'; then
  echo "n8n-ollama is not running" >&2
  exit 1
fi

if [[ $# -eq 0 ]]; then
  models=(llama3.2)
else
  models=("$@")
fi

for model in "${models[@]}"; do
  docker exec n8n-ollama ollama pull "${model}"
done

docker exec n8n-ollama ollama list
