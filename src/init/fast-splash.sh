#!/bin/sh
# Fast boot splash - Framebuffer beastie logo
# Shows during X11 startup for instant boot feel

# Set framebuffer mode
vesafb="YES"
geom_fb_load="YES"

# Beastie logo in console
beastie_logo="/boot/beastie.64.framebuffer"

# Fast X11 transition
export STARTX_FAST=1
export DESKTOP_SESSION="gnome"
export GDMSESSION="gnome"
export XDG_CURRENT_DESKTOP="GNOME"

# No wait splash
exec xsetroot -cursor_name watch -bg "#000000" 2>/dev/null || true