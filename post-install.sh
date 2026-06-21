#!/bin/sh
# Ultimate Legacy FreeBSD tuning script
# Run after install on Acer TravelMate B15P

echo "=== Applying Legacy FreeBSD Optimizations ==="

# 1. Kernel modules for Radeon HD5650
echo "Configuring Radeon HD5650..."
kldload radeonkms 2>/dev/null || true

# 2. GNOME animation disable
echo "Disabling heavy animations..."
gsettings set org.gnome.desktop.interface enable-animations false 2>/dev/null || true
gsettings set org.gnome.mutter paint-synchronization-mode 'none' 2>/dev/null || true
gsettings set org.gnome.desktop.interface gtk-enable-primary-paste false 2>/dev/null || true

# 3. CPU governor - performance mode
echo "Setting CPU governor..."
sysctl -w dev.cpu.0.freq_driver=acpi_perf 2>/dev/null || true
sysctl -w dev.cpu.0.freq=25000 2>/dev/null || true  # Max performance

# 4. Memory tuning
echo "Tuning memory..."
sysctl -f /etc/sysctl.conf.local 2>/dev/null || true
sysctl -w kern.ipc.shmmax=134217728 2>/dev/null || true

# 5. Wine-Proton setup
echo "Setting up Wine-Proton..."
if command -v pkg >/dev/null; then
    pkg install -y wine-proton wine wine-gecko wine-mono 2>/dev/null || true
fi

# Initialize wine service directory
mkdir -p /var/service/wine-proton
mkdir -p /var/service/power-tune
mkdir -p /var/service/pkgsrc
mkdir -p /var/service/gpu-switch
mkdir -p /var/service/wine-cache
mkdir -p /var/service/instant-ntp
mkdir -p /var/service/game-profiler
mkdir -p /var/service/zerotier-gaming
chmod +x /usr/local/bin/svscanboot 2>/dev/null || true
chmod +x /usr/local/bin/svscan-supervisor.sh 2>/dev/null || true
chmod +x /usr/local/bin/self-heal-daemon.sh 2>/dev/null || true

# 6. Create optimized .xinitrc
cat > ~/.xinitrc << 'EOF'
#!/bin/sh
# Optimized for Radeon HD5650 + i3 M370
export XDG_SESSION_TYPE=X11
export GDK_BACKEND=x11
export vblank_mode=0
export LIBGL_ALWAYS_INDIRECT=0
export GDK_DEBUG=gl-disable-gles

# Disable compositor for performance (GNOME 3.38+ compatible)
if command -gsettings >/dev/null 2>&1; then
    gsettings set org.gnome.mutter paint-synchronization-mode 'none' 2>/dev/null || true
fi

exec gnome-session
EOF
chmod +x ~/.xinitrc

# 7. Enable runit services
echo "Enabling runit services..."
mkdir -p /var/service/.enabled
ln -sf /var/service/dbus /var/service/.enabled/ 2>/dev/null || true
ln -sf /var/service/gdm /var/service/.enabled/ 2>/dev/null || true
ln -sf /var/service/wine-proton /var/service/.enabled/ 2>/dev/null || true
ln -sf /var/service/power-tune /var/service/.enabled/ 2>/dev/null || true
ln -sf /var/service/pkgsrc /var/service/.enabled/ 2>/dev/null || true
ln -sf /var/service/gpu-switch /var/service/.enabled/ 2>/dev/null || true
ln -sf /var/service/wine-cache /var/service/.enabled/ 2>/dev/null || true
ln -sf /var/service/instant-ntp /var/service/.enabled/ 2>/dev/null || true
ln -sf /var/service/game-profiler /var/service/.enabled/ 2>/dev/null || true
ln -sf /var/service/zerotier-gaming /var/service/.enabled/ 2>/dev/null || true

# 8. Install hybrid init and self-heal
cp /src/init/hybrid-init.sh /usr/local/bin/ 2>/dev/null || true
chmod +x /usr/local/bin/hybrid-init.sh
cp /src/init/self-heal-daemon.sh /usr/local/bin/ 2>/dev/null || true
chmod +x /usr/local/bin/self-heal-daemon.sh
cp /src/init/gnome-quickcheck.sh /usr/local/bin/ 2>/dev/null || true
chmod +x /usr/local/bin/gnome-quickcheck.sh

# 9. Run initial check
gnome-quickcheck.sh check

echo "Done. Reboot for full effect."