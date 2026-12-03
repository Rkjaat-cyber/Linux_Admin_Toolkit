#!/bin/bash
# Module 4: Automated Maintenance and Validation
# SECSE002 - Linux Admin Toolkit

TOOLKIT_HOME="$HOME/Linux_Admin_Toolkit"
DEMO_TEMP="$TOOLKIT_HOME/sample_data/temp_demo"
LOG_DIR="$TOOLKIT_HOME/logs"
REPORT_DIR="$TOOLKIT_HOME/reports"
ARCHIVE_DIR="$TOOLKIT_HOME/logs/archived"

mkdir -p "$DEMO_TEMP" "$LOG_DIR" "$REPORT_DIR" "$ARCHIVE_DIR"

# Create demo temp files for testing
create_demo_files() {
    mkdir -p "$DEMO_TEMP"
    for i in 1 2 3 4; do
        echo "Demo temp content $i - $(date)" > "$DEMO_TEMP/temp_file_$i.tmp"
    done
    echo "4 demo temp files created in $DEMO_TEMP"
    ls -lh "$DEMO_TEMP"
}

# Scan eligible files (dry run)
scan_temp() {
    echo "===== SCANNING $DEMO_TEMP (DRY RUN) ====="
    if [ ! -d "$DEMO_TEMP" ]; then
        echo "No demo temp dir found. Creating..."
        create_demo_files
    fi

    local count=0
    while IFS= read -r file; do
        echo "  - $(basename "$file")"
        ((count++))
    done < <(find "$DEMO_TEMP" -type f -name "*.tmp" 2>/dev/null)

    if [ "$count" -eq 0 ]; then
        echo "No eligible .tmp files found."
    else
        echo "Total eligible files: $count"
    fi
}

# Cleanup with confirmation
cleanup_temp() {
    echo "Files to be removed:"
    find "$DEMO_TEMP" -type f -name "*.tmp" -print 2>/dev/null

    read -p "Confirm removal? (yes/no): " confirm
    if [ "$confirm" != "yes" ]; then
        echo "Cleanup cancelled. No files were deleted."
        return 1
    fi

    local removed=0
    while IFS= read -r file; do
        rm -f "$file" && ((removed++))
    done < <(find "$DEMO_TEMP" -type f -name "*.tmp" 2>/dev/null)

    echo "Removed $removed temp files from $DEMO_TEMP"
}

# Archive old logs
archive_logs() {
    echo "===== ARCHIVING OLD LOGS ====="
    local old_logs
    old_logs=$(find "$LOG_DIR" -maxdepth 1 -type f -name "*.log" 2>/dev/null)

    if [ -z "$old_logs" ]; then
        echo "No logs to archive."
        return 0
    fi

    local ts
    ts=$(date '+%Y%m%d_%H%M%S')
    local archive="$ARCHIVE_DIR/logs_archive_$ts.tar.gz"

    if tar -czf "$archive" -C "$LOG_DIR" $(basename -a $old_logs) 2>/dev/null; then
        echo "Archived to: $archive"
        for f in $old_logs; do rm -f "$f"; done
        echo "Original logs removed after archiving."
    else
        echo "ERROR: Archiving failed."
        return 1
    fi
}

# Full maintenance with report
run_maintenance() {
    local report="$REPORT_DIR/maintenance_$(date '+%Y%m%d_%H%M%S').txt"
    {
        echo "MAINTENANCE REPORT"
        echo "Run: $(date)"
        echo ""
        echo "--- Temp scan (dry run) ---"
        scan_temp
        echo ""
        echo "--- Archiving logs ---"
        archive_logs
        echo ""
        echo "Status: COMPLETED"
    } > "$report" 2>&1
    echo ""
    echo "Maintenance report saved: $report"
    echo "----- Report contents -----"
    cat "$report"
}

# Main menu
while true; do
    echo ""
    echo "===== MAINTENANCE MODULE ====="
    echo "1. Create demo temp files (for testing)"
    echo "2. Scan temp files (dry run)"
    echo "3. Cleanup temp files (with confirmation)"
    echo "4. Archive old logs"
    echo "5. Run full maintenance + report"
    echo "6. Back to Main Menu"
    read -p "Choice: " mnchoice
    case "$mnchoice" in
        1) create_demo_files ;;
        2) scan_temp ;;
        3) cleanup_temp ;;
        4) archive_logs ;;
        5) run_maintenance ;;
        6) break ;;
        *) echo "Invalid choice." ;;
    esac
done
