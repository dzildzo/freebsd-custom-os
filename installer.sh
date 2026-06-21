#!/bin/sh
# Legacy FreeBSD Installer - Text-based for old hardware
# Works on Acer TravelMate i3 M370

DISK=""
ESC_SEQ="\033["

# Colors for terminal (if supported)
RED="${ESC_SEQ}1;31m"
GREEN="${ESC_SEQ}1;32m"
YELLOW="${ESC_SEQ}1;33m"
RESET="${ESC_SEQ}0m"

msg() {
    printf "%b\n" "$2$1${RESET}"
}

warn() {
    msg "$1" "$YELLOW"
}

success() {
    msg "$1" "$GREEN"
}

error() {
    msg "$1" "$RED"
    exit 1
}

# Detect disk
detect_disk() {
    DISK=$(geom disk list | grep -E "^(da|ada)" | head -1 | awk '{print $1}')
    [ -z "$DISK" ] && error "No disk detected!"
    success "Found disk: $DISK"
}

# Partition for legacy BIOS
partition_disk() {
    msg "Partitioning disk..." "
    # Create GPT + BIOS boot partition
    gpart destroy -F $DISK 2>/dev/null || true
    gpart create -s gpt $DISK
    gpart add -s 1M -t bios-boot $DISK
    gpart add -s 2G -t freebsd-ufs $DISK      # /
    gpart add -s 4G -t freebsd-swap $DISK      # swap
    gpart add -t freebsd-ufs $DISK            # /home
    "
}

# Install base system
install_base() {
    msg "Installing base system..."
    newfs /dev/${DISK}p2
    newfs /dev/${DISK}p4
    mount /dev/${DISK}p2 /mnt
    mkdir -p /mnt/home
    mount /dev/${DISK}p4 /mnt/home
    
    # Extract base (would use FreeBSD installer in real implementation)
    tar -xzf /usr/freebsd-dist/base.txz -C /mnt 2>/dev/null || warn "base.txz not found - manual step needed"
}

# Install bootloader
install_bootloader() {
    msg "Installing bootloader..."
    # Use FreeBSD's built-in bootloader
    cp /boot/cdboot /mnt/boot/
    boot0cfg -B $DISK
}

# Configure for legacy hardware
configure_legacy() {
    msg "Configuring for Acer TravelMate..."
    cp /install/configs/rc.conf /mnt/etc/
    cp /install/configs/loader.conf /mnt/boot/loader.conf
    
    # Install kernel config
    mkdir -p /mnt/usr/src/sys/amd64/conf
    cp /install/config/kernel/LEGACY-LAPTOP.conf /mnt/usr/src/sys/amd64/conf/
}

# Main
main() {
    clear
    echo "======================================"
    echo "  Legacy FreeBSD Installer (Acer B15P)"  
    echo "======================================"
    
    detect_disk
    partition_disk
    install_base
    install_bootloader
    configure_legacy
    
    success "Installation complete! Reboot and enjoy."
}

main "$@"