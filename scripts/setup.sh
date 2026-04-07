#!/usr/bin/env bash
set -euo pipefail

mkdir -p logs/n8n-main logs/n8n-workers backups/postgres backups/n8n-exports config/flows config/credentials

touch logs/.gitkeep backups/.gitkeep config/credentials/.gitkeep

echo "n8n structure ready"
