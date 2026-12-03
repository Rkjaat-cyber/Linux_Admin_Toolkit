#!/bin/bash
# Module 2B: Log File Analysis
# SECSE002 - Linux Admin Toolkit

REPORT_DIR="$HOME/Linux_Admin_Toolkit/reports"
mkdir -p "$REPORT_DIR"

analyze_log() {
    read -p "Enter log file path: " log_file

    if [ -z "$log_file" ]; then
        echo "ERROR: No log file provided."
        return 1
    fi

    if [ ! -f "$log_file" ]; then
        echo "ERROR: Log file '$log_file' does not exist!"
        return 1
    fi

    if [ ! -r "$log_file" ]; then
        echo "ERROR: Log file '$log_file' is not readable!"
        return 1
    fi

    local error_count warning_count total_lines
    error_count=$(grep -ic "error" "$log_file" 2>/dev/null || echo 0)
    warning_count=$(grep -ic "warning" "$log_file" 2>/dev/null || echo 0)
    total_lines=$(wc -l < "$log_file")

    echo "-----------------------------------------"
    echo "Log Analysis: $(basename "$log_file")"
    echo "Total lines:     $total_lines"
    echo "ERROR entries:   $error_count"
    echo "WARNING entries: $warning_count"
    echo "-----------------------------------------"

    if [ "$error_count" -gt 0 ]; then
        echo ""
        echo "Recent ERROR entries:"
        grep -i "error" "$log_file" | tail -5
    fi

    if [ "$warning_count" -gt 0 ]; then
        echo ""
        echo "Recent WARNING entries:"
        grep -i "warning" "$log_file" | tail -5
    fi

    if [ "$error_count" -eq 0 ] && [ "$warning_count" -eq 0 ]; then
        echo ""
        echo "No errors or warnings found in the log file."
    fi

    local report_file="$REPORT_DIR/log_report_$(date '+%Y%m%d_%H%M%S').txt"
    {
        echo "LOG ANALYSIS REPORT"
        echo "Generated: $(date)"
        echo "File: $log_file"
        echo "Total lines: $total_lines"
        echo "ERROR count: $error_count"
        echo "WARNING count: $warning_count"
        echo ""
        echo "--- ERROR entries ---"
        grep -i "error" "$log_file" 2>/dev/null || echo "(none)"
        echo ""
        echo "--- WARNING entries ---"
        grep -i "warning" "$log_file" 2>/dev/null || echo "(none)"
    } > "$report_file"

    echo ""
    echo "Report saved: $report_file"
}

while true; do
    echo ""
    echo "===== LOG ANALYZER ====="
    echo "1. Analyze a log file"
    echo "2. Exit to Main Menu"
    read -p "Choice: " lchoice
    case "$lchoice" in
        1) analyze_log ;;
        2) break ;;
        *) echo "Invalid choice." ;;
    esac
done
