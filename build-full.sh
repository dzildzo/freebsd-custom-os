# Complete ISO build system for FreeBSD Legacy Laptop
# Run on FreeBSD 14.x host

set -e

PROJECT_DIR="$(dirname "$0")"
BUILD="${PROJECT_DIR}/build"
ISO="${PROJECT_DIR}/out"

# Colors
MSG() { printf "\033[1;34m%s\033[0m\n" "$1"; }
OK() { printf "\033[1;32m%s\033[0m\n" "$1"; }

# Step 1: Create build environment
setup_build() {
    MSG "Setting up build environment..."
    mkdir -p "${BUILD}" "${ISO}"
    
    # Check prerequisites
    for cmd in make mkisofs tar; do
        command -v $cmd >/dev/null || { echo "Missing: $cmd"; exit 1; }
    done
}

# Step 2: Build custom kernel
build_kernel() {
    MSG "Building kernel (LEGACY-LAPTOP)..."
    if [ -d "/usr/src" ]; then
        make -C /usr/src KERNCONF=LEGACY-LAPTOP buildkernel
        make -C /usr/src KERNCONF=LEGACY-LAPTOP installkernel DESTDIR="${BUILD}/rootfs"
        OK "Kernel built successfully"
    else
        OK "Skipping kernel - /usr/src not found"
    fi
}

# Step 3: Create rootfs with packages
build_rootfs() {
    MSG "Creating root filesystem..."
    mkdir -p "${BUILD}/rootfs"/{boot,etc,usr/local}
    
    # Copy configs
    cp "${PROJECT_DIR}/config/kernel/LEGACY-LAPTOP.conf" "${BUILD}/rootfs/boot/"
    cp "${PROJECT_DIR}/configs/loader.conf" "${BUILD}/rootfs/boot/loader.conf"
    cp "${PROJECT_DIR}/configs/rc.conf" "${BUILD}/rootfs/etc/"
    cp -r "${PROJECT_DIR}/config/sysctl/" "${BUILD}/rootfs/etc/"
    
    # Copy Xorg config
    mkdir -p "${BUILD}/rootfs/usr/local/etc/X11/xorg.conf.d"
    cp "${PROJECT_DIR}/config/xorg/xorg.conf.d/radeon-hd5650.conf" \
        "${BUILD}/rootfs/usr/local/etc/X11/xorg.conf.d/"
    
    # Copy runit services
    mkdir -p "${BUILD}/rootfs/var/service"
    cp -r "${PROJECT_DIR}/src/init/services/sv/"* "${BUILD}/rootfs/var/service/"
    chmod +x "${BUILD}/rootfs/var/service/"*/run 2>/dev/null || true
    chmod +x "${BUILD}/rootfs/var/service/"*/finish 2>/dev/null || true
    
    # Copy init scripts
    cp "${PROJECT_DIR}/src/init/service-wrapper.sh" "${BUILD}/rootfs/usr/local/bin/"
    chmod +x "${BUILD}/rootfs/usr/local/bin/service-wrapper.sh"
    cp "${PROJECT_DIR}/src/init/gnome-autostart.sh" "${BUILD}/rootfs/usr/local/bin/start-gnome"
    chmod +x "${BUILD}/rootfs/usr/local/bin/start-gnome"
    cp "${PROJECT_DIR}/src/init/runit-daemon.sh" "${BUILD}/rootfs/usr/local/bin/svscanboot"
    chmod +x "${BUILD}/rootfs/usr/local/bin/svscanboot"
    cp "${PROJECT_DIR}/src/init/svscan-supervisor.sh" "${BUILD}/rootfs/usr/local/bin/svscan-supervisor.sh"
    chmod +x "${BUILD}/rootfs/usr/local/bin/svscan-supervisor.sh"
    cp "${PROJECT_DIR}/src/init/hybrid-init.sh" "${BUILD}/rootfs/usr/local/bin/hybrid-init.sh"
    chmod +x "${BUILD}/rootfs/usr/local/bin/hybrid-init.sh"
    cp "${PROJECT_DIR}/rc.d/sysctl-tuning.sh" "${BUILD}/rootfs/usr/local/etc/rc.d/"
    chmod +x "${BUILD}/rootfs/usr/local/etc/rc.d/sysctl-tuning.sh"
    cp "${PROJECT_DIR}/rc.d/rc.suspend" "${BUILD}/rootfs/usr/local/etc/rc.d/"
    chmod +x "${BUILD}/rootfs/usr/local/etc/rc.d/rc.suspend"
    cp "${PROJECT_DIR}/src/init/microkernel-boot.sh" "${BUILD}/rootfs/usr/local/bin/"
    chmod +x "${BUILD}/rootfs/usr/local/bin/microkernel-boot.sh"
    cp "${PROJECT_DIR}/config/performance-profile.json" "${BUILD}/rootfs/etc/"
    cp "${PROJECT_DIR}/src/init/self-heal-daemon.sh" "${BUILD}/rootfs/usr/local/bin/"
    chmod +x "${BUILD}/rootfs/usr/local/bin/self-heal-daemon.sh"
    cp "${PROJECT_DIR}/src/init/fast-splash.sh" "${BUILD}/rootfs/usr/local/bin/"
    chmod +x "${BUILD}/rootfs/usr/local/bin/fast-splash.sh"
    cp "${PROJECT_DIR}/src/init/gnome-quickcheck.sh" "${BUILD}/rootfs/usr/local/bin/"
    chmod +x "${BUILD}/rootfs/usr/local/bin/gnome-quickcheck.sh"
    # Copy service finish scripts
    chmod +x "${BUILD}/rootfs/var/service/"*/finish 2>/dev/null || true
}

# Step 4: Prepare bootloader
setup_bootloader() {
    MSG "Setting up bootloader..."
    mkdir -p "${BUILD}/rootfs/boot"
    
    # FreeBSD bootloader (copy from running system or download)
    if [ -f "/boot/loader.efi" ]; then
        cp /boot/loader.efi "${BUILD}/rootfs/boot/"
    else
        fetch -o "${BUILD}/rootfs/boot/cdboot" \
            "https://download.FreeBSD.org/ftp/releases/ISO-IMAGES/14.2/FreeBSD-14.2-RELEASE-amd64-bootonly.iso" \
            2>/dev/null || OK "Need official ISO for bootloader"
    fi
    
    # Copy our custom stage1 (will be assembled)
    # Requires nasm on FreeBSD
    if command -v nasm >/dev/null; then
        nasm -f bin "${PROJECT_DIR}/src/bootloader/stage1.asm" -o "${BUILD}/rootfs/boot/stage1.bin" 2>/dev/null || true
    fi
}

# Step 5: Generate ISO
create_iso() {
    MSG "Creating ISO..."
    
    # Create ISO using mkisofs
    mkisofs -b boot/cdboot \
        -no-emul-boot \
        -boot-load-size 4 \
        -boot-info-table \
        -volid "LEGACY-BSD" \
        -appid "Legacy FreeBSD for Acer TravelMate" \
        -o "${ISO}/legacy-freebsd-$(date +%Y%m%d).iso" \
        "${BUILD}/rootfs"
    
    OK "ISO created: ${ISO}/legacy-freebsd-*.iso"
}

# Main
MSG "=== Legacy FreeBSD ISO Builder ==="
setup_build
build_kernel
build_rootfs
setup_bootloader
create_iso

OK "Done! ISO in ${ISO}/"