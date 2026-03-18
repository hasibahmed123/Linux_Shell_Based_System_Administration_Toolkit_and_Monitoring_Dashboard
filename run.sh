#!/bin/bash

# Linux Shell-Based System Administration Toolkit Launcher

echo "=== Linux SysAdmin Toolkit ==="
echo "1) Launch Main Menu (toolkit.sh)"
echo "2) User Monitor"
echo "3) Disk Cleanup"
echo "4) Backup"
echo "5) Health Check"
echo "6) Process Killer"
echo "7) Service Manager"
echo "8) Network Monitor"
echo "9) Update Checker"
echo "10) System Monitor Dashboard"
echo "q) Quit"

read -p "Choose: " choice

case $choice in
    1) ./toolkit.sh ;;
    2) ./scripts/user_monitor.sh ;;
    3) ./scripts/disk_cleanup.sh ;;
    4) read -p "Source dir: " src; read -p "Backup dir: " dest; ./scripts/backup.sh "$src" "$dest" ;;
    5) ./scripts/health_check.sh ;;
    6) ./scripts/process_killer.sh ;;
    7) ./scripts/service_manager.sh ;;
    8) ./scripts/network_monitor.sh ;;
    9) ./scripts/update_checker.sh ;;
    10) ./scripts/system_monitor.sh ;;
    q|Q) exit 0 ;;
    *) echo "Invalid"; ./run.sh ;;
esac
