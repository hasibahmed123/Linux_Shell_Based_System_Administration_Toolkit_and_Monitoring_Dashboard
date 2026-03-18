# Linux Shell-Based System Administration Toolkit

## Overview
A collection of bash scripts for Linux system administration tasks:
- **User Monitoring**: Track active/logged-in users.
- **Disk Cleanup**: Automate cleanup of temp files, logs, caches.
- **Backup Scheduling**: Rsync-based backups with logging.
- **Health Checks**: Monitor CPU, memory, disk usage.

## Quick Start
1. Clone/download this repo.
2. Make executable: `chmod +x run.sh toolkit.sh scripts/*.sh`
3. Run: `./run.sh` or `./toolkit.sh`

## Features & Usage

### 1. User Monitoring (`scripts/user_monitor.sh`)
```bash
./scripts/user_monitor.sh
```
- Shows `who`, `w`, recent logins.

### 2. Disk Cleanup (`scripts/disk_cleanup.sh`)
```bash
./scripts/disk_cleanup.sh [dry-run]
```
- Cleans /tmp, /var/log old files, apt cache (dry-run flag tests).

### 3. Backup (`scripts/backup.sh`)
```bash
./scripts/backup.sh /source/dir /backup/dir
```
- Rsync with --delete, log to ~/backup.log.
- Schedule via cron: `0 2 * * * /path/to/scripts/backup.sh /home /backup`

### 4. Health Check (`scripts/health_check.sh`)
```bash
./scripts/health_check.sh
```
- CPU/memory/disk stats, alerts if high.

### 5. Process Killer (`scripts/process_killer.sh`)
```bash
./scripts/process_killer.sh
```
- Interactive kill high CPU processes.

### 6. Service Manager (`scripts/service_manager.sh`)
```bash
./scripts/service_manager.sh
```
- systemd services: list/start/stop/restart.

### 7. Network Monitor (`scripts/network_monitor.sh`)
```bash
./scripts/network_monitor.sh
```
- Interfaces, connections, stats.

### 8. Update Checker (`scripts/update_checker.sh`)
```bash
./scripts/update_checker.sh
```
- List available package updates (apt/yum/dnf).

### 9. System Monitor Dashboard (`scripts/system_monitor.sh`)
```bash
./scripts/system_monitor.sh live     # Animated full dashboard
./scripts/system_monitor.sh live --log metrics.csv
./scripts/system_monitor.sh cpu      # Single metric
./scripts/system_monitor.sh help
```
- **Live Dashboard**: Real-time CPU/Mem/Disk/Net/Load/Temp +15 metrics (battery, GPU, zombies, TCP, entropy), progress bars, sparklines, high-usage alerts/beeps, CSV logging.
- Single commands: cpu, mem, disk, net, proc, battery, gpu, zombies, etc.
- Windows/WSL: Double-click `run.bat` for live dashboard.

### Main Menu (`toolkit.sh`)
Interactive menu to run all tools (now includes System Monitor).

## Cron Examples
```
# Daily cleanup 1AM
0 1 * * * /path/to/scripts/disk_cleanup.sh

# Weekly backup Sunday 3AM
0 3 * * 0 /path/to/scripts/backup.sh /important /backup

# Hourly health check
5 * * * * /path/to/scripts/health_check.sh | mail -s "Health" admin@example.com
```

## Requirements
- Bash, coreutils, rsync (most distros have them).
- Root for some cleanup/backup (use sudo).

## Customization
Edit scripts for paths/thresholds.

# Mechanisms & Operation

## How It Works (Mechanisms)
1. **User Monitoring**: Uses `who`, `w`, `last`, `users` for real-time/historical data.
2. **Disk Cleanup**: `find` for age-based deletion (/tmp, logs); `apt-get clean`, `journalctl vacuum` for caches. Dry-run safe.
3. **Backup**: `rsync -avh --delete` for incremental, mirrored backups with stats/logs.
4. **Health Check**: `uptime`, `ps`, `free`, `df` parsed with alerts (load>5, CPU>80%).

**Menus**: Bash `case` statements for interactive CLI. Logs to ~/backup_*.log.

## Operation Guide
- **Standalone**: `./scripts/<script>.sh [args]`
- **Launcher**: `./run.sh` (Linux) or `run.bat` (Windows+GitBash/WSL)
- **Main Menu**: `./toolkit.sh` - loops until exit.
- **Cron**: Edit paths in README cron examples.
- **Root Privs**: `sudo` for cleanup/backups affecting /var.
- **Test**: `disk_cleanup.sh true` (dry-run), `health_check.sh`.

Customize thresholds/paths in scripts.

# License
MIT
