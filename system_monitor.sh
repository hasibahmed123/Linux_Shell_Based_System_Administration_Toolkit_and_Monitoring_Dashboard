#!/bin/bash

# Linux System Monitoring Tool - ENHANCED EDITION
# Usage: ./main.sh [option] [--log file.csv]
# Options: cpu, mem, disk, net, proc, load, temp, battery, swap, uptime, users, io, zombies, inodes, gpu, tcp, entropy, interrupts, live, all, help

show_help() {
    echo "Linux System Monitoring CLI Tool - Enhanced"
    echo "Usage: $0 [cpu|mem|disk|net|proc|load|temp|battery|swap|uptime|users|io|zombies|inodes|gpu|tcp|entropy|interrupts|live|all|help] [--log file.csv]"
    echo "  New: battery, swap, uptime, users, io, zombies, inodes, gpu, tcp, entropy, interrupts"
    echo "  live/all - Animated dashboard with history sparklines & alerts"
    echo "  --log FILE - Log metrics to CSV"
}

# Existing functions (unchanged)...
show_cpu() {
    echo "=== CPU Usage ==="
    top -bn1 | grep "Cpu(s)" | awk '{print "User: " $2\", Nice: " $3\", Sys: " $4\", Idle: " $5"%"}'
    echo "CPU Cores: $(nproc)"
}

show_mem() {
    echo "=== Memory Usage ==="
    free -h | awk 'NR==2{printf "Total: %s\\nUsed: %s (%.1f%%)\\nFree: %s\\n", $2,$3,$3*100/$2,$4}'
}

show_disk() {
    echo "=== Disk Usage ==="
    df -h | awk '$NF=="/"{printf "%s: Used %s (%.1f%%) of %s\\n", $NF, $3, $3*100/$2, $2}'
}

show_net() {
    echo "=== Network Stats ==="
    echo "Interfaces:"
    ip -s link show | grep -E '^[0-9]' | cut -d: -f2 | awk '{print $1}' | head -5
    echo ""
    echo "Total RX/TX (last 60s):"
    sar -n DEV 1 60 | tail -n 1 | awk '{print "RX: " $5 " KB/s, TX: " $6 " KB/s"}' 2>/dev/null || echo "Install sysstat for detailed net stats"
}

show_proc() {
    echo "=== Top 10 Processes by CPU ==="
    ps aux --sort=-%cpu | head -11 | awk '{printf "%-8s %-8s %s\\n", $3"%", $4"%", $11}'
}

show_load() {
    echo "=== Load Average (1/5/15 min) ==="
    uptime | awk -F'load average:' '{print $2}'
}

show_temp() {
    echo "=== CPU Temperature ==="
    if command -v sensors >/dev/null; then
        sensors | grep -i 'core' | head -5
    elif [[ -f /sys/class/thermal/thermal_zone0/temp ]]; then
        temp=$(( $(cat /sys/class/thermal/thermal_zone0/temp) / 1000 ))°C
        echo "CPU Temp: $temp"
    else
        echo "Temperature not available (install lm-sensors)"
    fi
}

# New functions
show_battery() {
    echo "=== Battery Status ==="
    if [[ -d /sys/class/power_supply/BAT* ]]; then
        for bat in /sys/class/power_supply/BAT*; do
            name=$(basename $bat)
            capacity=$(cat $bat/capacity 2>/dev/null || echo N/A)
            status=$(cat $bat/status 2>/dev/null || echo Unknown)
            echo "$name: $capacity% ($status)"
        done
    else
        echo "No battery detected"
    fi
}

show_swap() {
    echo "=== Swap Usage ==="
    free -h | awk 'NR==3{printf "Used: %s (%.1f%%) of %s\\n", $3, $3*100/$2, $2}'
}

show_uptime() {
    echo "=== System Uptime ==="
    uptime -p
}

show_users() {
    echo "=== Logged Users ==="
    who | wc -l | tr -d ' ' ; echo " users"
    w | head -4
}

show_io() {
    echo "=== I/O Stats ==="
    if command -v iostat >/dev/null; then
        iostat -d 1 2 | tail -n +4 | head -3
    else
        vmstat 1 2 | tail -1 | awk '{print "IO/s: r" $13 " w"$14}'
    fi || echo "Install sysstat for iostat"
}

show_zombies() {
    echo "=== Zombie Processes ==="
    zombies=$(ps aux | awk '$8 ~ /Z/ {count++} END {print count+0}')
    echo "$zombies zombies"
    ps aux | awk '$8 ~ /Z/ {print $2, $11}' | head -5
}

show_inodes() {
    echo "=== Filesystem Inodes ==="
    df -i / | awk 'NR==2{printf "Used: %s (%.1f%%)\\n", $3, $3*100/$2}'
}

show_gpu() {
    echo "=== GPU Usage ==="
    if command -v nvidia-smi >/dev/null; then
        nvidia-smi --query-gpu=utilization.gpu --format=csv,noheader,nounits | head -1
    else
        echo "NVIDIA GPU not detected"
    fi
}

show_tcp() {
    echo "=== TCP Connections ==="
    netstat -an | grep -i established | wc -l ; echo " ESTABLISHED"
}

show_entropy() {
    echo "=== Entropy Pool ==="
    cat /proc/sys/kernel/random/entropy_avail 2>/dev/null || echo "N/A"
}

show_interrupts() {
    echo "=== Interrupts (top 5) ==="
    head -5 /proc/interrupts | awk '{print $1, $NF}'
}

# Color codes
RED=$(tput setaf 1)
GREEN=$(tput setaf 2)
YELLOW=$(tput setaf 3)
BLUE=$(tput setaf 4)
MAGENTA=$(tput setaf 5)
CYAN=$(tput setaf 6)
BOLD=$(tput bold)
RESET=$(tput sgr0)

# Progress bar
progress_bar() {
    local percent=$1 max_width=30
    local filled=$(( percent * max_width / 100 ))
    local empty=$(( max_width - filled ))
    local bar=""
    for ((i=0; i<filled; i++)); do bar+="#"; done
    for ((i=0; i<empty; i++)); do bar+="-"; done
    
    if (( percent < 50 )); then color="$GREEN"; 
    elif (( percent < 80 )); then color="$YELLOW";
    else color="$RED"; fi
    
    printf "${color}%3d%% [${bar}]${RESET}\n" "$percent"
}

# Alert
alert() {
    if (( $1 > 80 )); then
        printf "${RED}${BOLD}⚠️  ALERT: %s HIGH (%.0f%%)!${RESET}\n" "$2" "$1"
        printf '\a'  # beep
    fi
}

# Sparkline (simple ASCII history, 10 samples)
sparkline() {
    local history=("${@:1:10}")
    local line=""
    local min=100 max=0
    for val in "${history[@]}"; do
        (( val < min )) && min=$val
        (( val > max )) && max=$val
    done
    for val in "${history[@]}"; do
        local h=$(( (val - min) * 10 / (max - min + 1) ))
        line+="▁▂▃▄▅▆▇█▉"{$h:0:1}
    done
    echo "$line"
}

# History buffers (global)
declare -a cpu_hist=() mem_hist=() disk_hist=() load_hist=() swap_hist=()

add_history() {
    cpu_hist+=($1); (( ${#cpu_hist[@]} > 10 )) && cpu_hist=(${cpu_hist[@]:1})
    mem_hist+=($2); (( ${#mem_hist[@]} > 10 )) && mem_hist=(${mem_hist[@]:1})
    disk_hist+=($3); (( ${#disk_hist[@]} > 10 )) && disk_hist=(${disk_hist[@]:1})
    load_hist+=($4); (( ${#load_hist[@]} > 10 )) && load_hist=(${load_hist[@]:1})
    swap_hist+=($5); (( ${#swap_hist[@]} > 10 )) && swap_hist=(${swap_hist[@]:1})
}

# Logging
log_data() {
    if [[ -n $LOG_FILE ]]; then
        printf '%s,%.0f,%.0f,%.0f,%.0f,%.0f,%.0f\n' "$(date +%s)" "$1" "$2" "$3" "$4" "$5" "$6" >> "$LOG_FILE"
    fi
}

get_temp() {
    if command -v sensors >/dev/null 2>&1; then
        sensors | grep -i 'core' | awk '{sum+=$3} END {if (sum>0) print int(sum/NR); else print -1}' | sed 's/°C//'
    elif [[ -f /sys/class/thermal/thermal_zone0/temp ]]; then
        echo $(( $(cat /sys/class/thermal/thermal_zone0/temp) / 1000 ))
    else
        echo -1
    fi
}

net_rx_prev=0 net_tx_prev=0
show_net_live() {
    local rx=0 tx=0
    read rx tx < <(awk '/eth|wlan|lo:/ {rx+=$2/1024; tx+=$10/1024} END {print rx " " tx}' /proc/net/dev 2>/dev/null || echo "0 0")
    if (( net_rx_prev > 0 )); then
        delta_rx=$(echo "scale=1; ($rx - $net_rx_prev)" | bc -l 2>/dev/null || echo 0)
        delta_tx=$(echo "scale=1; ($tx - $net_tx_prev)" | bc -l 2>/dev/null || echo 0)
        printf "Net: ↓%.1f ↑%.1f KB/s | TCP: %s\n" "$delta_rx" "$delta_tx" "$(show_tcp | head -1)"
    fi
    net_rx_prev=$rx
    net_tx_prev=$tx
}

# Enhanced Live Dashboard
show_live() {
    LOG_FILE=""
    if [[ $1 == "--log"* ]]; then LOG_FILE=${1#--log }; fi
    [[ -n $LOG_FILE ]] && echo "Logging to $LOG_FILE"

    trap 'echo -e "\n${RESET}Exiting... $([[ -n $LOG_FILE ]] && echo "Log saved to $LOG_FILE")"; exit 0' INT TERM
    
    while true; do
        clear
        local timestamp=$(date '+%Y-%m-%d %H:%M:%S')
        echo "${BLUE}${BOLD}=== Linux System Monitor - Enhanced Live Dashboard ($timestamp) ===${RESET}"
        echo "${CYAN}Press 'q' to quit (Ctrl+C)${RESET}   Log: ${LOG_FILE:-disabled}"

        # Core Metrics
        local cpu_idle=$(top -bn1 | grep "Cpu(s)" | awk '{print 100.0 - $8}')
        local cpu_use=$(echo "100 - $cpu_idle" | bc -l 2>/dev/null || echo 0)
        local mem_used=$(free | awk 'NR==2{printf "%.0f", $3*100/$2}')
        local disk_used=$(df / | awk 'NR==2{printf "%.0f", $3*100/$2}')
        local swap_used=$(free | awk 'NR==3{printf "%.0f", $3*100/$2}')
        local cores=$(nproc)
        local load1=$(uptime | awk -F'load average:' '{print $2}' | awk '{print $1}' | cut -d, -f1)
        local load_pct=$(echo "scale=0; $load1 / $cores * 100" | bc -l 2>/dev/null || echo 0)
        local temp=$(get_temp)

        # History & Sparklines
        add_history $cpu_use $mem_used $disk_used $load_pct $swap_used $temp
        echo ""
        echo "${MAGENTA}History Sparklines (last 10 updates):${RESET}"
        [[ ${#cpu_hist[@]} -gt 1 ]] && echo "CPU:  $(sparkline ${cpu_hist[@]})"
        [[ ${#mem_hist[@]} -gt 1 ]] && echo "Mem:  $(sparkline ${mem_hist[@]})"
        [[ ${#disk_hist[@]} -gt 1 ]] && echo "Disk: $(sparkline ${disk_hist[@]})"
        [[ ${#load_hist[@]} -gt 1 ]] && echo "Load: $(sparkline ${load_hist[@]})"
        [[ ${#swap_hist[@]} -gt 1 ]] && echo "Swap: $(sparkline ${swap_hist[@]})"

        # Progress Bars & Alerts
        echo ""
        echo "${BLUE}Metrics:${RESET}"
        progress_bar $cpu_use; alert $cpu_use "CPU"
        echo -n "Mem: "; progress_bar $mem_used; alert $mem_used "Memory"
        echo -n "Disk: "; progress_bar $disk_used; alert $disk_used "Disk"
        echo -n "Swap: "; progress_bar $swap_used; alert $swap_used "Swap"
        echo -n "Load: "; progress_bar $load_pct; alert $load_pct "Load"

        if (( temp > 0 )); then
            local temp_pct=$(( (temp-30)*100 / 70 ))
            echo -n "Temp: "; progress_bar $temp_pct; echo "  $temp°C"
        else
            echo "Temp: N/A"
        fi

        # Quick Stats
        echo ""
        echo "${YELLOW}Quick Stats:${RESET}"
        show_net_live
        echo "Uptime: $(show_uptime | head -1)"
        echo "Users: $(show_users | head -1)"
        [[ $temp -gt 0 ]] && echo "GPU: $(show_gpu)"
        echo "Zombies: $(show_zombies | head -1)"

        # Log
        log_data $cpu_use $mem_used $disk_used $load_pct $swap_used $temp

        echo ""
        echo "Updating in 3s... ${CYAN}Press 'q'${RESET}"
        
        read -t 3 -n 1 input 2>/dev/null
        [[ "$input" == "q" || "$input" == "Q" ]] && break
    done
    echo "${RESET}Goodbye!"
}

# Parse args
OPTION=${1:-live}
shift
case "$OPTION" in
    --log)
        # For single modes, but live handles it
        ;;
    cpu) show_cpu ;;
    mem) show_mem ;;
    disk) show_disk ;;
    net) show_net ;;
    proc) show_proc ;;
    load) show_load ;;
    temp) show_temp ;;
    battery) show_battery ;;
    swap) show_swap ;;
    uptime) show_uptime ;;
    users) show_users ;;
    io) show_io ;;
    zombies) show_zombies ;;
    inodes) show_inodes ;;
    gpu) show_gpu ;;
    tcp) show_tcp ;;
    entropy) show_entropy ;;
    interrupts) show_interrupts ;;
    live|all)
        show_live "$@"
        ;;
    help|*) show_help ;;
esac

