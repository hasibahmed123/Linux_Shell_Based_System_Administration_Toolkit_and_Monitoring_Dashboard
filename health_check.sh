#!/bin/bash

# System Health Check Script
# Monitors CPU, memory, disk, uptime

clear
echo "=== SYSTEM HEALTH CHECK ==="

echo -e "\n1. Uptime & Load Average:"
uptime

echo -e "\n2. CPU Usage (top 5 processes):"
ps aux --sort=-%cpu | head -6

echo -e "\n3. Memory Usage:"
free -h

echo -e "\n4. Disk Usage (critical >90%):"
df -h | awk 'NR==1 || $5+0 >= 90'

echo -e "\n5. Top Memory Processes:"
ps aux --sort=-%mem | head -6

# Alerts
LOAD=$(uptime | awk '{print $(NF)}' | cut -d, -f1)
if (( $(echo "$LOAD > 5" | bc -l) )); then
    echo "⚠️  HIGH LOAD ALERT: $LOAD"
fi

CPU_HIGH=$(top -bn1 | grep "Cpu(s)" | awk '{print $2}' | cut -d'%' -f1)
if [ ${CPU_HIGH:-0} -gt 80 ]; then
    echo "⚠️  HIGH CPU USAGE: ${CPU_HIGH}%"
fi

echo -e "\nHealth check complete. All good unless alerts shown."
