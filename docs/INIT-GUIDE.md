# runit + systemd Hybrid Init - Legacy FreeBSD Guide

## Usage

```sh
# Start services (auto-runs on boot via rc.conf)
/usr/local/bin/service-wrapper.sh --graphical

# Or use hybrid init
/usr/local/sbin/hybrid-init.sh start

# Individual services via sv command
/usr/local/bin/service-wrapper.sh --runit dbus start
/usr/local/bin/service-wrapper.sh --runit gdm start
/usr/local/bin/service-wrapper.sh --runit gdm status
```

## Service directories

```
/var/service/
├── dbus/
│   └── run          # dbus-daemon start script
├── gdm/
│   └── run          # GDM with Radeon preload
├── avahi_daemon/
│   └── run          # mDNS service
└── gnome-session/
    └── run          # GNOME with X11 env
```

## systemd units

```
/etc/systemd/system/
├── gdm.service       # Display manager
├── gnome-legacy.service # GNOME 50 X11 wrapper
└── dbus.service       # Message bus
```

## Boot sequence

1. FreeBSD bootloader (stage1)
2. Kernel LEGACY-LAPTOP loads
3. rc.conf triggers GDM
4. GDM loads Radeon driver
5. GNOME 50 starts on X11

## For your Acer TravelMate B15P

```sh
# Check services
/usr/local/bin/service-wrapper.sh status gdm

# If GNOME won't start, debug:
export MUTTER_DEBUG_FORCE_RANDR_BACKEND=1
export XDG_SESSION_TYPE=X11
startx
```