#!/bin/sh
# Hybrid FreeBSD/NetBSD init system
# Combines FreeBSD stability with NetBSD rc.d simplicity

exec 2>&1

# FreeBSD base
SV_DIR="/var/service"
RC_CONF="/etc/rc.conf"

# NetBSD-style rcorder simulation
RC_SCRIPTS="/etc/rc.d"
RC_ORDER=$(ls ${RC_SCRIPTS}/*.sh 2>/dev/null | sort)

# Run NetBSD-style rc script
run_rc_script() {
    local script="$1"
    if [ -x "$script" ]; then
        echo "Running: $script"
        "$script" start
    fi
}

# Main: hybrid startup
echo "=== Hybrid FreeBSD/NetBSD Startup ==="

# 1. Load kernel modules (FreeBSD style)
for mod in radeonkms drm linux; do
    kldload -n $mod 2>/dev/null || kldload $mod 2>/dev/null || true
done

# 2. Run RC scripts with NetBSD ordering
for script in $RC_ORDER; do
    run_rc_script "$script"
done

# 3. Start runit services
mkdir -p /var/service/.enabled
for svc in dbus gdm wine-proton power-tune; do
    [ -d "/var/service/$svc" ] && ln -sf "/var/service/$svc" "/var/service/.enabled/"
done

# 4. Launch graphics
exec /usr/local/bin/startx