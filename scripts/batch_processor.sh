#!/bin/bash
set -eo pipefail

# ── Config ──────────────────────────────────────────
RAW_DIR="${DE_PROJECT_HOME:-$HOME/de-pipeline}/raw"
PROCESSED_DIR="${DE_PROJECT_HOME:-$HOME/de-pipeline}/processed"
REJECTED_DIR="${DE_PROJECT_HOME:-$HOME/de-pipeline}/rejected"
LOG_FILE="${DE_PROJECT_HOME:-$HOME/de-pipeline}/logs/pipeline.log"
DATE=$(date +%Y-%m-%d)

# ── Logging function ─────────────────────────────────
log() {
    local level="$1"
    local message="$2"
    local ts=$(date '+%Y-%m-%d %H:%M:%S')
    echo "$ts [$level] $message" | tee -a "$LOG_FILE"
}

# ── Function 1: Validate ─────────────────────────────
validate_files() {
    log "INFO" "Starting validation of all CSV files in raw/"
    shopt -s nullglob
    for f in "$RAW_DIR"/*.csv; do
        local filename=$(basename "$f")
        if [ ! -s "$f" ]; then
            log "WARN" "FAIL — $filename is empty"
        else
            log "INFO" "PASS — $filename"
        fi
    done
    log "INFO" "Validation complete"
}

# ── Function 2: Process ──────────────────────────────
process_files() {
    log "INFO" "Starting batch processing"
    shopt -s nullglob
    for f in "$RAW_DIR"/*.csv; do
        local filename=$(basename "$f")
        local basename="${filename%.csv}"
        if [ ! -s "$f" ]; then
            mv "$f" "$REJECTED_DIR/${basename}_${DATE}.csv"
            log "WARN" "REJECTED — $filename moved to rejected/"
        else
            mv "$f" "$PROCESSED_DIR/${basename}_${DATE}.csv"
            log "INFO" "PROCESSED — $filename moved to processed/"
        fi
    done
    log "INFO" "Batch processing complete"
}

# ── Function 3: Report ───────────────────────────────
generate_report() {
    log "INFO" "Generating batch report"
    local total=0
    local total_rows=0
    shopt -s nullglob
    for f in "$PROCESSED_DIR"/*.csv; do
        total=$((total + 1))
        local rows=$(tail -n +2 "$f" | wc -l)
        total_rows=$((total_rows + rows))
    done
    local rejected=0
    for f in "$REJECTED_DIR"/*.csv; do
        rejected=$((rejected + 1))
    done
    log "INFO" "Total processed: $total"
    log "INFO" "Total rejected:  $rejected"
    log "INFO" "Total rows:      $total_rows"
    log "INFO" "Report complete"
}

# ── Flag Parser ──────────────────────────────────────
case "${1:-}" in
    --validate) validate_files ;;
    --process)  process_files ;;
    --report)   generate_report ;;
    *)
        echo "Usage: ./batch_processor.sh [--validate|--process|--report]"
        exit 0
        ;;
esac
