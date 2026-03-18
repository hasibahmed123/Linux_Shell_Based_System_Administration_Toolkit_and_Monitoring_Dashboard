#!/bin/bash

# Service Manager - List, start/stop/restart systemd services

echo "=== Service Manager ==="
echo "1) List running"
echo "2) List all"
echo "3) Start service"
echo "4) Stop service"
echo "5) Restart service"

read -p "Choose: " opt

case $opt in
    1) systemctl list-units --type=service --state=running ;;
    2) systemctl list-units --type=service ;;
    3) read -p "Service: " svc; sudo systemctl start $svc ;;
    4) read -p "Service: " svc; sudo systemctl stop $svc ;;
    5) read -p "Service: " svc; sudo systemctl restart $svc ;;
esac
