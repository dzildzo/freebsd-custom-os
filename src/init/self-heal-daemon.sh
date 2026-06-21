#!/bin/sh
# Self-healing init - Auto-recovers failed services
# This is the "game-changer" - NetBSD-style but with magic

exec 2>&1

HEAL_LOG="/var/log/heal.log"
HEAL_INTERVAL=30

heal_service() {
    local svc="$1"
    local run_script="/var/service/${svc}/run"
    local finish_script="/var/service/${svc}/finish"
    
    # Check if service is running
    if ! pgrep -f "$svc" >/dev/null 2>&1; then
        echo "$(date): Healing $svc..." >> "$HEAL_LOG"
        
        # Run finish to cleanup
        [ -x "$finish_script" ] && "$finish_script" 2>/dev/null
        
        # Restart
        [ -x "$run_script" ] && "$run_script" >> "$HEAL_LOG" 2>&1 &
    fi
}

# Heal all services
while true; do
    for svc in dbus gdm wine-proton power-tune gpu-switch wine-cache; do
        [ -d "/var/service/$svc" ] && heal_service "$svc"
    done
    sleep $HEAL_INTERVAL
done