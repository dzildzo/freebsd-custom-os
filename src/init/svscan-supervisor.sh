#!/bin/sh
# runit daemon with supervision - FreeBSD/NetBSD hybrid
# svscanboot replacement with auto-restart

exec 2>&1

SV_DIR="/var/service"
LOG_DIR="/var/log/services"
PID_FILE="/var/run/svscan.pid"

mkdir -p "${SV_DIR}" "${LOG_DIR}"

# Supervised service runner
run_sv() {
    local svc="$1"
    local run_script="${SV_DIR}/${svc}/run"
    local log_file="${LOG_DIR}/${svc}.log"
    
    [ -x "$run_script" ] || return 1
    
    while true; do
        echo "$(date) Starting $svc..." >> "$log_file"
        "$run_script" >> "$log_file" 2>&1
        echo "$(date) $svc exited, restarting..." >> "$log_file"
        sleep 5
    done &
}

# Monitor and restart services
supervise() {
    while [ -d "${SV_DIR}" ]; do
        for svc_dir in "${SV_DIR}"/*/ ; do
            svc=$(basename "$svc_dir")
            if [ -x "${svc_dir}/run" ] && ! pgrep -f "run.*${svc}" >/dev/null 2>&1; then
                run_sv "$svc"
            fi
        done
        sleep 10
    done
}

# Start all enabled services
supervise &
echo $! > "${PID_FILE}"

# Signal handler
trap 'kill $(cat ${PID_FILE}) 2>/dev/null; exit 0' TERM INT

wait