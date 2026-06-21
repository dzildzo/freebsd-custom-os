#!/bin/sh
# GNOME QuickCheck - One-command diagnostics + launch
# FreeBSD/Legacy optimized

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

check_gpu() {
    if kldstat | grep -q radeon; then
        echo -e "${GREEN}✓${NC} Radeon KMS loaded"
    else
        echo -e "${RED}✗${NC} Radeon KMS missing"
    fi
}

check_services() {
    for svc in dbus gdm wine-proton; do
        if pgrep -f "$svc" >/dev/null 2>&1; then
            echo -e "${GREEN}✓${NC} $svc running"
        else
            echo -e "${YELLOW}!${NC} $svc not running"
        fi
    done
}

launch_gnome() {
    echo "Launching GNOME with optimized services..."
    /usr/local/bin/service-wrapper.sh --gnome
}

case "${1:-check}" in
    check) check_gpu; check_services ;;
    launch) launch_gnome ;;
    full) check_gpu; check_services; launch_gnome ;;
esac