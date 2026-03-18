#!/bin/bash

# Update Checker - Check for package updates

echo "=== System Updates Available ==="

if command -v apt >/dev/null; then
    sudo apt update
    apt list --upgradable 2>/dev/null | grep -v "Listing..."
elif command -v yum >/dev/null; then
    yum check-update
elif command -v dnf >/dev/null; then
    dnf check-update
else
    echo "Unsupported package manager."
fi

echo "Run 'apt upgrade' or equivalent to update."
