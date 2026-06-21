# FreeBSD legacy-freebsd ISO Build Instructions

## Что включено в этот архив:

1. **boot/** - Директория для загрузчика и ядра
2. **configs/** - Конфигурационные файлы (rc.conf, loader.conf)
3. **src/bootloader/** - Исходники кастомного загрузчика
4. **src/init/** - Service wrapper для systemd совместимости
5. **src/patches/** - Патчи для GNOME 50 X11

## Как собрать ISO на FreeBSD:

```bash
# 1. Скопировать это в директорию на FreeBSD
# 2. Получить официальный FreeBSD bootloader
fetch https://download.FreeBSD.org/ftp/releases/ISO-IMAGES/14.2/FreeBSD-14.2-RELEASE-amd64-bootonly.iso

# 3. Извлечь bootloader
mkdir -p /tmp/bootiso
mdconfig -a -t vnode -f FreeBSD-14.2-RELEASE-amd64-bootonly.iso
mount -t cd9660 /dev/md0 /tmp/bootiso
cp /tmp/bootiso/boot/cdboot iso-skeleton/boot/
umount /tmp/bootiso
mdconfig -d -u 0

# 4. Собрать ядро (требует /usr/src)
cd /usr/src
make KERNCONF=LEGACY-LAPTOP buildkernel
cp /usr/obj/usr/src/amd64.amd64/sys/LEGACY-LAPTOP/kernel iso-skeleton/boot/kernel/

# 5. Скопировать модули
cp /boot/kernel/radeonkms.ko iso-skeleton/boot/modules/ 2>/dev/null || echo "Need to build radeonkms"
cp /boot/kernel/drm.ko iso-skeleton/boot/modules/ 2>/dev/null || echo "Need to build drm"

# 6. Скопировать конфиги
cp configs/rc.conf iso-skeleton/etc/
cp configs/loader.conf iso-skeleton/etc/

# 7. Создать ISO
cd iso-skeleton
mkisofs -b boot/cdboot -volid "LEGACY-BSD" -o ../legacy-freebsd.iso .

# 8. Готово!
```

## GNOME 50 + X11 Patch Apply:

```bash
# На FreeBSD после установки GNOME
cd /usr/ports/x11/gnome-shell
patch -p1 < /path/to/legacy-freebsd/src/patches/mutter-x11-backend.patch
make install clean
```

## Тестирование в QEMU:

```bash
qemu-system-x86_64 -cdrom legacy-freebsd.iso -m 2G -vga virtio -usb
```

## Загрузка на флешку:

```bash
dd if=legacy-freebsd.iso of=/dev/da0 bs=1M conv=fsync
```