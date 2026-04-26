#!/bin/bash
# ═══════════════════════════════════════════════════════════
# Backup Script — DevOps Capstone Project
# Backs up application logs and data to a timestamped archive
#
# Usage:  ./scripts/backup.sh
# Cron:   0 2 * * * /opt/devops-capstone/scripts/backup.sh
# ═══════════════════════════════════════════════════════════

set -euo pipefail

# ── Configuration ─────────────────────────────────────────
APP_NAME="devops-capstone"
BACKUP_DIR="/opt/backups/${APP_NAME}"
LOG_DIR="/opt/devops-capstone/logs"
TIMESTAMP=$(date +"%Y%m%d_%H%M%S")
BACKUP_FILE="${BACKUP_DIR}/${APP_NAME}_backup_${TIMESTAMP}.tar.gz"
MAX_BACKUPS=7   # Keep last 7 days of backups

# ── Create backup directory ──────────────────────────────
mkdir -p "${BACKUP_DIR}"

echo "═══════════════════════════════════════════════════"
echo "  Backup Started: $(date)"
echo "═══════════════════════════════════════════════════"

# ── Create compressed backup ─────────────────────────────
if [ -d "${LOG_DIR}" ]; then
    tar -czf "${BACKUP_FILE}" -C "$(dirname ${LOG_DIR})" "$(basename ${LOG_DIR})"
    BACKUP_SIZE=$(du -sh "${BACKUP_FILE}" | cut -f1)
    echo "✅ Backup created: ${BACKUP_FILE} (${BACKUP_SIZE})"
else
    echo "⚠️  Log directory not found: ${LOG_DIR}"
    echo "   Creating empty backup marker..."
    echo "No logs found at ${TIMESTAMP}" > "${BACKUP_DIR}/no_logs_${TIMESTAMP}.txt"
fi

# ── Docker logs backup ──────────────────────────────────
DOCKER_LOG_FILE="${BACKUP_DIR}/docker_logs_${TIMESTAMP}.log"
if docker ps --format '{{.Names}}' | grep -q "${APP_NAME}"; then
    docker logs "${APP_NAME}" > "${DOCKER_LOG_FILE}" 2>&1
    echo "✅ Docker logs saved: ${DOCKER_LOG_FILE}"
else
    echo "⚠️  Container '${APP_NAME}' not running, skipping Docker logs"
fi

# ── Rotate old backups (keep last N) ────────────────────
BACKUP_COUNT=$(ls -1 "${BACKUP_DIR}"/*.tar.gz 2>/dev/null | wc -l)
if [ "${BACKUP_COUNT}" -gt "${MAX_BACKUPS}" ]; then
    REMOVE_COUNT=$((BACKUP_COUNT - MAX_BACKUPS))
    ls -1t "${BACKUP_DIR}"/*.tar.gz | tail -n "${REMOVE_COUNT}" | xargs rm -f
    echo "🗑️  Removed ${REMOVE_COUNT} old backup(s). Keeping last ${MAX_BACKUPS}."
fi

echo "═══════════════════════════════════════════════════"
echo "  Backup Completed: $(date)"
echo "═══════════════════════════════════════════════════"
