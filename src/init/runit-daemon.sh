#!/bin/sh
# runit-совместимый демон для Legacy FreeBSD
# Provides runit interface via svscanboot

SV_RUN_DIR="/var/service"
SV_LOG_DIR="/var/log/service"
PID_FILE="/var/run/svscanboot.pid"

mkdir -p "${SV_RUN_DIR}" "${SV_LOG_DIR}"

# Runit service directory structure
# Each service is a directory with run script

run_service() {
    local service_dir="$1"
    local service_name=$(basename "$service_dir")
    
    if [ -x "${service_dir}/run" ]; then
        "${service_dir}/run" 2>&1 >> "${SV_LOG_DIR}/${service_name}.log" &
        echo $! > "${service_dir}/${service_name}.pid"
    fi
}

# Main svscan loop
svscan_loop() {
    while [ -d "${SV_RUN_DIR}" ]; do
        for service_dir in "${SV_RUN_DIR}"/*/; do
            [ -d "$service_dir" ] || continue
            run_service "$service_dir"
        done
        sleep 5
    done
}

# Signal handlers
trap 'svscan_loop=0' TERM INT

svscan_loop &

echo $! > "${PID_FILE}"
wait