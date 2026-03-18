#!/bin/bash

# Backup Script using rsync
# Usage: ./backup.sh /source /dest

if [ $# -ne 2 ]; then
    echo "Usage: $0 <source_dir> <backup_dir>"
    exit 1
fi

SRC="$1"
DEST="$2"
LOG=~/backup_$(date +%Y%m%d_%H%M%S).log

if [ ! -d "$SRC" ]; then
    echo "Source $SRC not found!"
    exit 1
fi

mkdir -p "$DEST"

echo "Starting backup: $SRC -> $DEST"
echo "Log: $LOG"

rsync -avh --delete --stats --log-file="$LOG" "$SRC/" "$DEST/" 

if [ $? -eq 0 ]; then
    echo "Backup successful! Log: $LOG"
    echo "Size: $(du -sh "$DEST")"
else
    echo "Backup failed! Check $LOG"
    exit 1
fi
