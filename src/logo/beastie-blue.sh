# ASCII FreeBSD Beastie - Blue Colorized for Legacy Edition
# Terminal width: 42 chars, height: 10 lines

ascii_beastie_main() {
    printf '\033[34m'
    cat << 'EOF'
        ╔═══════════════════════════════════╗
        ║   ███╗   ███╗███████╗███████╗   ║
        ║   ████╗ ████║██╔════╝██╔════╝   ║
        ║   ██╔████╔██║█████╗  █████╗     ║
        ║   ██║╚██╔╝██║██╔══╝  ██╔══╝     ║
        ║   ██║ ╚═╝ ██║███████╗███████╗   ║
        ║   ╚═╝     ╚═╝╚══════╝╚══════╝   ║
        ║                                 ║
        ║  Legacy FreeBSD Edition           ║
        ║  For Acer TravelMate B15P         ║
        ╚═══════════════════════════════════╝
EOF
    printf '\033[0m'
}

# For neofetch, add to ~/.config/neofetch/config.conf:
# image_source="$(pwd)/blue-beastie-ascii"
# image_colors=(4 4 4 4 4)