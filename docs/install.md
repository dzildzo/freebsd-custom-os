# Инструкция по сборке

## Требования
- FreeBSD 14.x (host system)
- 20GB свободного места
- Интернет для загрузки исходников

## Быстрый старт

```bash
# 1. Клонирование (на FreeBSD системе)
git clone https://github.com/yourname/legacy-freebsd.git
cd legacy-freebsd

# 2. Получение исходников FreeBSD
svnlite checkout https://github.com/freebsd/freebsd-src.git /usr/src

# 3. Сборка ядра
cd /usr/src
make KERNCONF=LEGACY-LAPTOP buildkernel

# 4. Сборка загрузчика
cd src/bootloader
make
```

## Тестирование

```bash
# Запуск в QEMU
qemu-system-x86_64 -cdrom legacy-freebsd.iso -m 2G

# Запуск на реальном железе (только после полной проверки!)
dd if=legacy-freebsd.iso of=/dev/sdX bs=1M
```

## Установка на ноутбук

1. Создайте USB-накопитель из ISO
2. Загрузитесь с USB
3. Запустите installer
4. Установите ядро LEGACY-LAPTOP
5. Настройте Xorg через xorg.conf.d