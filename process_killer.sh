#!/bin/bash

# Process Killer - Kill high CPU/memory processes interactively

echo "=== Process Killer ==="
echo "High CPU Processes:"
ps aux --sort=-%cpu | head -10 | awk '{print NR " " $11 " " $2 " " $3 "%CPU " $4 "%MEM"}'

read -p "Kill process # (or q): " num
[ "$num" = "q" ] && exit 0

PID=$(ps aux --sort=-%cpu | head -10 | sed -n "${num}p" | awk '{print $2}')
[ -z "$PID" ] && echo "Invalid" && exit 1

echo "Killing PID $PID ($(ps -p $PID -o comm=)) ..."
kill -9 $PID
echo "Done."
