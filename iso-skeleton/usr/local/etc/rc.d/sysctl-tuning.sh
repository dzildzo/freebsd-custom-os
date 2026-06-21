#!/bin/sh
# rc.d script for sysctl tuning - runs after boot
# Optimized for Acer TravelMate B15P + Radeon HD5650

. /etc/rc.subr

name="sysctl_tuning"
start_cmd="${name}_start"
stop_cmd=":"

sysctl_tuning_start() {
    # CPU tuning for i3 M370
    sysctl -w kern.sched.preempt_thresh=224
    
    # Radeon HD5650 stability
    sysctl -w hw.drm.radeon_enable_page_flip=0
    
    # HDD optimization for SATA
    sysctl -w vfs.vmiodirenable=1
    
    # Network
    sysctl -w net.inet.tcp.sendbuf_max=2097152
    
    echo "Sysctl tuning applied for Legacy FreeBSD"
}

load_rc_config $name
run_rc_command "$1"