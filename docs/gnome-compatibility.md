# GNOME Compatibility Matrix

## X11 Support Status

| GNOME Version | X11 Support | Notes |
|---------------|-------------|-------|
| 2.x           | Full        | Too old |
| 3.0-3.38      | Full        | Recommended for legacy |
| 40+           | Wayland only| Need XWayland |

## Recommended Setup

### Option A: GNOME 3.38 + X11 (Stable)
```sh
# Packages needed
x11/gnome3
x11/xorg
x11-drivers/xf86-video-ati
graphics/mesa18  # Legacy Mesa
```

### Option B: GNOME 40+ + XWayland
```sh
# Requires patching
x11/gnome
x11/wayland
x11/xwayland
```

## Radeon HD5650 Requirements

Module loading order:
1. drm.ko
2. radeonkms.ko
3. inteldrm.ko (for switchable graphics)

Device hints in /boot/device.hints:
```
hint.radeon.0.at="pci0"
hint.radeon.0.legacy_video="1"
```