#!/bin/bash
# ═══════════════════════════════════════════════════════════
# Log Cleanup Script — DevOps Capstone Project
# Removes old application logs to free disk space
#
# Usage:  ./scripts/log-cleanup.sh
# Cron:   0 3 * * * /opt/devops-capstone/scripts/log-cleanup.sh
# ═══════════════════════════════════════════════════════════

set -euo pipefail

# ── Configuration ─────────────────────────────────────────
LOG_DIR="/opt/devops-capstone/logs"
MAX_AGE_DAYS=7
MAX_LOG_SIZE="100M"

echo "═══════════════════════════════════════════════════"
echo "  Log Cleanup Started: $(date)"
echo "═══════════════════════════════════════════════════"

# ── Remove logs older than MAX_AGE_DAYS ──────────────────
if [ -d "${LOG_DIR}" ]; then
    OLD_FILES=$(find "${LOG_DIR}" -name "*.log" -type f -mtime +${MAX_AGE_DAYS} | wc -l)
    if [ "${OLD_FILES}" -gt 0 ]; then
        find "${LOG_DIR}" -name "*.log" -type f -mtime +${MAX_AGE_DAYS} -delete
        echo "✅ Removed ${OLD_FILES} log file(s) older than ${MAX_AGE_DAYS} days"
    else
        echo "ℹ️  No log files older than ${MAX_AGE_DAYS} days found"
    fi

    # ── Truncate oversized log files ──────────────────────
    find "${LOG_DIR}" -name "*.log" -type f -size +${MAX_LOG_SIZE} | while read -r file; do
        echo "⚠️  Truncating oversized log: ${file} ($(du -sh "${file}" | cut -f1))"
        tail -n 1000 "${file}" > "${file}.tmp" && mv "${file}.tmp" "${file}"
        echo "✅ Truncated to last 1000 lines"
    done

    # ── Show current log usage ────────────────────────────
    TOTAL_SIZE=$(du -sh "${LOG_DIR}" 2>/dev/null | cut -f1)
    FILE_COUNT=$(find "${LOG_DIR}" -name "*.log" -type f | wc -l)
    echo "📊 Current log usage: ${TOTAL_SIZE} across ${FILE_COUNT} file(s)"
else
    echo "ℹ️  Log directory not found: ${LOG_DIR}"
fi

# ── Clean Docker logs (optional) ────────────────────────
CONTAINER="devops-capstone-app"
if docker ps --format '{{.Names}}' 2>/dev/null | grep -q "${CONTAINER}"; then
    LOG_PATH=$(docker inspect --format='{{.LogPath}}' "${CONTAINER}" 2>/dev/null)
    if [ -n "${LOG_PATH}" ] && [ -f "${LOG_PATH}" ]; then
        LOG_SIZE=$(du -sh "${LOG_PATH}" | cut -f1)
        echo "🐳 Docker log size for ${CONTAINER}: ${LOG_SIZE}"
        # Truncate if needed (requires root)
        # truncate -s 0 "${LOG_PATH}"
    fi
fi

echo "═══════════════════════════════════════════════════"
echo "  Log Cleanup Completed: $(date)"
echo "═══════════════════════════════════════════════════"
