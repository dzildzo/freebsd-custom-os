#!/bin/sh
# Hybrid Init System for Legacy FreeBSD
# Combines FreeBSD rc.d + runit + systemd compatibility

set -e

SV_DIR="/var/service"
RC_CONF="/etc/rc.conf"
PID_DIR="/var/run/services"

# Load FreeBSD rc.conf environment
load_rc_config() {
    [ -f "$RC_CONF" ] && . "$RC_CONF"
}

# runit-style service runner
run_runit_service() {
    local svc="$1"
    local run_script="${SV_DIR}/${svc}/run"
    
    if [ -x "$run_script" ]; then
        echo "Starting ${svc} via runit..."
        "$run_script" &
        echo $! > "${PID_DIR}/${svc}.pid"
    elif [ -x "/usr/local/etc/init.d/${svc}" ]; then
        "/usr/local/etc/init.d/${svc}" start
    fi
}

# systemd-style service loader
run_systemd_service() {
    local svc="$1"
    local unit_file="/etc/systemd/system/${svc}.service"
    
    if [ -f "$unit_file" ]; then
        grep "^ExecStart=" "$unit_file" | cut -d'=' -f2- | sh -c &
    fi
}

# Main init sequence
main_init() {
    mkdir -p "$PID_DIR"
    
    # Load configuration
    load_rc_config
    
    # Start essential services in order
    run_runit_service "dbus"
    sleep 0.5
    
    run_runit_service "avahi_daemon"
    sleep 0.5
    
    # Load Radeon before GDM
    [ -z "$(kldstat | grep radeonkms)" ] && kldload radeonkms 2>/dev/null || true
    
    run_runit_service "gdm"
    
    # Mark system running
    touch /var/run/rc.running
}

# Handle commands
case "$1" in
    start) main_init ;;
    stop)
        for svc in dbus gdm avahi_daemon; do
            run_runit_service "$svc" stop 2>/dev/null || true
        done
        ;;
    status)
        for svc in dbus gdm; do
            pgrep -f "$svc" >/dev/null && echo "${svc}: active" || echo "${svc}: inactive"
        done
        ;;
    *) main_init ;;
esac