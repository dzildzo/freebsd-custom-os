# Legacy FreeBSD ISO - Build Package

## Готовые файлы для сборки

Этот архив содержит всё необходимое для сборки ISO на FreeBSD 14.x.

## Сборка ISO (на FreeBSD)

```bash
# 1. Распаковать архив в рабочую директорию
# 2. Установить зависимости
pkg install -y xorriso grub2-pc-bin grub2-efi-amd64

# 3. Скопировать FreeBSD bootloader
dd if=/usr/local/share/grub/grub-bios-core.img of=boot/stage1.bin

# 4. Собрать ISO
chmod +x build-full.sh
./build-full.sh
```

## Структура ISO

```
/boot/
  ├── cdboot          # FreeBSD bootloader
  ├── kernel/
  │   └── kernel      # Custom kernel (LEGACY-LAPTOP)
  └── modules/
      ├── radeonkms.ko
      └── drm.ko

/etc/
  ├── rc.conf         # rc.conf с X11 + GNOME
  └── loader.conf     # Загрузка radeon драйверов

/usr/local/etc/X11/xorg.conf.d/
  └── radeon-hd5650.conf
```

## Тестирование

```bash
# В QEMU
qemu-system-x86_64 -cdrom legacy-freebsd.iso -m 2G -vga virtio

# На реальном железе
dd if=legacy-freebsd.iso of=/dev/da0 bs=1M
```

## GNOME 50 + X11

Патч находится в `src/patches/mutter-x11-backend.patch`. 
Для применения на FreeBSD:

```bash
cd /usr/ports/x11/mutter
patch -p1 < /path/to/mutter-x11-backend.patch
make install
```

## Статус

- [x] Stage1 bootloader (NASM)
- [x] Stage2 bootloader  
- [x] Kernel config
- [x] X11 config for HD5650
- [x] Service wrapper (systemd compat)
- [x] ISO build scripts
- [ ] Тестирование на реальном железе (требуется Acer TravelMate)