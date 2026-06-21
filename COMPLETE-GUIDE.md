# Legacy FreeBSD - Acer TravelMate B15P
## Полная инструкция сборки и установки

### Что включено:
- Ядро с оптимизацией под i3 M370 + HD5650
- X11 с EXA acceleration
- Service wrapper для GNOME 50 совместимости
- Патч для X11 вместо Wayland

### Сборка ISO (требуется FreeBSD 14.x)

```sh
# 1. На FreeBSD хосте
git clone <repo>
cd legacy-freebsd

# 2. Сборка
chmod +x build-full.sh
./build-full.sh

# 3. Готово: out/legacy-freebsd-*.iso
```

### Установка

1. Запустить ISO в QEMU или записать на флешку
2. `/usr/local/bin/installer.sh` - автоматическая установка
3. После установки: `/src/post-install.sh`

### GNOME 50 + X11

```sh
# После установки системы
pkg install gnome50 gnome-desktop gdm

# Применить патч
cd /usr/ports/x11/mutter
patch -p1 < /src/patches/mutter-x11-backend.patch
make install clean

# Запуск
/usr/local/bin/start-gnome
```

### Оптимизация под ваш ноутбук

| Компонент | Настройка |
|-----------|-----------|
| Ядро | CPU_SCORE, HZ=100 |
| Radeon | EXA, DRI3, DPMS |
| GNOME | Отключить анимации |
| Сервисы | Последовательный старт |