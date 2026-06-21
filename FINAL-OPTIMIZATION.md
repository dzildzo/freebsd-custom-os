# Legacy FreeBSD - Final Optimization Guide

## Все оптимизации включены:

### Kernel (LEGACY-LAPTOP.conf)
- SCHED_4BSD - легкий планировщик для i3 M370
- HZ=100 - снижение прерываний
- DRM_LEGACY - Radeon HD5650 поддержка
- SOFTUPDATES - для UFS/HDD
- acpi_thermal - термальный контроль

### sysctl (acer-travelmate.conf) - NetBSD style
- CPU freq: 2.5GHz max performance mode
- Radeon: page_flip=0, semaphores=0 (стабильность)
- Mesa async VM updates
- TCP буфер: 2MB (сеть)
- Shared memory 128MB для X11
- Scheduler tweaks: preempt_thresh=220

### Service wrapper (runit)
- runit совместимость: `svscanboot` + `svscan-supervisor.sh`
- Супервизия: автоперезапуск падений сервисов
- Сервисы: dbus, gdm, wine-proton, power-tune, pkgsrc, gpu-switch, wine-cache, instant-ntp, game-profiler
- Автозагрузка GDM + Radeon драйвера + Wine
- Гибридный init (runit + systemd + rc.d)
- Логирование в `/var/log/services/`

### Instant NTP + Game Profiler
- `instant-ntp/run` - мгновенная синхронизация времени (5 мин)
- `game-profiler/run` - динамический тюнинг под игру (Steam/Minecraft/Java)
- Gaming-оптимизировано (точное время важно для лагов)

### GPU Switcheroo (Hybrid Graphics)
- Автоматическое переключение Intel/Radeon
- 30% батарея = Intel (экономия)
- 75°C+ = Intel (охлаждение)
- Иначе = Radeon (производительность)

### Wine Cache Warmer
- Предзагрузка shader cache
- MESA/Mesa cache оптимизация
- 128MB GL shader cache
- Dramatically ускоряет Wine игры

### Wine-Proton Gaming
- PROTON_USE_WINED3D=1 (стабильнее на Radeon HD5650)
- WINE_DISABLE_KERNEL_WRITEWATCH=1
- wine-server persistent mode
- Автозагрузка при старте GNOME
- Оптимизирован под X11 + Radeon

### Power Tuning Daemon
- Автоматическое регулирование CPU частоты
- Термальный контроль: 75°C/85°C пороги
- NetBSD-style power management

### pkgsrc Integration
- NetBSD пакеты в FreeBSD
- PKG_PATH настроен на /usr/pkgsrc/packages/All
- Автоподхват новых пакетов

### GNOME 50 + X11
- start-gnome с XDG_SESSION_TYPE=X11
- gsettings: анимации выключены, compositor disabled
- .xinitrc готов к использованию
- Интеграция с runit + hybrid-init

### Microkernel Boot Mode
- `microkernel-boot.sh` - изоляция сервисов (NetBSD Capsicum-style)
- Каждый сервис в отдельном окружении
- Автоматический sandboxing

### Self-Healing Init (X-KERNEL фишка!)
- `self-heal-daemon.sh` - авто-восстановление сервисов
- При падении: finish → restart
- 30-секундный интервал проверки
- Лог в `/var/log/heal.log`

### Fast Boot Splash
- `fast-splash.sh` - мгновенный splash
- Framebuffer logo во время X11 старта
- Настроено в loader.conf

### ZeroTier Gaming Network
- `zerotier-gaming/run` - low latency VPN
- Оптимизирован для мультиплеера
- Автозапуск при старте GNOME

### Автозагрузка GNOME
- `runit_enable="YES"` в rc.conf
- `wine_proton_enable="YES"` для гейминга
- `power_tune_enable="YES"` для thermal control
- Драйвер radeonkms загружается до GDM

## Финальная установка:

```sh
# После базовой установки
cp config/sysctl/acer-travelmate.conf /etc/sysctl.conf.local
chmod +x post-install.sh && ./post-install.sh

# Проверить Radeon
kldstat | grep radeon

# Запустить GNOME
startx
# ИЛИ через гибридный init
hybird-init.sh
# ИЛИ через runit
svscanboot &
service-wrapper.sh --gnome
```

## Wine-Proton диагностика:

```sh
# Проверить сервис
/usr/local/bin/service-wrapper.sh --runit wine-proton status

# Посмотреть лог
cat /var/log/services/wine-proton.log

# power-tune диагностика
/usr/local/bin/service-wrapper.sh --runit power-tune status
sysctl hw.acpi.thermal.tz0.temperature

# GPU switch статус
/usr/local/bin/service-wrapper.sh --runit gpu-switch status
sysctl hw.acpi.battery.percentage

# Wine cache
ls -la ~/.cache/wine/

# Self-heal лог
tail -f /var/log/heal.log
```

## Автозагрузка GNOME - идеальная настройка:

```sh
# Эти сервисы запустятся в правильном порядке:
# 1. Radeon KMS драйвер
# 2. dbus → avahi → wine-proton → gpu-switch → wine-cache → power-tune  
# 3. GDM → GNOME
# 4. self-heal daemon следит за всеми

# Проверить статус всех сервисов:
for svc in dbus gdm wine-proton power-tune gpu-switch wine-cache instant-ntp game-profiler zerotier-gaming; do
    echo "$svc: $(/usr/local/bin/service-wrapper.sh --runit $svc status)"
done
```