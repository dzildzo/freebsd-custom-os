# Как запустить GNOME на Legacy FreeBSD

## Установка GNOME (после базовой системы)

```sh
# 1. Установить Xorg + драйверы
pkg install -y xorg xfce-minimal
pkg install -y xf86-video-ati xf86-video-intel

# 2. Установить GNOME 3.38 (последняя с X11)
pkg install -y gnome3 gnome-desktop

# 3. Установить дополнительные пакеты
pkg install -y gdm gnome-terminal nautilus

# 4. Конфигурировать автозапуск
sysrc gdm_enable="YES"
sysrc dbus_enable="YES"
sysrc hald_enable="YES"
sysrc gnome_enable="YES"
```

## Для GNOME 50 (Wayland + X11 патч)

```sh
# 1. Применить патч
cd /usr/ports/x11/gnome-shell
patch -p1 < /path/to/legacy-freebsd/src/patches/mutter-x11-backend.patch

# 2. Пересобрать
make clean install

# 3. Включить XWayland
sysrc xserver_options="-listen tcp"
```

## Запуск вручную

```sh
# Если GDM не стартует
sudo kldload radeonkms
sudo kldload drm

# Проверить драйвер
pciconf -lv | grep -i radeon

# Запустить X11 вручную
startx /usr/local/bin/start-gnome
```

## Оптимизация для Radeon HD5650

```sh
# Добавить в ~/.profile
export MESA_LOADER_DRIVER_OVERRIDE="radeon"
export mesa_glthread=true

# Отключить анимации GNOME
gsettings set org.gnome.desktop.interface enable-animations false
```

## Диагностика

```sh
# Проверить Radeon
dmesg | grep -i radeon
kldstat | grep radeon

# Проверить X11
xrandr --listproviders
glxinfo | grep -i direct

# Логи
tail -f /var/log/Xorg.0.log
```