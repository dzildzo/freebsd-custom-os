#
# FreeBSD ISO Build Configuration
# This file creates a complete ISO structure for Legacy FreeBSD
#

# Directory structure for ISO
ISO_CONTENTS = {
    "boot/": [
        "cdboot",           # FreeBSD bootloader (copy from official ISO)
        "kernel/kernel",      # Custom kernel
        "modules/radeonkms.ko",
        "modules/drm.ko"
    ],
    "etc/": [
        "fstab",
        "rc.conf",
        "loader.conf"
    ],
    "usr/local/": [
        "etc/X11/xorg.conf.d/radeon-hd5650.conf",
        "bin/"
    ],
    "root/": []
}

# ISO creation script (run on FreeBSD)
ISO_BUILD_SCRIPT = '''
#!/bin/sh
set -e

# Mount point
MNT=/tmp/iso-mnt
mkdir -p ${MNT}

# Create filesystem
makefs -t ffs -o label=LEGACY-BSD /tmp/legacy.iso ${MNT}

# Make bootable  
mdconfig -a -t vnode -f /tmp/legacy.iso
mount -t msdosfs /dev/md0s1 /mnt
cp boot/cdboot /mnt/boot/
umount /mnt
mdconfig -d -u 0

# Final ISO
mkhybrid -v -v -b boot/cdboot -c boot.catalog \
    -no-emul-boot -boot-load-size 4 -boot-info-table \
    -o legacy-freebsd-live.iso /tmp/legacy.iso
'''

print("ISO structure ready. Build on FreeBSD host.")