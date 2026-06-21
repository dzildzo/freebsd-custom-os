#!/bin/sh
# start-gnome - Optimized GNOME startup via runit
# For Radeon HD5650 + i3 M370

# Source service wrapper functions
[ -x /usr/local/bin/service-wrapper.sh ] && . /usr/local/bin/service-wrapper.sh

# Start X11 with optimized settings
echo "Starting GNOME with runit..."

# Initialize runit
mkdir -p /var/service/.enabled
for svc in dbus gdm wine-proton; do
    [ -d "/var/service/$svc" ] && ln -sf "/var/service/$svc" "/var/service/.enabled/"
done

# Start runit daemon
if [ -x /usr/local/bin/svscanboot ]; then
    /usr/local/bin/svscanboot &
fi

# Launch GNOME
exec /usr/local/bin/startx