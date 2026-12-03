#!/bin/bash
# Module 5: Menu-Driven Administration Toolkit - Main Entry Point
# SECSE002 - Linux Admin Toolkit

TOOLKIT_HOME="$(cd "$(dirname "$0")" && pwd)"
cd "$TOOLKIT_HOME" || exit 1

# Verify all modules exist
for script in backup.sh monitor.sh log_analyzer.sh process_monitor.sh maintenance.sh; do
    if [ ! -f "$TOOLKIT_HOME/$script" ]; then
        echo "FATAL: Missing module $script"
        exit 1
    fi
done

show_menu() {
    echo ""
    echo "======== LINUX ADMINISTRATION TOOLKIT ========"
    echo "1. File Backup & Restoration"
    echo "2. System Monitoring Dashboard"
    echo "3. Log File Analysis"
    echo "4. Process, Service & Disk Analysis"
    echo "5. Automated System Maintenance"
    echo "6. View Generated Reports"
    echo "7. Exit"
    echo "=============================================="
}

view_reports() {
    echo ""
    echo "===== GENERATED REPORTS ====="
    echo "--- reports/ ---"
    ls -1 "$TOOLKIT_HOME/reports" 2>/dev/null || echo "(empty)"
    echo ""
    echo "--- logs/ ---"
    ls -1 "$TOOLKIT_HOME/logs" 2>/dev/null || echo "(empty)"
    echo ""
    echo "--- backups/ ---"
    ls -1 "$TOOLKIT_HOME/backups" 2>/dev/null || echo "(empty)"

    echo ""
    read -p "Open a file? (full path or Enter to skip): " fpath
    if [ -n "$fpath" ] && [ -f "$fpath" ]; then
        echo "----- Contents: $fpath -----"
        cat "$fpath"
    fi
}

while true; do
    show_menu
    read -p "Enter your choice: " choice

    case "$choice" in
        1)
            echo ""
            echo ">>> Launching Backup & Restore Module <<<"
            bash "$TOOLKIT_HOME/backup.sh"
            ;;
        2)
            bash "$TOOLKIT_HOME/monitor.sh"
            ;;
        3)
            bash "$TOOLKIT_HOME/log_analyzer.sh"
            ;;
        4)
            bash "$TOOLKIT_HOME/process_monitor.sh"
            ;;
        5)
            bash "$TOOLKIT_HOME/maintenance.sh"
            ;;
        6)
            view_reports
            ;;
        7)
            echo "Exiting toolkit. Goodbye!"
            exit 0
            ;;
        *)
            echo "Invalid choice! Please enter a number between 1 and 7."
            ;;
    esac

    echo ""
    echo "Returning to main menu..."
    sleep 1
done
