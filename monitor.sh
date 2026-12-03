#!/bin/bash
# Module 2A: Live System Monitoring Dashboard
# SECSE002 - Linux Admin Toolkit

CPU_THRESHOLD=80
MEM_THRESHOLD=80
DISK_THRESHOLD=80

# Get real CPU utilization from /proc/stat (not load average)
get_cpu_usage() {
    local cpu1 cpu2
    cpu1=$(grep '^cpu ' /proc/stat)
    sleep 1
    cpu2=$(grep '^cpu ' /proc/stat)

    local user1 nice1 sys1 idle1 iow1 irq1 sirq1 steal1
    local user2 nice2 sys2 idle2 iow2 irq2 sirq2 steal2

    read -r _ user1 nice1 sys1 idle1 iow1 irq1 sirq1 steal1 _ <<< "$cpu1"
    read -r _ user2 nice2 sys2 idle2 iow2 irq2 sirq2 steal2 _ <<< "$cpu2"

    local idle_diff=$(( (idle2 - idle1) + (iow2 - iow1) ))
    local total1=$((user1+nice1+sys1+idle1+iow1+irq1+sirq1+steal1))
    local total2=$((user2+nice2+sys2+idle2+iow2+irq2+sirq2+steal2))
    local total_diff=$((total2 - total1))

    if [ "$total_diff" -eq 0 ]; then
        echo "0"
        return
    fi

    echo $(( 100 * (total_diff - idle_diff) / total_diff ))
}

get_mem_usage() {
    free | awk 'NR==2 {printf "%.0f", $3/$2*100}'
}

get_disk_usage() {
    df / | awk 'NR==2 {gsub(/%/,""); print $5}'
}

get_uptime_pretty() {
    uptime -p 2>/dev/null || uptime | sed 's/.*up //;s/,.*//'
}

show_dashboard() {
    clear
    local cpu mem disk
    cpu=$(get_cpu_usage)
    mem=$(get_mem_usage)
    disk=$(get_disk_usage)

    local mem_line disk_line
    mem_line=$(free -h | awk 'NR==2 {printf "Total:%s  Used:%s  Free:%s", $2, $3, $4}')
    disk_line=$(df -h / | awk 'NR==2 {printf "Total:%s  Used:%s  Free:%s", $2, $3, $4}')

    echo "========================================="
    echo "        LINUX SYSTEM MONITOR"
    echo "========================================="
    printf "%-12s : %s\n" "Hostname" "$(hostname)"
    printf "%-12s : %s\n" "Kernel" "$(uname -r)"
    printf "%-12s : %s\n" "Uptime" "$(get_uptime_pretty)"
    echo "-----------------------------------------"
    printf "%-12s : %s%%\n" "CPU Usage" "$cpu"
    printf "%-12s : %s\n" "Memory" "$mem_line"
    printf "%-12s : %s%%\n" "Memory Used" "$mem"
    printf "%-12s : %s\n" "Disk" "$disk_line"
    printf "%-12s : %s%%\n" "Disk Used" "$disk"
    echo "-----------------------------------------"

    local status="NORMAL"
    local warnings=""
    [ "$cpu" -ge "$CPU_THRESHOLD" ] && { status="WARNING"; warnings+="HIGH_CPU "; }
    [ "$mem" -ge "$MEM_THRESHOLD" ] && { status="WARNING"; warnings+="HIGH_MEM "; }
    [ "$disk" -ge "$DISK_THRESHOLD" ] && { status="WARNING"; warnings+="HIGH_DISK "; }

    printf "%-12s : %s\n" "Status" "$status"
    if [ -n "$warnings" ]; then
        echo "Warnings: $warnings"
        echo "(Thresholds: CPU>=${CPU_THRESHOLD}% MEM>=${MEM_THRESHOLD}% DISK>=${DISK_THRESHOLD}%)"
    fi
    echo "========================================="
}

save_report() {
    local report="$HOME/Linux_Admin_Toolkit/reports/dashboard_$(date '+%Y%m%d_%H%M%S').txt"
    {
        echo "DASHBOARD SNAPSHOT - $(date)"
        echo "Hostname: $(hostname)"
        echo "Kernel: $(uname -r)"
        echo "Uptime: $(get_uptime_pretty)"
        echo "CPU Usage: $(get_cpu_usage)%"
        echo "Memory Usage: $(get_mem_usage)%"
        free -h
        echo ""
        echo "Disk Usage: $(get_disk_usage)%"
        df -h /
    } > "$report"
    echo "Report saved: $report"
}

while true; do
    show_dashboard
    echo ""
    echo "1) Refresh   2) Save Report   3) Exit to Main Menu"
    read -p "Choice: " mchoice
    case "$mchoice" in
        1) continue ;;
        2) save_report; read -p "Press Enter to continue..." ;;
        3) break ;;
        *) echo "Invalid choice." ;;
    esac
done
