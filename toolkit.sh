#!/bin/bash

# Main Toolkit Menu

clear
echo "=== SysAdmin Toolkit Menu ==="
echo "1) User Monitoring"
echo "2) Disk Cleanup Automation"
echo "3) Backup (specify dirs)"
echo "4) System Health Check"
echo "5) Process Killer"
echo "6) Service Manager"
echo "7) Network Monitor"
echo "8) Update Checker"
echo "9) System Monitor Dashboard"
echo "10) Exit"

read -p "Select option: " opt

case $opt in
    1)
        echo "=== User Monitoring ==="
        ./scripts/user_monitor.sh
        read -p "Press Enter to continue..."
        ;;
    2)
        echo "=== Disk Cleanup ==="
        ./scripts/disk_cleanup.sh
        read -p "Press Enter..."
        ;;
    3)
        read -p "Source directory: " src
        read -p "Backup directory: " dest
        ./scripts/backup.sh "$src" "$dest"
        read -p "Press Enter..."
        ;;
    4)
        echo "=== Health Check ==="
        ./scripts/health_check.sh
        read -p "Press Enter..."
        ;;
    5)
        echo "=== Process Killer ==="
        ./scripts/process_killer.sh
        read -p "Press Enter..."
        ;;
    6)
        echo "=== Service Manager ==="
        ./scripts/service_manager.sh
        read -p "Press Enter..."
        ;;
    7)
        echo "=== Network Monitor ==="
        ./scripts/network_monitor.sh
        read -p "Press Enter..."
        ;;
    8)
        echo "=== Update Checker ==="
        ./scripts/update_checker.sh
        read -p "Press Enter..."
        ;;
    9)
        echo "=== System Monitor Dashboard ==="
        ./scripts/system_monitor.sh
        read -p "Press Enter to continue..."
        ;;
    10|q)
        echo "Goodbye!"
        exit 0
        ;;
    *)
        echo "Invalid option."
        sleep 1
        ;;
esac

./toolkit.sh
