#!/bin/sh
# GNOME autostart configuration
# Place in /usr/local/etc/gdm/Init/Default

#!/bin/sh
# Set environment for Radeon HD5650
export vblank_mode=0
export LIBGL_ALWAYS_INDIRECT=0

# Disable heavy effects for i3 M370
export GDK_DEBUG=gl-disable-gles
export MESA_DEBUG=false

# Start GNOME session
exec /usr/local/bin/gnome-session