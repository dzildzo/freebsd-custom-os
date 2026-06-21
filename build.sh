#!/bin/bash
# Build script for FreeBSD Legacy Laptop Distribution

set -e

BUILD_DIR="/tmp/legacy-freebsd-build"
ISO_NAME="legacy-freebsd-$(date +%Y%m%d).iso"
MOUNT_DIR="${BUILD_DIR}/mnt"

echo "=== FreeBSD Legacy Laptop Build Script ==="

# Check FreeBSD environment
if [ "$(uname -s)" != "FreeBSD" ]; then
    echo "ERROR: This script must run on FreeBSD!"
    exit 1
fi

# Create build directories
mkdir -p "${BUILD_DIR}" "${MOUNT_DIR}"

# Build custom kernel
build_kernel() {
    echo "[1/4] Building custom kernel..."
    cd /usr/src
    make KERNCONF=LEGACY-LAPTOP buildkernel
    echo "Kernel built successfully"
}

# Build bootloader
build_bootloader() {
    echo "[2/4] Building bootloader..."
    cd src/bootloader
    # Requires cross-compiler or FreeBSD build tools
    make -f Makefile.bootloader
    echo "Bootloader built"
}

# Create filesystem
create_rootfs() {
    echo "[3/4] Creating root filesystem..."
    make -C /usr/src installworld DESTDIR="${MOUNT_DIR}"
    make -C /usr/src distribution DESTDIR="${MOUNT_DIR}"
}

# Build ISO
build_iso() {
    echo "[4/4] Building ISO..."
    mkisofs -b boot/cdboot \
            -no-emul-boot \
            -boot-load-size 4 \
            -boot-info-table \
            -o "${ISO_NAME}" \
            -r \
            "${MOUNT_DIR}"
    echo "ISO created: ${ISO_NAME}"
}

# Main
build_kernel
echo "Run 'sudo ./build.sh --stage rootfs' to complete installation stage"

echo "Build structure created in ${BUILD_DIR}"