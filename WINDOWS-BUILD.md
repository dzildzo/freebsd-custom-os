# Сборка ISO на Windows

## Вариант 1: Через WSL2 + FreeBSD

```powershell
# 1. Установить FreeBSD в WSL2
wsl --install -d FreeBSD-14

# 2. Внутри FreeBSD WSL
sudo pkg update
sudo pkg install -y xorriso grub2 nasm qemu

# 3. Выполнить сборку (см. QUICKSTART.md)
```

## Вариант 2: QEMU + FreeBSD образ

1. Скачайте FreeBSD 14.x ISO
2. Запустите в QEMU:
```powershell
qemu-system-x86_64 -cdrom FreeBSD-14.2-RELEASE-amd64.iso -hda freebsd.qcow2 -m 4G
```
3. После установки - собрать ISO через `./build-full.sh`

## Вариант 3: FreeBSD LiveCD + Build

1. Загрузитесь с FreeBSD LiveCD
2. Монтируйте этот проект
3. Выполните `./build-full.sh`