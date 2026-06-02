#!/bin/bash
# ingest.sh — Ingestion script for GetSkills DE Bootcamp
# Usage: ./ingest.sh <filename>

set -e
set -u

# Use env var from Module 2 or fall back to a default
RAW_DIR="${DE_PROJECT_HOME:-$HOME/de-pipeline}/raw"
PROCESSED_DIR="${DE_PROJECT_HOME:-$HOME/de-pipeline}/processed"
LOG_FILE="${DE_PROJECT_HOME:-$HOME/de-pipeline}/logs/pipeline.log"
DATE=$(date +%Y-%m-%d)

# log() writes to both terminal AND log file simultaneously
log() {
    local level="$1"
    local message="$2"
    local ts=$(date '+%Y-%m-%d %H:%M:%S')
    echo "$ts [$level] $message" | tee -a "$LOG_FILE"
}

# Check an argument was provided ($# = number of args)
if [ "$#" -eq 0 ]; then
    log "ERROR" "No filename provided. Usage: ./ingest.sh <filename>"
    exit 1
fi

FILENAME="$1"
SOURCE_FILE="$RAW_DIR/$FILENAME"

# -f tests if the path is a regular file that exists
if [ ! -f "$SOURCE_FILE" ]; then
    log "ERROR" "File not found: $SOURCE_FILE"
    exit 1
fi

# [[ ]] with != allows glob/pattern matching
if [[ "$FILENAME" != *.csv ]]; then
    log "WARN" "Not a .csv file: $FILENAME — processing anyway"
fi

log "INFO" "Starting ingestion of $FILENAME"
ROW_COUNT=$(tail -n +2 "$SOURCE_FILE" | wc -l)
log "INFO" "Row count: $ROW_COUNT"
BASENAME="${FILENAME%.csv}"
mv "$SOURCE_FILE" "$PROCESSED_DIR/${BASENAME}_${DATE}.csv"
log "INFO" "Ingestion complete. $ROW_COUNT rows processed."
