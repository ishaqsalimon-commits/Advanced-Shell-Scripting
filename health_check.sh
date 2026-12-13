
#!/bin/bash

# System Health Monitoring Script
# Author: System Administrator

# Configuration
LOG_FILE="/var/log/health_check.log"
CPU_THRESHOLD=90
MEM_THRESHOLD=90
DISK_THRESHOLD=90
EMAIL="admin@example.com"

# Get timestamp
DATE=$(date '+%Y-%m-%d %H:%M:%S')

# Create log directory/file if needed
touch "$LOG_FILE" 2>/dev/null

# Function for logging
log_message() {
    echo "[$DATE] $1" | tee -a "$LOG_FILE"
}

log_message "===== SYSTEM HEALTH CHECK ====="

# 1. CPU Usage
CPU_IDLE=$(top -bn1 | awk '/Cpu\(s\)/ {
    for(i=1;i<=NF;i++)
        if($i ~ /id,?/) {
            gsub(",", "", $(i-1))
            print $(i-1)
        }
}')

CPU_USAGE=$(awk "BEGIN {printf \"%.1f\", 100-$CPU_IDLE}")

log_message "CPU Usage: ${CPU_USAGE}%"

if awk "BEGIN {exit !($CPU_USAGE > $CPU_THRESHOLD)}"; then
    log_message "WARNING: High CPU usage detected!"
    echo "High CPU Usage: ${CPU_USAGE}%" |
        mail -s "CPU Alert" "$EMAIL"
fi

# 2. Memory Usage
MEM_USAGE=$(free | awk '/Mem:/ {
    printf "%.1f", ($3/$2)*100
}')

log_message "Memory Usage: ${MEM_USAGE}%"

if awk "BEGIN {exit !($MEM_USAGE > $MEM_THRESHOLD)}"; then
    log_message "WARNING: High memory usage!"
    echo "Memory usage is ${MEM_USAGE}%" |
        mail -s "Memory Alert" "$EMAIL"
fi

# 3. Disk Usage
DISK_USAGE=$(df -P / | awk 'NR==2 {gsub("%","",$5); print $5}')

log_message "Root Disk Usage: ${DISK_USAGE}%"

if (( DISK_USAGE > DISK_THRESHOLD )); then
    log_message "WARNING: Disk usage is high!"
    echo "Disk usage is ${DISK_USAGE}%" |
        mail -s "Disk Alert" "$EMAIL"
fi

# 4. Top 5 CPU-consuming processes
log_message "Top 5 Processes:"

ps -eo pid,ppid,cmd,%mem,%cpu --sort=-%cpu |
    head -n 6 | tee -a "$LOG_FILE"

# 5. System uptime
UPTIME=$(uptime -p)
log_message "System Uptime: $UPTIME"

log_message "===== HEALTH CHECK COMPLETED ====="
echo ""
