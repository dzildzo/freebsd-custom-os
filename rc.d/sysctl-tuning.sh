#!/bin/sh
# sysctl-tuning.sh - FreeBSD sysctl profile for legacy laptops
# NetBSD style performance optimizations

# Load sysctl profile
if [ -f "/etc/sysctl.conf.local" ]; then
    sysctl -f /etc/sysctl.conf.local
fi

# Additional runtime optimizations - NetBSD style
sysctl -w kern.sched.preempt_thresh=220 >/dev/null 2>&1 || true
sysctl -w vfs.readahead=1 >/dev/null 2>&1 || true
sysctl -w vfs.write_cache_bias=0 >/dev/null 2>&1 || true

# Enable hybrid init if requested
if [ "${hybrid_init_enable:-NO}" = "YES" ]; then
    /usr/local/bin/hybrid-init.sh &
fi

exit 0