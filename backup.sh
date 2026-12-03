
#!/bin/bash
# Module 1: Backup and Restoration
# SECSE002 - Linux Admin Toolkit

BACKUP_DIR="$HOME/Linux_Admin_Toolkit/backups"
RESTORE_DIR="$HOME/Linux_Admin_Toolkit/restored"
LOG_FILE="$HOME/Linux_Admin_Toolkit/logs/backup_activity.log"

mkdir -p "$BACKUP_DIR" "$RESTORE_DIR" "$(dirname "$LOG_FILE")"

log_activity() {
    echo "$(date '+%Y-%m-%d %H:%M:%S') | $1 | $2" >> "$LOG_FILE"
}

create_backup() {
    read -p "Enter source directory path: " source_dir
    read -p "Enter backup destination [default: $BACKUP_DIR]: " dest_dir
    dest_dir="${dest_dir:-$BACKUP_DIR}"

    if [ ! -d "$source_dir" ]; then
        echo "ERROR: Source directory '$source_dir' does not exist!"
        log_activity "BACKUP" "FAILED - Source not found: $source_dir"
        return 1
    fi

    if [ ! -r "$source_dir" ]; then
        echo "ERROR: Source directory '$source_dir' is not readable!"
        log_activity "BACKUP" "FAILED - Source not readable: $source_dir"
        return 1
    fi

    mkdir -p "$dest_dir"
    if [ ! -d "$dest_dir" ]; then
        echo "ERROR: Cannot create destination '$dest_dir'"
        log_activity "BACKUP" "FAILED - Cannot create dest: $dest_dir"
        return 1
    fi

    local dir_name
    dir_name=$(basename "$source_dir")
    local timestamp
    timestamp=$(date '+%Y%m%d_%H%M%S')
    local archive_name="${dir_name}_${timestamp}.tar.gz"
    local archive_path="$dest_dir/$archive_name"

    echo "Creating archive..."
    if tar -czf "$archive_path" -C "$(dirname "$source_dir")" "$dir_name" 2>/dev/null; then
        local size
        size=$(du -h "$archive_path" | cut -f1)
        echo "----------------------------------------"
        echo "SUCCESS: Backup created"
        echo "Archive:   $archive_name"
        echo "Location:  $dest_dir"
        echo "Size:      $size"
        echo "Created:   $(date)"
        echo "----------------------------------------"
        log_activity "BACKUP" "SUCCESS - $archive_name"
    else
        echo "ERROR: Archive creation failed!"
        log_activity "BACKUP" "FAILED - tar error for $source_dir"
        return 1
    fi
}

restore_backup() {
    echo "Available backups in $BACKUP_DIR:"
    local archives
    archives=$(ls -1 "$BACKUP_DIR"/*.tar.gz 2>/dev/null)

    if [ -z "$archives" ]; then
        echo "No backups found in $BACKUP_DIR"
        return 1
    fi

    local i=1
    local arr=()
    while IFS= read -r file; do
        echo "  $i) $(basename "$file")"
        arr+=("$file")
        ((i++))
    done <<< "$archives"

    read -p "Select backup number to restore: " choice
    if ! [[ "$choice" =~ ^[0-9]+$ ]] || [ "$choice" -lt 1 ] || [ "$choice" -gt ${#arr[@]} ]; then
        echo "ERROR: Invalid selection!"
        return 1
    fi

    local archive="${arr[$((choice-1))]}"

    echo "Verifying archive integrity..."
    if ! gzip -t "$archive" 2>/dev/null; then
        echo "ERROR: Archive is corrupted!"
        log_activity "RESTORE" "FAILED - Corrupt archive: $(basename "$archive")"
        return 1
    fi

    read -p "Restore to [$RESTORE_DIR]: " target
    target="${target:-$RESTORE_DIR}"
    mkdir -p "$target"

    echo "Restoring..."
    if tar -xzf "$archive" -C "$target" 2>/dev/null; then
        echo "----------------------------------------"
        echo "SUCCESS: Archive restored"
        echo "Archive:    $(basename "$archive")"
        echo "Restored to: $target"
        echo "Files restored:"
        find "$target" -type f | head -20
        echo "----------------------------------------"
        log_activity "RESTORE" "SUCCESS - $(basename "$archive") to $target"
    else
        echo "ERROR: Restoration failed!"
        log_activity "RESTORE" "FAILED - extract error"
        return 1
    fi
}

view_log() {
    if [ -f "$LOG_FILE" ]; then
        echo "===== Backup Activity Log ====="
        cat "$LOG_FILE"
    else
        echo "No log file found yet."
    fi
}

while true; do
    echo ""
    echo "===== BACKUP & RESTORE MODULE ====="
    echo "1. Create Backup"
    echo "2. Restore Backup"
    echo "3. View Activity Log"
    echo "4. Back to Main Menu"
    read -p "Enter choice: " bchoice

    case "$bchoice" in
        1) create_backup ;;
        2) restore_backup ;;
        3) view_log ;;
        4) break ;;
        *) echo "Invalid choice! Try again." ;;
    esac
done
