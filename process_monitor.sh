#!/bin/bash
# Module 3: Process, Service and Disk Analysis
# SECSE002 - Linux Admin Toolkit

REPORT_DIR="$HOME/Linux_Admin_Toolkit/reports"
mkdir -p "$REPORT_DIR"
DISK_THRESHOLD=80

# Part A: Process monitoring
show_top_processes() {
    echo "===== TOP 5 CPU-CONSUMING PROCESSES ====="
    printf "%-8s %-10s %-20s %-6s %-6s\n" "PID" "USER" "COMMAND" "CPU%" "MEM%"
    ps aux --sort=-%cpu | awk 'NR>1 && NR<=6 {printf "%-8s %-10s %-20s %-6s %-6s\n", $2, $1, $11, $3, $4}'
}

search_process() {
    read -p "Enter process name to search: " pname
    if [ -z "$pname" ]; then
        echo "ERROR: No process name provided."
        return 1
    fi

    local results
    results=$(ps aux | grep -i "$pname" | grep -v grep)

    if [ -z "$results" ]; then
        echo "Process '$pname' NOT FOUND."
        return 1
    else
        echo "Process '$pname' found:"
        echo "$results"
    fi
}

# Part B: Service monitoring
check_service() {
    read -p "Enter service name (e.g., ssh, cron, docker): " sname
    if [ -z "$sname" ]; then
        echo "ERROR: No service name provided."
        return 1
    fi

    if command -v systemctl >/dev/null 2>&1; then
        local status
        status=$(systemctl is-active "$sname" 2>/dev/null)
        if [ "$status" = "active" ]; then
            echo "Service '$sname': ACTIVE"
        elif [ "$status" = "inactive" ]; then
            echo "Service '$sname': INACTIVE"
        elif [ "$status" = "failed" ]; then
            echo "Service '$sname': FAILED"
        elif systemctl list-unit-files 2>/dev/null | grep -q "^${sname}"; then
            echo "Service '$sname': STATUS=$status"
        else
            echo "Service '$sname': NOT AVAILABLE (not installed)"
        fi
    else
        # Fallback for WSL/no systemctl
        if pgrep -x "$sname" >/dev/null 2>&1; then
            echo "Process '$sname' is running (via pgrep, systemctl not available)."
        else
            echo "Service '$sname': UNAVAILABLE (systemctl not present; pgrep found nothing)"
        fi
    fi
}

# Part C: Disk analysis
disk_analysis() {
    echo "===== DISK UTILIZATION ====="
    df -h / | awk 'NR==1 || NR==2'

    local used_pct
    used_pct=$(df / | awk 'NR==2 {gsub(/%/,""); print $5}')

    if [ "$used_pct" -ge "$DISK_THRESHOLD" ]; then
        echo "WARNING: Disk usage ${used_pct}% exceeds ${DISK_THRESHOLD}% threshold!"
    else
        echo "Disk usage ${used_pct}% is within safe limits."
    fi

    read -p "Enter directory to analyze [default: ~/Linux_Admin_Toolkit/sample_data]: " target
    target="${target:-$HOME/Linux_Admin_Toolkit/sample_data}"

    if [ ! -d "$target" ]; then
        echo "ERROR: Directory '$target' not found."
        return 1
    fi

    echo ""
    echo "===== TOP 5 LARGEST FILES IN $target ====="
    find "$target" -type f -exec du -h {} + 2>/dev/null | sort -rh | head -5

    echo ""
    echo "===== DIRECTORY SIZE ====="
    du -sh "$target" 2>/dev/null
}

# Generate analysis report
generate_report() {
    local report="$REPORT_DIR/system_analysis_$(date '+%Y%m%d_%H%M%S').txt"
    {
        echo "SYSTEM ANALYSIS REPORT"
        echo "Generated: $(date)"
        echo ""
        echo "=== TOP 5 CPU PROCESSES ==="
        ps aux --sort=-%cpu | head -6
        echo ""
        echo "=== DISK USAGE ==="
        df -h /
        echo ""
        echo "=== SYSTEM INFO ==="
        uname -a
        uptime
    } > "$report"
    echo "Report saved: $report"
}

# Main menu
while true; do
    echo ""
    echo "===== PROCESS / SERVICE / DISK MODULE ====="
    echo "1. Show Top 5 Processes"
    echo "2. Search Process by Name"
    echo "3. Check Service Status"
    echo "4. Disk Analysis"
    echo "5. Generate Analysis Report"
    echo "6. Back to Main Menu"
    read -p "Choice: " pchoice
    case "$pchoice" in
        1) show_top_processes ;;
        2) search_process ;;
        3) check_service ;;
        4) disk_analysis ;;
        5) generate_report ;;
        6) break ;;
        *) echo "Invalid choice." ;;
    esac
done
