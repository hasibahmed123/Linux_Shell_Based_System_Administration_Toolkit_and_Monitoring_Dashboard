#!/bin/bash

# Disk Cleanup Automation
# Cleans temp files, old logs, package caches safely

DRY_RUN=${1:-false}
if [ "$DRY_RUN" = true ]; then
    FLAG="--dry-run"
    echo "=== DRY RUN: No changes will be made ==="
else
    FLAG=""
    echo "=== LIVE CLEANUP: Files will be DELETED ==="
    read -p "Confirm? (y/N): " confirm
    [ "$confirm" != "y" ] && exit 1
fi

# Clean /tmp older than 7 days
echo "Cleaning /tmp..."
find /tmp -type f -mtime +7 $FLAG -delete 2>/dev/null || true

# Old logs in /var/log
echo "Cleaning old logs..."
find /var/log -type f -name "*.log*" -mtime +30 $FLAG -delete 2>/dev/null || true

# APT cache (Debian/Ubuntu)
if command -v apt-get >/dev/null; then
    echo "Cleaning APT cache..."
    sudo apt-get clean $FLAG
    sudo apt-get autoremove $FLAG
fi

# Journal logs (systemd)
if command -v journalctl >/dev/null; then
    echo "Cleaning journal..."
    sudo journalctl --vacuum-time=30d $FLAG
fi

# Temp files in /var/tmp
find /var/tmp -type f -mtime +7 $FLAG -delete 2>/dev/null || true

echo "Cleanup complete. Use 'df -h' to check disk space."
