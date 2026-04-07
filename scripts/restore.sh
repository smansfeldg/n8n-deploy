#!/usr/bin/env bash
set -euo pipefail

backup_file="${1:-}"

if [[ -z "${backup_file}" ]]; then
  echo "usage: $0 <backup-file>" >&2
  exit 1
fi

if [[ ! -f "${backup_file}" ]]; then
  echo "backup not found: ${backup_file}" >&2
  exit 1
fi

docker ps >/dev/null

docker compose stop n8n n8n-worker >/dev/null 2>&1 || true
docker exec n8n-postgres psql -U "${POSTGRES_USER:-n8n}" -d postgres -c "SELECT pg_terminate_backend(pid) FROM pg_stat_activity WHERE datname = '${POSTGRES_DB:-n8n}' AND pid <> pg_backend_pid();" >/dev/null 2>&1 || true
docker exec n8n-postgres psql -U "${POSTGRES_USER:-n8n}" -d postgres -c "DROP DATABASE IF EXISTS ${POSTGRES_DB:-n8n};" >/dev/null 2>&1 || true
docker exec n8n-postgres psql -U "${POSTGRES_USER:-n8n}" -d postgres -c "CREATE DATABASE ${POSTGRES_DB:-n8n};" >/dev/null 2>&1 || true

docker exec -i n8n-postgres psql -U "${POSTGRES_USER:-n8n}" -d "${POSTGRES_DB:-n8n}" < "${backup_file}"
docker compose up -d >/dev/null

echo "restore complete"
