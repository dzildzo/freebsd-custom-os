# Быстрый старт Legacy FreeBSD

## Сборка ISO (требуется FreeBSD)

### Вариант 1: На реальном FreeBSD
```bash
# Установить зависимости
pkg install -y xorriso nasm qemu emu

# Склонировать проект
git clone <repo>
cd legacy-freebsd

# Собрать (см. prepare-archive.sh)
./build-full.sh
```

### Вариант 2: FreeBSD в QEMU на Windows
1. Скачайте FreeBSD 14.x QEMU образ
2. Запустите QEMU: `qemu-system-x86_64 -hda freebsd.qcow2 -cdrom legacy-freebsd.iso`
3. Соберите ISO внутри QEMU

## Тестирование Radeon HD5650

Добавьте в `/boot/loader.conf`:
```
radeonkms_load="YES"
drm_load="YES"
```

## GNOME 50 X11 Notes

Патч `src/patches/mutter-x11-backend.patch` отключает Wayland requirement.
Требуется пересборка mutter с флагом `-DMUTTER_FORCE_X11_BACKEND=1`.

## Файловая структура

```
legacy-freebsd/
├── iso-skeleton/   # Ready for ISO packing
│   ├── boot/       # Needs cdboot + kernel + modules
│   ├── etc/        # rc.conf, loader.conf
│   └── usr/local/etc/X11/xorg.conf.d/
├── src/
│   ├── bootloader/ # Stage1.asm, stage2.c
│   ├── init/       # service-wrapper.sh
│   └── patches/    # GNOME X11 patches
├── config/
│   ├── kernel/     # LEGACY-LAPTOP.conf
│   └── xorg/       # X11 configs
└── docs/           # Документация
```