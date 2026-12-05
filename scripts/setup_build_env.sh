#!/usr/bin/env bash
set -euo pipefail

echo "=========================================================="
echo " Setting up Caelaris Build Environment (Arch Linux / CI)  "
echo "=========================================================="

echo "[1/3] Refreshing pacman keyring & mirrors..."
pacman -Sy --noconfirm archlinux-keyring
pacman-key --init
pacman-key --populate archlinux
if [ -f "shared/airootfs/usr/share/pacman/keyrings/caelaris.gpg" ]; then
    mkdir -p /usr/share/pacman/keyrings
    cp -f shared/airootfs/usr/share/pacman/keyrings/caelaris.* shared/airootfs/usr/share/pacman/keyrings/caelaris-trusted /usr/share/pacman/keyrings/ 2>/dev/null || true
    pacman-key --populate caelaris || true
fi
pacman -Syu --noconfirm

echo "[2/3] Installing archiso build dependencies..."
pacman -S --needed --noconfirm archiso arch-install-scripts git base-devel dosfstools squashfs-tools syslinux librsvg grub ttf-dejavu

echo "[3/3] Build environment setup complete!"
echo "=========================================================="
