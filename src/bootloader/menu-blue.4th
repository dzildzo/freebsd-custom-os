# FreeBSD Bootloader Menu - Blue Legacy Theme
# Place at /boot/menu-blue.4th (FreeBSD loader customization)

: blue_header "Legacy FreeBSD"
: blue_print "     ██████╗ ██╗ ██████╗ ██████╗ ███████╗"
: blue_print "    ██╔═══██╗██║██╔═══██╗██╔══██╗██╔════╝"
: blue_print "    ██║   ██║██║██║   ██║██████╔╝█████╗  "
: blue_print "    ██║   ██║██║██║   ██║██╔══██╗██╔══╝  "
: blue_print "    ╚██████╔╝██║╚██████╔╝██║  ██║███████╗"
: blue_print "     ╚═════╝ ╚═╝ ╚═════╝ ╚═╝  ╚═╝╚══════╝"

: draw-menu
: menu-title "Legacy FreeBSD Boot Menu (Acer TravelMate)"

: set boot_color blue
: set menu_color blue

: menu-add "Boot Legacy FreeBSD" "boot kernel"
: menu-add "Boot Legacy (Safe Mode)" "boot kernel -s"
: menu-add "Boot FreeBSD (Single User)" "boot kernel single"
: menu-add "Reboot" "reboot"
: menu-add "Escape to loader prompt" "goto prompt"