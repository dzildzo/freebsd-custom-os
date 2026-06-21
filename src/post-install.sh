#!/bin/bash
# Post-install optimization script
# Run after base system install on Acer TravelMate

set -e

echo "=== Optimizing Legacy FreeBSD for Acer TravelMate B15P ==="

# System tuning for i3 M370 (dual-core, no HT)
cat >> /boot/loader.conf << EOF

# Legacy hardware optimizations
kern.hv_vmm.vm_memory_size=2G
hw.bus.devctl_disable_delay=1
kern.geom.debugflags=16

# Radeon HD5650 power saving
hw.drm.legacy_fb=1
EOF

# GNOME performance tweaks
mkdir -p /usr/local/share/glib-2.0/schemas

cat > /usr/local/share/glib-2.0/schemas/99-legacy-acer.gschema.override << EOF
[org.gnome.desktop.interface]
enable-animations=false

[org.gnome.desktop.wm.preferences]
theme='Adwaita'

[org.gnome.mutter]
dynamic-workspaces=false
workspaces-only-on-primary=true

[org.gnome.settings-daemon.plugins.power]
idle-dim=false
EOF

# Xorg tweaks for HD5650
cat >> /usr/local/etc/X11/xorg.conf.d/radeon-hd5650.conf << EOF

# Performance section
Section "InputClass"
    Identifier "Keyboard Speed"
    MatchIsKeyboard "on"
    Option "AutoRepeat" "300 30"
EndSection
EOF

gsettings compile-schemas /usr/local/share/glib-2.0/schemas/

echo "Optimization complete. Reboot recommended."