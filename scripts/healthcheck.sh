#!/usr/bin/env bash
# Verificacion de salud para cron. Codigo 0 = UP, 1 = DOWN.
set -euo pipefail

URL="${HEALTH_URL:-http://localhost:8080/actuator/health}"
LOG_DIR="${LOG_DIR:-$(cd "$(dirname "$0")/.." && pwd)/logs/monitor}"
LOG_FILE="$LOG_DIR/healthcheck.log"

mkdir -p "$LOG_DIR"
START_MS="$(date +%s%3N)"
if BODY="$(curl -fsS --max-time 10 "$URL" 2>/dev/null)"; then
    END_MS="$(date +%s%3N)"
    STATUS="$(printf '%s' "$BODY" | grep -o '"status":"[A-Z]*"' | head -n1 | cut -d'"' -f4)"
    echo "$(date -Iseconds) status=${STATUS:-UNKNOWN} latencia_ms=$((END_MS - START_MS)) url=$URL" >> "$LOG_FILE"
    [ "${STATUS:-}" = "UP" ] && exit 0
    exit 1
fi
END_MS="$(date +%s%3N)"
echo "$(date -Iseconds) status=DOWN latencia_ms=$((END_MS - START_MS)) url=$URL error=sin_respuesta" >> "$LOG_FILE"
exit 1
