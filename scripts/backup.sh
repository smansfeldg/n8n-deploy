#!/usr/bin/env bash
set -euo pipefail

backup_dir="${1:-backups}"
timestamp="$(date +%Y%m%d_%H%M%S)"
postgres_backup="${backup_dir}/postgres/backup_${timestamp}.sql"
n8n_backup="${backup_dir}/n8n-exports/n8n_backup_${timestamp}.tar.gz"

mkdir -p "${backup_dir}/postgres" "${backup_dir}/n8n-exports"
docker ps >/dev/null

docker exec n8n-postgres pg_dump -U "${POSTGRES_USER:-n8n}" -d "${POSTGRES_DB:-n8n}" > "${postgres_backup}"
docker run --rm -v n8n-data:/data -v "$(pwd)/${backup_dir}/n8n-exports:/backup" alpine tar czf "/backup/$(basename "${n8n_backup}")" -C /data .

echo "postgres backup: ${postgres_backup}"
echo "n8n backup: ${n8n_backup}"
