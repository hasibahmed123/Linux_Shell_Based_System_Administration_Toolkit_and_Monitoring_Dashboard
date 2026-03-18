#!/bin/bash

# User Monitoring Script
# Shows active users, who is logged in, recent logins

echo "=== Active Users (who) ==="
who

echo -e "\n=== Detailed User Info (w) ==="
w

echo -e "\n=== Last 10 Logins ==="
last -10

echo -e "\n=== Users with Login History ==="
users | tr ' ' '\n' | sort | uniq -c | sort -nr

echo -e "\nMonitoring complete."
