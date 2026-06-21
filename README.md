# FreeBSD Legacy Laptop Distribution

Дистрибутив FreeBSD для старых ноутбуков (Acer TravelMate B15P с Intel i3 M370 + Radeon HD5650).

## Архитектура

- **База**: FreeBSD 14.x
- **Десктоп**: GNOME 3.38 (X11) или GNOME 50 с X11 патчем
- **Инициализация**: runit + systemd-совместимость
- **Загрузчик**: Stage1 (NASM) + Stage2 (C)

## Быстрый старт

### Сборка ISO на FreeBSD
```sh
./build-full.sh     # Полная сборка с runit сервисами
./prepare-archive.sh # Создание архива
```

### Установка GNOME с runit
```sh
pkg install -y gnome3 gnome-desktop gdm wine-proton
service-wrapper.sh --gnome  # Запустить через runit
```

## Оптимизация под ваш ноутбук

### Ядро (LEGACY-LAPTOP.conf)
- CPU_SCORE для i3 M370
- radeonkms для HD5650 (Evergreen)
- HZ=100 для экономии CPU

### X11 (radeon-hd5650.conf)  
- EXA acceleration (стабильнее Glamor на HD5650)
- 1366x768 native resolution
- Touchpad support

### runit Сервисы
- **dbus**: Системная шина сообщений
- **gdm**: Дисплейный менеджер GNOME
- **wine-proton**: Игровой сервис с оптимизациями (WINED3D)
- **power-tune**: Термальный контроль CPU (NetBSD-style)
- **pkgsrc**: NetBSD пакеты в FreeBSD
- **gpu-switch**: Автопереключение Intel/Radeon
- **wine-cache**: Shader cache warmer
- **instant-ntp**: Мгновенная синхронизация времени

Управление:
```sh
/usr/local/bin/service-wrapper.sh --runit gdm start
/usr/local/bin/service-wrapper.sh --runit wine-proton status
/usr/local/bin/service-wrapper.sh --runit power-tune status
/usr/local/bin/service-wrapper.sh --runit gpu-switch status
svscanboot &  # Запустить runit daemon
```

### Microkernel Mode
```sh
# Изолированный запуск сервисов
/usr/local/bin/microkernel-boot.sh
# ИЛИ с самовосстановлением
/usr/local/bin/self-heal-daemon.sh
```

### Gaming Features
- **GPU Switcheroo**: Auto Intel/Radeon switching
- **Wine Cache**: Pre-warmed shader cache
- **Instant NTP**: Accurate time sync for multiplayer

## Wine-Proton + GNOME

### Автозагрузка
```sh
# В rc.conf
runit_enable="YES"
wine_proton_enable="YES"
power_tune_enable="YES"
gdm_enable="YES"
hybrid_init_enable="YES"
```

### Microkernel Boot
```sh
# Для максимальной стабильности
usr/local/bin/microkernel-boot.sh
```

### Сервис wine-proton
- PROTON_USE_WINED3D=1 (стабильнее Radeon HD5650)
- wine-server persistent для быстрых запусков
- Ожидание X11 перед стартом

## GNOME 50 + X11 Как запустить

### Вариант А: GNOME 3.38 (рекомендовано)
```sh
pkg install -y gnome3 gnome-desktop gdm
sysrc gdm_enable=YES
sysrc dbus_enable=YES
sysrc runit_enable=YES
```

### Вариант Б: GNOME 50 с патчем
```sh
# Применить патч к mutter
cd /usr/ports/x11/gnome-shell
patch -p1 < /src/patches/mutter-x11-backend.patch
make install

# Запустить через runit
/usr/local/bin/start-gnome-runit.sh
```

## Диагностика

```sh
# Radeon driver
dmesg | grep -i radeon
kldstat | grep radeon

# X11
xrandr --listproviders
glxinfo | grep direct

# Services
/usr/local/bin/service-wrapper.sh --runit gdm status
/usr/local/bin/service-wrapper.sh --runit wine-proton status

# Logs
cat /var/log/services/gdm.log
cat /var/log/services/wine-proton.log
```