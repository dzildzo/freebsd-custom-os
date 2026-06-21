# Cool features for Legacy FreeBSD

## 1. Boot splash for verbose boot
Add to /boot/loader.conf:
```
splash_bmp_load="YES"
bitmap_load="YES"
bitmap_name="LegacyBlue.bmp"
```

## 2. Custom Plymouth theme (FreeBSD splash)
Location: /usr/local/etc/plymouth/themes/legacy-blue/

## 3. Sound theme
Place in /usr/local/share/sounds/legacy-freebsd/

## 4. TTY colors
Add to /etc/profile:
```sh
# Legacy blue prompt
PS1='\[\033[34m\][Legacy]\[\033[0;32m\] \w \$ \[\033[0m\]'
```

## 5. System beep disabled (quiet laptop)
echo 'hw.syscons.bell=0' >> /etc/sysctl.conf