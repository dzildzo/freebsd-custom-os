#!/bin/sh
# FreeBSD Service Management Wrapper v3 - Enhanced runit/systemd support
# Optimized for Radeon HD5650 + GNOME 50 on i3 M370

# Configuration
SV_DIR="/var/service"              
SYSTEMD_DIR="/etc/systemd/system"  
PARALLEL=2                       
SERVICE_LOG_DIR="/var/log/services"

# Initialize service directories
init_services() {
    mkdir -p "${SV_DIR}" "${SYSTEMD_DIR}" "${SERVICE_LOG_DIR}"
    [ -d "/usr/local/etc/init.d" ] || mkdir -p /usr/local/etc/init.d
    
    # Start runit daemon in background
    if [ -x "/usr/local/bin/svscanboot" ]; then
        /usr/local/bin/svscanboot &
    fi
}

# Start service from runit or systemd
start_service() {
    local svc="$1"
    
    # Try runit first (with logging)
    if [ -x "${SV_DIR}/${svc}/run" ]; then
        "${SV_DIR}/${svc}/run" >> "${SERVICE_LOG_DIR}/${svc}.log" 2>&1 &
        echo "Started ${svc} (runit)"
        return 0
    fi
    
    # Try systemd unit
    if [ -f "${SYSTEMD_DIR}/${svc}.service" ]; then
        grep -q "^ExecStart=" "${SYSTEMD_DIR}/${svc}.service" | \
            xargs -I{} sh -c "{}" 2>/dev/null &
        echo "Started ${svc} (systemd)"
        return 0
    fi
    
    # Fallback to rc.d
    service "$svc" start 2>/dev/null || true
}

# Stop service (from any system)
stop_service() {
    local svc="$1"
    
    # Try runit finish
    if [ -x "${SV_DIR}/${svc}/finish" ]; then
        "${SV_DIR}/${svc}/finish" 2>/dev/null || true
    fi
    
    # Kill process
    pkill -f "$svc" 2>/dev/null || true
    
    # Wine-specific cleanup
    if [ "$svc" = "wine-proton" ]; then
        wineserver -k 2>/dev/null || true
        pkill -f wine-server 2>/dev/null || true
    fi
    
    # rc.d fallback
    service "$svc" stop 2>/dev/null || true
}

# Status check
status_service() {
    pgrep -f "$1" >/dev/null 2>&1 && echo "active" || echo "inactive"
}

# GNOME startup sequence (optimized for i3 M370)
start_gnome_services() {
    echo "Loading Radeon HD5650 driver..."
    
    # Fast Radeon loading
    kldload -n radeonkms 2>/dev/null || kldload radeonkms 2>/dev/null || true
    kldload -n drm 2>/dev/null || kldload drm 2>/dev/null || true
    
    echo "Starting system services..."
    start_service "dbus"
    sleep 0.3
    
    start_service "avahi_daemon" 2>/dev/null || true
    sleep 0.3
    
    # Start wine-proton for gaming
    start_service "wine-proton" 2>/dev/null || true
    
    # Start GPU switcher (hybrid graphics)
    start_service "gpu-switch" 2>/dev/null || true
    
    # Start Wine cache warmer
    start_service "wine-cache" 2>/dev/null || true
    
    # Start power tuning daemon
    start_service "power-tune" 2>/dev/null || true
    
    # Start GDM (will launch GNOME)
    start_service "gdm"
    
    # Wait for gdm to be ready
    sleep 2
    
    # Start self-heal daemon
    [ -x "/usr/local/bin/self-heal-daemon.sh" ] && \
        /usr/local/bin/self-heal-daemon.sh &
    
    # Start instant NTP sync
    start_service "instant-ntp" 2>/dev/null || true
    
    # Start game profiler
    start_service "game-profiler" 2>/dev/null || true
    
    # Start ZeroTier gaming network
    start_service "zerotier-gaming" 2>/dev/null || true
    
    # Verify services
    pgrep -f "gdm" >/dev/null 2>&1 && echo "GNOME ready" || echo "GNOME starting..."
}

# runit sv command compatibility
sv_cmd() {
    case "$2" in
        start) start_service "$1" ;;
        stop) stop_service "$1" ;;
        status) status_service "$1" ;;
        restart) stop_service "$1"; sleep 1; start_service "$1" ;;
        *) echo "Usage: sv <service> {start|stop|status|restart}" ;;
    esac
}

# Main handler
case "$1" in
    --install)
        init_services
        echo "Service management layer installed"
        ;;
    
    --runit)
        shift
        sv_cmd "$@"
        ;;
    
    --is-system-running)
        [ -f /var/run/rc.running ] && echo "running" || echo "starting"
        ;;
    
    --graphical)
        start_gnome_services
        ;;
    
    --gnome)
        start_gnome_services
        ;;
    
    status)
        status_service "$2"
        ;;
    
    default)
        start_gnome_services
        ;;
    
    *)
        start_gnome_services
        ;;
esac