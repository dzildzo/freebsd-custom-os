# Debugging checklist for Radeon HD5650 + GNOME on FreeBSD

## Boot issues
- [ ] Check BIOS settings: enable both graphics (Intel + Radeon)
- [ ] At boot prompt: `set hint.radeon.0.disabled=0`
- [ ] Verify: `kenv | grep radeon`

## X11 startup
```sh
# Check driver loaded
kldstat | grep -E "(radeon|drm)"

# Manual X11 start
Xorg -configure
Xorg -config /root/xorg.conf.new

# Check DRI
LIBGL_DEBUG=verbose glxinfo | grep -i direct
```

## GNOME 50 X11 specific
```sh
# If Wayland still tries to start
export XDG_SESSION_TYPE=X11
export GDK_BACKEND=x11
export CLUTTER_BACKEND=x11

# Disable Mutter Wayland backend
env MUTTER_DEBUG_FORCE_RANDR_BACKEND=1 gnome-shell --replace
```

## Performance tweaks
```sh
# Reduce compositor load
gsettings set org.gnome.mutter paint-synchronization-mode 'none'

# CPU governor
sysctl dev.cpu.0.freq_driver=acpi_perf
sysctl dev.cpu.0.freq=1200  # Max for i3 M370
```

## Log locations
- X11: /var/log/Xorg.0.log
- GNOME: ~/.xsession-errors
- Kernel: dmesg