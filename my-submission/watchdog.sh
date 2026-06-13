#!/bin/bash

# Watchdog Script: Real-time monitoring for dangerous code patterns
# Monitors a directory for new/modified .sh and .env files
# Sends alerts when suspicious patterns are detected

TARGET_DIR="${1:-.}"
LOG_FILE="./watchdog.log"
WATCH_INTERVAL=5  # Check every 5 seconds

# Create log file with timestamp
{
    echo "[$(date +"%Y-%m-%d %H:%M:%S")] [INFO] Watchdog started monitoring: $TARGET_DIR"
} >> "$LOG_FILE"

echo "[*] Watchdog active on: $TARGET_DIR (interval: ${WATCH_INTERVAL}s)"
echo "[*] Press Ctrl+C to stop"
echo ""

# Keep track of already-scanned files
declare -A SCANNED_FILES

while true; do
    # Find all recently modified .sh files
    for FILE in $(find "$TARGET_DIR" -type f -name "*.sh" -mmin -${WATCH_INTERVAL} 2>/dev/null); do
        FILE_HASH="$(md5sum "$FILE" 2>/dev/null | awk '{print $1}')"
        
        # Only scan if file is new or changed
        if [[ "${SCANNED_FILES[$FILE]}" != "$FILE_HASH" ]]; then
            SCANNED_FILES[$FILE]="$FILE_HASH"
            
            # Check for destructive patterns
            if grep -E -q "rm -rf|mkfs|shutdown|reboot" "$FILE"; then
                ALERT="[ALERT] Destructive command in $FILE"
                echo "$ALERT"
                echo "[$(date +"%Y-%m-%d %H:%M:%S")] $ALERT" >> "$LOG_FILE"
            fi
            
            # Check for suspicious downloads
            if grep -E -q "(curl|wget).*\|.*(sh|bash)" "$FILE"; then
                ALERT="[ALERT] Dangerous pipe detected in $FILE"
                echo "$ALERT"
                echo "[$(date +"%Y-%m-%d %H:%M:%S")] $ALERT" >> "$LOG_FILE"
            fi
        fi
    done
    
    # Monitor .env files for exposed secrets
    for ENVFILE in $(find "$TARGET_DIR" -type f -name ".env*" ! -name "*.sanitized" 2>/dev/null); do
        if grep -E -q "PASSWORD|SECRET|TOKEN|API_KEY|PRIVATE_KEY" "$ENVFILE"; then
            ALERT="[ALERT] Sensitive data in environment file: $ENVFILE"
            echo "$ALERT"
            echo "[$(date +"%Y-%m-%d %H:%M:%S")] $ALERT" >> "$LOG_FILE"
        fi
    done
    
    sleep "$WATCH_INTERVAL"
done
