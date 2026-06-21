# Roadmap: FreeBSD Legacy Laptop Distribution

## Этап 1: База и загрузчик
- [ ] Адаптировать stage1 под BIOS (GCC + NASM)
- [ ] Реализовать stage2 с поддержкой ELF-загрузки
- [ ] Интегрировать с FreeBSD loader

## Этап 2: Инициализация
- [ ] Дописать service-wrapper с полной совместимостью systemd
- [ ] Создать target-скрипты (graphical.target, multi-user.target)
- [ ] Интегрировать в rc.d

## Этап 3: Графика
- [ ] Настроить Wayland + XWayland для GNOME 3.38
- [ ] Или запатчить GNOME 50 для X11 (experimental)

## Этап 4: Пакеты
- [ ] Сборка легковесного GNOME/XFCE
- [ ] Порты: firefox-esr, mpv, thunar, lightdm
- [ ] Gaming: steam via linuxulator

## Этап 5: ISO
- [ ] Скрипт сборки: build.sh
- [ ] Тестирование на реальном железе

## Технические детали

### GNOME 50 + X11 Status
- **GNOME 40+**: Требует Wayland
- **Решение**: Использовать XWayland или GNOME 3.38

### Radeon HD5650
- Драйвер: `x11-drivers/xf86-video-ati`
- DRI: Должен работать в FreeBSD 14.x
- Mesa: Нужна legacy версия для OpenGL 3.3

### Сборка ядра
```sh
cd /usr/src
make KERNCONF=LEGACY-LAPTOP buildkernel
```