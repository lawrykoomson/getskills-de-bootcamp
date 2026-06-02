#!/bin/bash
# functions_demo.sh

# A reusable logging function
log() {
    local level="$1"
    local message="$2"
    local timestamp=$(date '+%Y-%m-%d %H:%M:%S')
    echo "$timestamp [$level] $message"
}

# A function that validates a file
validate_file() {
    local file="$1"
    if [ ! -f "$file" ]; then
        log "ERROR" "File not found: $file"
        return 1
    fi
    if [ ! -s "$file" ]; then
        log "WARN" "File is empty: $file"
        return 1
    fi
    log "INFO" "File validated: $file"
    return 0
}

# Main script — calling the functions
log "INFO" "Pipeline starting"
validate_file ~/de-pipeline/raw/customers.csv
validate_file ~/de-pipeline/raw/sales.csv
log "INFO" "Pipeline complete"
