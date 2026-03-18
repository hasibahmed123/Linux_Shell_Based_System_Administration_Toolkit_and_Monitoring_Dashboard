#!/bin/bash

# Network Monitor - Interfaces, connections, speed

echo "=== Network Monitor ==="

echo "1. Interfaces:"
ip addr show | grep -E '^[0-9]:'

echo -e "\n2. Active Connections (top 10):"
ss -tuln | head -11

echo -e "\n3. Listening Ports:"
ss -tlnp | grep LISTEN

echo -e "\n4. Network Stats:"
cat /proc/net/dev | grep -v '^ *lo' | awk '{print $1 ": " $2 " in, " $10 " out"}'
