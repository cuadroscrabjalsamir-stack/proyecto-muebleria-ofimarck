#!/usr/bin/env bash
# Respaldo logico de PostgreSQL para el sistema Ofimarck (Linux/cron).
# Uso: PGPASSWORD=*** DB_USER=postgres ./backup-db.sh
# Variables: DB_NAME, DB_USER, DB_HOST, DB_PORT, BACKUP_DIR, RETENTION_DAYS.
set -euo pipefail

DB_NAME="${DB_NAME:-muebles_ofimarck}"
DB_USER="${DB_USER:-postgres}"
DB_HOST="${DB_HOST:-localhost}"
DB_PORT="${DB_PORT:-5432}"
BACKUP_DIR="${BACKUP_DIR:-$(cd "$(dirname "$0")/.." && pwd)/backups}"
RETENTION_DAYS="${RETENTION_DAYS:-30}"

: "${PGPASSWORD:?Defina PGPASSWORD en el entorno o en /etc/ofimarck/.env}"

mkdir -p "$BACKUP_DIR"
STAMP="$(date +%Y%m%d_%H%M%S)"
DUMP_FILE="$BACKUP_DIR/ofimarck_${STAMP}.dump"
LOG_FILE="$BACKUP_DIR/backup.log"

pg_dump -h "$DB_HOST" -p "$DB_PORT" -U "$DB_USER" -d "$DB_NAME" -Fc -f "$DUMP_FILE"
if [ ! -s "$DUMP_FILE" ]; then
    echo "$(date -Iseconds) ERROR archivo vacio $DUMP_FILE" >> "$LOG_FILE"
    exit 1
fi

sha256sum "$DUMP_FILE" > "$DUMP_FILE.sha256"
find "$BACKUP_DIR" -maxdepth 1 -name 'ofimarck_*.dump' -mtime +"$RETENTION_DAYS" -delete
find "$BACKUP_DIR" -maxdepth 1 -name 'ofimarck_*.dump.sha256' -mtime +"$RETENTION_DAYS" -delete

echo "$(date -Iseconds) OK archivo=$(basename "$DUMP_FILE") bytes=$(stat -c%s "$DUMP_FILE")" >> "$LOG_FILE"
echo "Respaldo generado: $DUMP_FILE"
