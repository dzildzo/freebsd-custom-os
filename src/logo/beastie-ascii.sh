#!/bin/bash
# Blue FreeBSD Beastie Logo - Legacy Edition
# For fastfetch/neofetch

# Blue ANSI color
BLUE='\033[34m'
CYAN='\033[36m'
RESET='\033[0m'

# Print logo
printf "${BLUE}"

cat << 'ART'
        ╔═══════════════════════════════════╗
        ║   ██╗   ██╗███████╗██╗██╗   ██╗   ║
        ║   ██║   ██║██╔════╝██║██║   ██║   ║
        ║   ██║   ██║███████╗██║██║   ██║   ║
        ║   ╚██╗ ██╔╝╚════█║██║██║   ██║   ║
        ║    ╚████╔╝ ███████║██║╚██████╔╝   ║
        ║     ╚═══╝  ╚══════╝╚═╝ ╚═════╝    ║
        ║                                   ║
        ║  Legacy Edition                     ║
        ║  Acer TravelMate B15P               ║
        ╚═══════════════════════════════════╝
ART

printf "${RESET}"

# For fastfetch config, add:
# -- Separator config
# -- Separator string: " • "
# -- Color separator: 4 (blue)