#!/usr/bin/env bash
set -euo pipefail

EDITION="${1:-kde}"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(dirname "$SCRIPT_DIR")"
WORK_DIR="/tmp/caelaris-work-${EDITION}"
OUT_DIR="${ROOT_DIR}/out"

if [[ "$EDITION" != "kde" && "$EDITION" != "gnome" ]]; then
    echo "Usage: sudo ./build.sh [kde|gnome]"
    exit 1
fi

if [[ $EUID -ne 0 ]]; then
    echo "Error: mkarchiso requires root privileges. Please run with sudo."
    exit 1
fi

echo "=========================================================="
echo " Building Caelaris Linux - Edition: ${EDITION^^}          "
echo "=========================================================="

PROFILE_SRC="${ROOT_DIR}/profiles/${EDITION}"
BUILD_PROFILE="/tmp/caelaris-profile-${EDITION}"

rm -rf "$BUILD_PROFILE" "$WORK_DIR"
mkdir -p "$BUILD_PROFILE"

# 1. Copy official archiso releng profile as baseline
if [ -d "/usr/share/archiso/configs/releng" ]; then
    echo "Copying archiso releng bootloader baseline..."
    cp -r /usr/share/archiso/configs/releng/. "$BUILD_PROFILE/"
fi

# 2. Overlay our edition-specific profile
cp -r "${PROFILE_SRC}/." "$BUILD_PROFILE/"

# 3. Append baseline, shared, and edition packages
if [ -f "/usr/share/archiso/configs/releng/packages.x86_64" ]; then
    cat "/usr/share/archiso/configs/releng/packages.x86_64" >> "${BUILD_PROFILE}/packages.x86_64"
fi
cat "${ROOT_DIR}/shared/packages.common" >> "${BUILD_PROFILE}/packages.x86_64"
cat "${PROFILE_SRC}/packages.x86_64" >> "${BUILD_PROFILE}/packages.x86_64"

# 4. Filter unwanted packages (beeps, accessibility speech clutter, memtest, edk2-shell, breeze-plymouth) and deduplicate
sed -i -E '/^(livecd-sounds|espeakup|brltty|memtest86\+|memtest86\+-efi|edk2-shell|virtualbox-guest-utils-nox|breeze-plymouth)$/d' "${BUILD_PROFILE}/packages.x86_64"
sort -u "${BUILD_PROFILE}/packages.x86_64" -o "${BUILD_PROFILE}/packages.x86_64"
sed -i '/^[[:space:]]*#/d; /^[[:space:]]*$/d' "${BUILD_PROFILE}/packages.x86_64"

# 5. Overlay shared pacman.conf
cp "${ROOT_DIR}/shared/pacman.conf" "${BUILD_PROFILE}/pacman.conf"

# 6. Overlay shared airootfs files
if [ -d "${ROOT_DIR}/shared/airootfs" ]; then
    mkdir -p "${BUILD_PROFILE}/airootfs"
    cp -r "${ROOT_DIR}/shared/airootfs/." "${BUILD_PROFILE}/airootfs/"
fi

# 7. Copy Calamares configuration to /etc/calamares
mkdir -p "${BUILD_PROFILE}/airootfs/etc/calamares"
cp -r "${ROOT_DIR}/installer/calamares/." "${BUILD_PROFILE}/airootfs/etc/calamares/"

# 8. Inject custom os-release branding
mkdir -p "${BUILD_PROFILE}/airootfs/etc"
cp "${ROOT_DIR}/shared/branding/os-release" "${BUILD_PROFILE}/airootfs/etc/os-release"

# 9. Configure Silent, Clutter-Free Bootloader Menus (UEFI & BIOS)
echo "Configuring bootloader entries for Caelaris Linux..."

# Strip any residual splash, play, or audible beep directives across all bootloader configs
find "${BUILD_PROFILE}" -type f \( -name "*.conf" -o -name "*.cfg" \) -exec sed -i \
    -e 's/Arch Linux/Caelaris Linux/g' \
    -e 's/archlinux/caelaris/g' \
    -e 's/splash//g' \
    -e '/^[[:space:]]*play /d' \
    -e 's/beep on/beep 0/g' \
    -e 's/beep no/beep 0/g' \
    -e 's/beep 1/beep 0/g' {} + 2>/dev/null || true

# A. UEFI systemd-boot configuration (handles both modern loader/ and legacy efiboot/loader/)
for loader_dir in "${BUILD_PROFILE}/loader" "${BUILD_PROFILE}/efiboot/loader"; do
    if [ -d "$loader_dir" ]; then
        mkdir -p "${loader_dir}/entries"
        # Purge upstream archiso clutter (speech, memtest, uefi-shell, copy-to-ram)
        rm -rf "${loader_dir}/entries/"* 2>/dev/null || true

        cat > "${loader_dir}/loader.conf" << 'EOF'
timeout 12
default 01-caelaris.conf
beep off
console-mode max
EOF

        cat > "${loader_dir}/entries/01-caelaris.conf" << 'EOF'
title   Caelaris Linux
linux   /%INSTALL_DIR%/boot/x86_64/vmlinuz-linux
initrd  /%INSTALL_DIR%/boot/intel-ucode.img
initrd  /%INSTALL_DIR%/boot/amd-ucode.img
initrd  /%INSTALL_DIR%/boot/x86_64/initramfs-linux.img
options archisobasedir=%INSTALL_DIR% archisolabel=%ARCHISO_LABEL% systemd.unit=graphical.target desktop=plasma quiet loglevel=3 rd.udev.log_level=3 plymouth.enable=0 modprobe.blacklist=pcspkr,snd_pcsp systemd.unified_cgroup_hierarchy=1 split_lock_mitigate=0 amd_pstate=active
EOF

        cat > "${loader_dir}/entries/02-caelaris-safe.conf" << 'EOF'
title   Caelaris Linux (Safe Graphics / Fallback)
linux   /%INSTALL_DIR%/boot/x86_64/vmlinuz-linux
initrd  /%INSTALL_DIR%/boot/intel-ucode.img
initrd  /%INSTALL_DIR%/boot/amd-ucode.img
initrd  /%INSTALL_DIR%/boot/x86_64/initramfs-linux.img
options archisobasedir=%INSTALL_DIR% archisolabel=%ARCHISO_LABEL% systemd.unit=graphical.target desktop=plasma nomodeset quiet plymouth.enable=0 modprobe.blacklist=pcspkr,snd_pcsp
EOF
    fi
done

# B. BIOS Syslinux configuration
if [ -d "${BUILD_PROFILE}/syslinux" ]; then
    # Purge upstream archiso clutter (memtest, HDT, speech, PXE)
    rm -f "${BUILD_PROFILE}/syslinux"/*speech* "${BUILD_PROFILE}/syslinux"/*memtest* "${BUILD_PROFILE}/syslinux"/*hdt* "${BUILD_PROFILE}/syslinux"/archiso_pxe* 2>/dev/null || true

    cat > "${BUILD_PROFILE}/syslinux/syslinux.cfg" << 'EOF'
DEFAULT loadconfig

LABEL loadconfig
  CONFIG archiso_sys.cfg
EOF

    cat > "${BUILD_PROFILE}/syslinux/archiso_head.cfg" << 'EOF'
UI vesamenu.c32
DEFAULT caelaris
PROMPT 0
TIMEOUT 120
MENU TITLE Caelaris Linux
MENU BACKGROUND splash.png
MENU COLOR border       30;44   #40ffffff #a0000000 std
MENU COLOR title        1;36;44 #9033ccff #a0000000 std
MENU COLOR sel          7;37;40 #e0ffffff #20ffffff all
MENU COLOR unsel        37;44   #50ffffff #a0000000 std
MENU COLOR help         37;40   #c0ffffff #a0000000 std
MENU COLOR timeout_msg  37;40   #80ffffff #00000000 std
MENU COLOR timeout      1;37;40 #c0ffffff #00000000 std
EOF

    cat > "${BUILD_PROFILE}/syslinux/archiso_sys.cfg" << 'EOF'
INCLUDE archiso_head.cfg
INCLUDE archiso_sys-linux.cfg
INCLUDE archiso_tail.cfg
EOF

    # Empty archiso_tail.cfg to keep syslinux boot menu completely uncluttered (no extra reboot/poweroff items)
    : > "${BUILD_PROFILE}/syslinux/archiso_tail.cfg"

    # Strip audible ASCII bell characters (\x07) and prompt beeps from all syslinux configs
    find "${BUILD_PROFILE}/syslinux" -type f -exec sed -i 's/\x07//g' {} + 2>/dev/null || true

    cat > "${BUILD_PROFILE}/syslinux/archiso_sys-linux.cfg" << 'EOF'
LABEL caelaris
TEXT HELP
Boot Caelaris Linux live desktop.
ENDTEXT
MENU LABEL Caelaris Linux
LINUX /%INSTALL_DIR%/boot/x86_64/vmlinuz-linux
INITRD /%INSTALL_DIR%/boot/intel-ucode.img,/%INSTALL_DIR%/boot/amd-ucode.img,/%INSTALL_DIR%/boot/x86_64/initramfs-linux.img
APPEND archisobasedir=%INSTALL_DIR% archisolabel=%ARCHISO_LABEL% systemd.unit=graphical.target desktop=plasma quiet loglevel=3 rd.udev.log_level=3 systemd.show_status=0 vt.global_cursor_default=0 plymouth.enable=0 modprobe.blacklist=pcspkr,snd_pcsp systemd.unified_cgroup_hierarchy=1 split_lock_mitigate=0 amd_pstate=active

LABEL caelaris_safe
TEXT HELP
Boot Caelaris Linux with basic safe graphics mode.
ENDTEXT
MENU LABEL Caelaris Linux (Safe Graphics)
LINUX /%INSTALL_DIR%/boot/x86_64/vmlinuz-linux
INITRD /%INSTALL_DIR%/boot/intel-ucode.img,/%INSTALL_DIR%/boot/amd-ucode.img,/%INSTALL_DIR%/boot/x86_64/initramfs-linux.img
APPEND archisobasedir=%INSTALL_DIR% archisolabel=%ARCHISO_LABEL% systemd.unit=graphical.target desktop=plasma nomodeset quiet loglevel=3 rd.udev.log_level=3 systemd.show_status=0 vt.global_cursor_default=0 plymouth.enable=0 modprobe.blacklist=pcspkr,snd_pcsp
EOF
fi

# C. GRUB configuration (UEFI & BIOS) with Custom Caelaris Obsidian Glass Theme
GRUB_THEME_AIROOTFS="${BUILD_PROFILE}/airootfs/usr/share/grub/themes/caelaris"
if [ -d "${GRUB_THEME_AIROOTFS}" ]; then
    if command -v grub-mkfont >/dev/null 2>&1; then
        [ -f /usr/share/fonts/TTF/DejaVuSans.ttf ] && \
            grub-mkfont -s 18 -n "Caelaris Sans" -o "${GRUB_THEME_AIROOTFS}/caelaris-sans-18.pf2" /usr/share/fonts/TTF/DejaVuSans.ttf 2>/dev/null || true
        [ -f /usr/share/fonts/TTF/DejaVuSans.ttf ] && \
            grub-mkfont -s 14 -n "Caelaris Sans" -o "${GRUB_THEME_AIROOTFS}/caelaris-sans-14.pf2" /usr/share/fonts/TTF/DejaVuSans.ttf 2>/dev/null || true
        [ -f /usr/share/fonts/TTF/DejaVuSansMono.ttf ] && \
            grub-mkfont -s 14 -n "Caelaris Mono" -o "${GRUB_THEME_AIROOTFS}/caelaris-mono-14.pf2" /usr/share/fonts/TTF/DejaVuSansMono.ttf 2>/dev/null || true
    fi
    if [ -d "${BUILD_PROFILE}/grub" ]; then
        mkdir -p "${BUILD_PROFILE}/grub/themes/caelaris"
        cp -rf "${GRUB_THEME_AIROOTFS}/." "${BUILD_PROFILE}/grub/themes/caelaris/"
    fi
fi

find "${BUILD_PROFILE}" -type f \( -name "grub.cfg" -o -name "loopback.cfg" \) -exec sh -c '
    cat > "$1" << "EOF"
set default="0"
set timeout=5

if [ -f /boot/grub/themes/caelaris/theme.txt ]; then
    insmod all_video
    insmod gfxterm
    insmod png
    set gfxmode=1920x1080x32,auto
    terminal_output gfxterm
    if [ -f /boot/grub/themes/caelaris/caelaris-sans-18.pf2 ]; then
        loadfont /boot/grub/themes/caelaris/caelaris-sans-18.pf2
    fi
    if [ -f /boot/grub/themes/caelaris/caelaris-sans-14.pf2 ]; then
        loadfont /boot/grub/themes/caelaris/caelaris-sans-14.pf2
    fi
    if [ -f /boot/grub/themes/caelaris/caelaris-mono-14.pf2 ]; then
        loadfont /boot/grub/themes/caelaris/caelaris-mono-14.pf2
    fi
    set theme=/boot/grub/themes/caelaris/theme.txt
fi

menuentry "Caelaris Linux" --class caelaris --class kde --class gnu-linux --class gnu --class os {
    set gfxpayload=keep
    linux /%INSTALL_DIR%/boot/x86_64/vmlinuz-linux archisobasedir=%INSTALL_DIR% archisolabel=%ARCHISO_LABEL% systemd.unit=graphical.target desktop=plasma quiet loglevel=3 rd.udev.log_level=3 systemd.show_status=0 vt.global_cursor_default=0 plymouth.enable=0 modprobe.blacklist=pcspkr,snd_pcsp systemd.unified_cgroup_hierarchy=1 split_lock_mitigate=0 amd_pstate=active
    initrd /%INSTALL_DIR%/boot/intel-ucode.img /%INSTALL_DIR%/boot/amd-ucode.img /%INSTALL_DIR%/boot/x86_64/initramfs-linux.img
}

menuentry "Caelaris Linux (Safe Graphics / Fallback)" --class caelaris --class gnu-linux {
    set gfxpayload=keep
    linux /%INSTALL_DIR%/boot/x86_64/vmlinuz-linux archisobasedir=%INSTALL_DIR% archisolabel=%ARCHISO_LABEL% systemd.unit=graphical.target desktop=plasma nomodeset quiet loglevel=3 rd.udev.log_level=3 systemd.show_status=0 vt.global_cursor_default=0 plymouth.enable=0 modprobe.blacklist=pcspkr,snd_pcsp
    initrd /%INSTALL_DIR%/boot/intel-ucode.img /%INSTALL_DIR%/boot/amd-ucode.img /%INSTALL_DIR%/boot/x86_64/initramfs-linux.img
}

submenu "Advanced Boot Options" {
    menuentry "Boot Installed Operating System" --class disk --class os {
        insmod chain
        insmod part_gpt
        insmod part_msdos
        insmod fat
        insmod btrfs
        insmod ext2
        search --no-floppy --file --set=root /EFI/Caelaris/grubx64.efi
        if [ -f ($root)/EFI/Caelaris/grubx64.efi ]; then
            chainloader ($root)/EFI/Caelaris/grubx64.efi
        else
            search --no-floppy --file --set=root /EFI/BOOT/BOOTX64.EFI
            if [ -f ($root)/EFI/BOOT/BOOTX64.EFI ]; then
                chainloader ($root)/EFI/BOOT/BOOTX64.EFI
            else
                search --no-floppy --file --set=root /boot/grub/grub.cfg
                configfile ($root)/boot/grub/grub.cfg
            fi
        fi
    }

    if [ "$grub_platform" = "efi" ]; then
        menuentry "UEFI Firmware Settings" --class uefi {
            fwsetup
        }
    fi
}
EOF
' _ {} \;

# 10. Configure Graphical Boot & Display Manager
mkdir -p "${BUILD_PROFILE}/airootfs/etc/systemd/system/graphical.target.wants"
mkdir -p "${BUILD_PROFILE}/airootfs/etc/systemd/system/multi-user.target.wants"
ln -sf /usr/lib/systemd/system/graphical.target "${BUILD_PROFILE}/airootfs/etc/systemd/system/default.target"
ln -sf /etc/systemd/system/caelaris-live-setup.service "${BUILD_PROFILE}/airootfs/etc/systemd/system/graphical.target.wants/caelaris-live-setup.service"
ln -sf /usr/lib/systemd/system/sddm.service "${BUILD_PROFILE}/airootfs/etc/systemd/system/display-manager.service"
ln -sf /usr/lib/systemd/system/sddm.service "${BUILD_PROFILE}/airootfs/etc/systemd/system/graphical.target.wants/sddm.service"
ln -sf /dev/null "${BUILD_PROFILE}/airootfs/etc/systemd/system/getty@tty1.service" 2>/dev/null || true

# Configure SDDM with stable display server and pre-configured autologin
mkdir -p "${BUILD_PROFILE}/airootfs/etc/sddm.conf.d"
cat > "${BUILD_PROFILE}/airootfs/etc/sddm.conf.d/autologin.conf" << 'EOF'
[Autologin]
User=liveuser
Session=plasma
Relogin=false
EOF

cat > "${BUILD_PROFILE}/airootfs/etc/sddm.conf.d/10-general.conf" << 'EOF'
[General]
DisplayServer=wayland
HaltCommand=/usr/bin/systemctl poweroff
RebootCommand=/usr/bin/systemctl reboot

[Theme]
Current=breeze
CursorTheme=breeze_cursors

[Wayland]
SessionDir=/usr/share/wayland-sessions

[X11]
SessionDir=/dev/null
EOF
rm -f "${BUILD_PROFILE}/airootfs/etc/sddm.conf.d/10-wayland.conf" 2>/dev/null || true

# Mask plymouth services completely so systemd never hangs waiting on splash daemon
for unit in plymouth-start.service plymouth-quit.service plymouth-quit-wait.service plymouth-reboot.service plymouth-poweroff.service plymouth-halt.service plymouth-kexec.service plymouth-switch-root.service; do
    ln -sf /dev/null "${BUILD_PROFILE}/airootfs/etc/systemd/system/${unit}" 2>/dev/null || true
done

# Mask benign systemd-loop@ service on CD-ROM to silence loopback block device log
ln -sf /dev/null "${BUILD_PROFILE}/airootfs/etc/systemd/system/systemd-loop@.service" 2>/dev/null || true

# Mask reflector service on ISO so offline boots never report [FAILED]
ln -sf /dev/null "${BUILD_PROFILE}/airootfs/etc/systemd/system/reflector.service" 2>/dev/null || true

# Enable VirtualBox, VMware & UTM / QEMU Guest Services for display scaling & acceleration
mkdir -p "${BUILD_PROFILE}/airootfs/etc/systemd/system/multi-user.target.wants"
ln -sf /usr/lib/systemd/system/vboxservice.service "${BUILD_PROFILE}/airootfs/etc/systemd/system/multi-user.target.wants/vboxservice.service" 2>/dev/null || true
ln -sf /usr/lib/systemd/system/vmtoolsd.service "${BUILD_PROFILE}/airootfs/etc/systemd/system/multi-user.target.wants/vmtoolsd.service" 2>/dev/null || true
ln -sf /usr/lib/systemd/system/vmware-vmblock-fuse.service "${BUILD_PROFILE}/airootfs/etc/systemd/system/multi-user.target.wants/vmware-vmblock-fuse.service" 2>/dev/null || true
ln -sf /usr/lib/systemd/system/spice-vdagentd.service "${BUILD_PROFILE}/airootfs/etc/systemd/system/multi-user.target.wants/spice-vdagentd.service" 2>/dev/null || true
ln -sf /usr/lib/systemd/system/ananicy-cpp.service "${BUILD_PROFILE}/airootfs/etc/systemd/system/multi-user.target.wants/ananicy-cpp.service" 2>/dev/null || true
ln -sf /usr/lib/systemd/system/ufw.service "${BUILD_PROFILE}/airootfs/etc/systemd/system/multi-user.target.wants/ufw.service" 2>/dev/null || true
ln -sf /usr/lib/systemd/system/bluetooth.service "${BUILD_PROFILE}/airootfs/etc/systemd/system/multi-user.target.wants/bluetooth.service" 2>/dev/null || true
ln -sf /usr/lib/systemd/system/cups.service "${BUILD_PROFILE}/airootfs/etc/systemd/system/multi-user.target.wants/cups.service" 2>/dev/null || true
ln -sf /usr/lib/systemd/system/power-profiles-daemon.service "${BUILD_PROFILE}/airootfs/etc/systemd/system/multi-user.target.wants/power-profiles-daemon.service" 2>/dev/null || true
ln -sf /etc/systemd/system/dmemcg-booster.service "${BUILD_PROFILE}/airootfs/etc/systemd/system/multi-user.target.wants/dmemcg-booster.service" 2>/dev/null || true
ln -sf /etc/systemd/system/caelaris-vram-booster.service "${BUILD_PROFILE}/airootfs/etc/systemd/system/multi-user.target.wants/caelaris-vram-booster.service" 2>/dev/null || true
ln -sf /etc/systemd/system/caelaris-defender.service "${BUILD_PROFILE}/airootfs/etc/systemd/system/multi-user.target.wants/caelaris-defender.service" 2>/dev/null || true

# Enable Caelaris clean shutdown handler across targets
mkdir -p "${BUILD_PROFILE}/airootfs/etc/systemd/system/basic.target.wants" "${BUILD_PROFILE}/airootfs/etc/systemd/system/shutdown.target.wants" "${BUILD_PROFILE}/airootfs/etc/systemd/system/reboot.target.wants" "${BUILD_PROFILE}/airootfs/etc/systemd/system/poweroff.target.wants" "${BUILD_PROFILE}/airootfs/etc/systemd/system/halt.target.wants"
ln -sf /etc/systemd/system/caelaris-shutdown-clean.service "${BUILD_PROFILE}/airootfs/etc/systemd/system/basic.target.wants/caelaris-shutdown-clean.service" 2>/dev/null || true
ln -sf /etc/systemd/system/caelaris-shutdown-clean.service "${BUILD_PROFILE}/airootfs/etc/systemd/system/shutdown.target.wants/caelaris-shutdown-clean.service" 2>/dev/null || true
ln -sf /etc/systemd/system/caelaris-shutdown-clean.service "${BUILD_PROFILE}/airootfs/etc/systemd/system/reboot.target.wants/caelaris-shutdown-clean.service" 2>/dev/null || true
ln -sf /etc/systemd/system/caelaris-shutdown-clean.service "${BUILD_PROFILE}/airootfs/etc/systemd/system/poweroff.target.wants/caelaris-shutdown-clean.service" 2>/dev/null || true
ln -sf /etc/systemd/system/caelaris-shutdown-clean.service "${BUILD_PROFILE}/airootfs/etc/systemd/system/halt.target.wants/caelaris-shutdown-clean.service" 2>/dev/null || true

# Ensure new Caelaris logo is deployed across all icon and branding paths
if [ -f "${ROOT_DIR}/assets/logo.png" ]; then
    mkdir -p "${BUILD_PROFILE}/airootfs/usr/share/pixmaps"
    cp -f "${ROOT_DIR}/assets/logo.png" "${BUILD_PROFILE}/airootfs/usr/share/pixmaps/caelaris-logo.png"
    cp -f "${ROOT_DIR}/assets/logo.png" "${BUILD_PROFILE}/airootfs/usr/share/pixmaps/distributor-logo.png"
    for sz in 32 48 64 128 256; do
        mkdir -p "${BUILD_PROFILE}/airootfs/usr/share/icons/hicolor/${sz}x${sz}/apps"
        cp -f "${ROOT_DIR}/assets/logo.png" "${BUILD_PROFILE}/airootfs/usr/share/icons/hicolor/${sz}x${sz}/apps/caelaris-logo.png"
    done
    mkdir -p "${BUILD_PROFILE}/airootfs/usr/share/icons/hicolor/256x256/apps"
    cp -f "${ROOT_DIR}/assets/logo.png" "${BUILD_PROFILE}/airootfs/usr/share/icons/hicolor/256x256/apps/distributor-logo.png"
    cp -f "${ROOT_DIR}/assets/logo.png" "${BUILD_PROFILE}/airootfs/usr/share/icons/hicolor/256x256/apps/start-here-kde.png"
    mkdir -p "${BUILD_PROFILE}/airootfs/usr/share/plymouth/themes/caelaris"
    cp -f "${ROOT_DIR}/assets/logo.png" "${BUILD_PROFILE}/airootfs/usr/share/plymouth/themes/caelaris/logo.png"
fi

# Ensure all scripts are executable
chmod +x "${BUILD_PROFILE}/airootfs/usr/bin/"* 2>/dev/null || true
# Clean Desktop Policy: No icons or software in advance; skel Desktop is empty
mkdir -p "${BUILD_PROFILE}/airootfs/etc/skel/Desktop"
rm -rf "${BUILD_PROFILE}/airootfs/etc/skel/Desktop"/* 2>/dev/null || true

# Live Preview: ONLY the install option is kept on liveuser desktop
mkdir -p "${BUILD_PROFILE}/airootfs/home/liveuser/Desktop"
rm -rf "${BUILD_PROFILE}/airootfs/home/liveuser/Desktop"/* 2>/dev/null || true
if [ -f "${BUILD_PROFILE}/airootfs/usr/share/applications/install-caelaris.desktop" ]; then
    cp -f "${BUILD_PROFILE}/airootfs/usr/share/applications/install-caelaris.desktop" "${BUILD_PROFILE}/airootfs/home/liveuser/Desktop/install-caelaris.desktop"
    chmod +x "${BUILD_PROFILE}/airootfs/home/liveuser/Desktop/install-caelaris.desktop" 2>/dev/null || true
fi

# Clean up any lingering switch-desktop entries or legacy sessions
rm -f "${BUILD_PROFILE}/airootfs/usr/share/applications/caelaris-switch-desktop.desktop" \
      "${BUILD_PROFILE}/airootfs/usr/share/wayland-sessions/caelestia.desktop" \
      "${BUILD_PROFILE}/airootfs/usr/share/wayland-sessions/hyprland.desktop" 2>/dev/null || true
rm -rf "${BUILD_PROFILE}/airootfs/usr/share/xsessions"/* 2>/dev/null || true

# Remove console autologin on tty1 so graphical display manager takes the screen
rm -rf "${BUILD_PROFILE}/airootfs/etc/systemd/system/getty@tty1.service.d"

# Privacy & Security: Ensure clean machine-id and no SSH host keys in ISO airootfs
truncate -s 0 "${BUILD_PROFILE}/airootfs/etc/machine-id" 2>/dev/null || true
rm -f "${BUILD_PROFILE}/airootfs"/etc/ssh/ssh_host_* 2>/dev/null || true

# Deduplicate files owned by [caelaris] pacman packages (caelaris-keyring, caelaris-tools, caelaris-grub-theme)
# so pacstrap installs them cleanly without 'exists in filesystem' conflicts
rm -rf "${BUILD_PROFILE}/airootfs/usr/bin" \
       "${BUILD_PROFILE}/airootfs/usr/share/pixmaps" \
       "${BUILD_PROFILE}/airootfs/usr/share/grub/themes/caelaris" \
       "${BUILD_PROFILE}/airootfs/etc/sysctl.d" \
       "${BUILD_PROFILE}/airootfs/etc/modprobe.d" \
       "${BUILD_PROFILE}/airootfs/etc/udev/rules.d" \
       "${BUILD_PROFILE}/airootfs/etc/security/limits.d" 2>/dev/null || true
rm -f "${BUILD_PROFILE}/airootfs/usr/share/applications"/caelaris-*.desktop \
      "${BUILD_PROFILE}/airootfs/usr/share/polkit-1/actions/org.caelaris.store.policy" \
      "${BUILD_PROFILE}/airootfs/usr/share/pacman/keyrings"/caelaris* \
      "${BUILD_PROFILE}/airootfs/etc/pacman.d/cachyos-mirrorlist" \
      "${BUILD_PROFILE}/airootfs/etc/pacman.d/caelaris-mirrorlist" 2>/dev/null || true

mkdir -p "$OUT_DIR"

echo "Running mkarchiso validation and build..."
mkarchiso -v -w "$WORK_DIR" -o "$OUT_DIR" "$BUILD_PROFILE"

# Ensure generated ISO filename strictly never contains "kde"
for iso in "${OUT_DIR}"/*kde*.iso; do
    if [ -f "$iso" ]; then
        new_iso="${iso//-kde/}"
        echo "Normalizing ISO filename: $iso -> $new_iso"
        mv "$iso" "$new_iso"
    fi
done

echo "=========================================================="
echo " ISO Generated successfully in: ${OUT_DIR}                "
echo "=========================================================="
