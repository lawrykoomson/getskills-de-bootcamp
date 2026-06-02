#!/bin/bash
set -eo pipefail

# ── Config ───────────────────────────────────────────
LOG_FILE="${DE_PROJECT_HOME:-$HOME/de-pipeline}/logs/pipeline.log"
REPORT_DIR="${DE_PROJECT_HOME:-$HOME/de-pipeline}/reports"
ARCHIVE_DIR="${DE_PROJECT_HOME:-$HOME/de-pipeline}/archive"
DATE=$(date +%Y-%m-%d)
REPORT_FILE="$REPORT_DIR/dq_report_${DATE}.txt"

# ── Logging ──────────────────────────────────────────
log() {
    local level="$1"
    local message="$2"
    local ts=$(date '+%Y-%m-%d %H:%M:%S')
    echo "$ts [$level] $message" | tee -a "$LOG_FILE"
}

# ── Usage check ──────────────────────────────────────
if [ "${1:-}" != "--dir" ] || [ -z "${2:-}" ]; then
    echo "Usage: ./dq_audit.sh --dir <path-to-csv-folder>"
    exit 0
fi

TARGET_DIR="$2"

if [ ! -d "$TARGET_DIR" ]; then
    log "ERROR" "Directory not found: $TARGET_DIR"
    exit 1
fi

# ── Audit Function ───────────────────────────────────
audit_file() {
    local file="$1"
    local filename=$(basename "$file")
    local rows=$(tail -n +2 "$file" | wc -l)
    local empty=$(grep -c ",," "$file" || true)
    local dupes=$(sort "$file" | uniq -d | wc -l)
    local verdict="PASS"
    if [ "$empty" -gt 0 ] || [ "$dupes" -gt 0 ]; then
        verdict="FAIL"
    fi
    echo "──────────────────────────────" >> "$REPORT_FILE"
    echo "File:         $filename"        >> "$REPORT_FILE"
    echo "Rows:         $rows"            >> "$REPORT_FILE"
    echo "Empty fields: $empty"           >> "$REPORT_FILE"
    echo "Duplicates:   $dupes"           >> "$REPORT_FILE"
    echo "Verdict:      $verdict"         >> "$REPORT_FILE"
    log "INFO" "$filename → rows:$rows empty:$empty dupes:$dupes verdict:$verdict"
    local cleaned="${file%.csv}_cleaned.csv"
    sed 's/.*/\L&/' "$file" > "$cleaned"
    log "INFO" "Cleaned copy: $(basename $cleaned)"
}

# ── Main ─────────────────────────────────────────────
log "INFO" "Starting DQ audit on: $TARGET_DIR"
echo "=== Data Quality Report ===" > "$REPORT_FILE"
echo "Date: $DATE"                >> "$REPORT_FILE"
echo "Directory: $TARGET_DIR"     >> "$REPORT_FILE"

for f in "$TARGET_DIR"/*.csv; do
    [ -f "$f" ] || continue
    audit_file "$f"
done

# Archive the originals
tar -czf "$ARCHIVE_DIR/dq_archive_${DATE}.tar.gz" "$TARGET_DIR"/*.csv
log "INFO" "Archive created: dq_archive_${DATE}.tar.gz"

echo "──────────────────────────────" >> "$REPORT_FILE"
echo "Archive: dq_archive_${DATE}.tar.gz" >> "$REPORT_FILE"
log "INFO" "Audit complete. Report: $REPORT_FILE"
