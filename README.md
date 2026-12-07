<p align="center">
  <img src="assets/logo.png" alt="Caelaris Linux Logo" width="160">
</p>

<h1 align="center">Caelaris Linux</h1>

<p align="center">
  <strong>Next-Generation Arch-Based Operating System for High-Performance Gaming, Productivity & Modern Hardware</strong>
</p>

<p align="center">
  <a href="https://caelaris.vercel.app"><img src="https://img.shields.io/badge/Website-caelaris.vercel.app-8b5cf6?style=for-the-badge&logo=vercel&logoColor=white" alt="Official Website"></a>
  <a href="https://github.com/kurokai-kun/caelaris-linux/actions/workflows/build.yml"><img src="https://img.shields.io/github/actions/workflow/status/kurokai-kun/caelaris-linux/build.yml?branch=main&label=x86_64%20Build&style=for-the-badge&logo=github" alt="x86_64 CI Build Status"></a>
  <a href="https://github.com/kurokai-kun/caelaris-linux/actions/workflows/build-arm64-pc.yml"><img src="https://img.shields.io/github/actions/workflow/status/kurokai-kun/caelaris-linux/build-arm64-pc.yml?branch=main&label=ARM64%20Build&style=for-the-badge&logo=github" alt="ARM64 CI Build Status"></a>
  <a href="https://github.com/kurokai-kun/caelaris-linux/releases"><img src="https://img.shields.io/badge/Architecture-x86__64%20%7C%20ARM64-blue?style=for-the-badge" alt="Architecture"></a>
  <a href="https://archlinux.org"><img src="https://img.shields.io/badge/Base-Arch%20Linux%20Rolling-1793d1?style=for-the-badge&logo=arch-linux&logoColor=white" alt="Arch Linux Base"></a>
  <img src="https://img.shields.io/badge/Desktops-Hyprland%20%7C%20Plasma%206%20%7C%20GNOME-6366f1?style=for-the-badge" alt="Desktops">
  <img src="https://img.shields.io/badge/License-GPL--3.0-orange?style=for-the-badge" alt="License">
</p>

---

## 🌌 Overview

**Caelaris Linux** is a modern, rolling-release operating system built upon the rock-solid foundation of Arch Linux. Engineered for enthusiasts, gamers, creators, and developers, Caelaris delivers out-of-the-box hardware acceleration, low-latency responsiveness, and a unified tri-desktop experience (KDE Plasma 6, GNOME 4x, and Hyprland dynamic tiling) across modern x86_64 PCs and ARM64 devices.

<p align="center">
  <img src="assets/preview.png?v=4" alt="Caelaris Linux Website & Desktop Preview" width="100%">
</p>

---

## ⚡ Key Highlights

### 🎨 Tri-Desktop Architecture in One Operating System
* **KDE Plasma 6, GNOME 4x, and Hyprland**: All three distinct desktop environments are packaged out of the box. Select your preferred environment directly from the modern SDDM login screen, the installer, or hot-switch on the fly.
* **Hyprland Dynamic Tiling**:
  * **Why It Is Used**: Traditional stacking desktops (KDE/GNOME) often create window clutter and rely heavily on manual mouse window management. Hyprland brings automated dynamic window tiling, fluid bezier animations, and extreme keyboard-driven efficiency (`Super + Return` for terminal, `Super + Space` for launcher, `Super + S` for Hot Switcher). It eliminates the dozens of hours normally required to manually configure and rice Hyprland on Arch Linux.
  * **What Is the Use of Adding It**: Provides developers, sysadmins, and competitive gamers with an ultra-low-latency Wayland environment consuming under 400MB RAM at idle, freeing maximum CPU/GPU resources for compilation and gaming while giving users the freedom to switch back to traditional KDE or GNOME at any moment.
* **Interactive Hot Switcher (`caelaris-switch-desktop`)**: Instantly toggle between KDE Plasma 6, GNOME, and Hyprland in under 2 seconds during live preview or on your installed system without rebooting.
* **Zero Application Clutter**: Intelligent desktop filtering ensures desktop-specific applications don't clutter alternative application drawers.
* **Modern Wayland by Default**: Ultra-smooth animations, fractional scaling, and multi-monitor variable refresh rate (VRR) support across all three environments.

### 🎮 High-Performance Gaming & Low-Latency Tuning
* **Valve VRAM Management & dmemcg-booster (Natalie Vock Optimization)**: Integrates Valve contractor Natalie Vock's revolutionary Device Memory Control Groups (`dmemcg`) architecture and `dmemcg-booster` daemon. Prioritizes foreground games over background applications when video memory is saturated on GPUs with 8 GB of VRAM or less, preventing background apps (browsers, Electron, Discord) from stealing VRAM and eliminating game stutter caused by TTM eviction into system RAM via GTT (Graphics Translation Table).
* **Cross-Desktop Dynamic VRAM Booster (`caelaris-vram-booster`)**: Real-time foreground focus monitor natively supporting KDE Plasma 6, GNOME 4x, and Hyprland, dynamically assigning `dmem.low` memory protection reservations to active games.
* **Low-Latency Scheduling & `sched-ext` (`caelaris-scheduler`)**: Ships with Arch's `scx-scheds` (`sched-ext` eBPF scheduler framework) out of the box. Switch live or persistently between `scx_lavd` (gaming/low-latency), `scx_bpfland`, `scx_rusty`, `scx_flash`, or default `EEVDF` via `sudo caelaris-scheduler`.
* **Optional CPU-Optimized Repos & `linux-cachyos` BORE Kernel (`caelaris-optimize-cpu`)**: Run `sudo caelaris-optimize-cpu` to automatically detect `x86-64-v3` / `x86-64-v4` (AVX2/AVX-512) support, enable CachyOS LTO/PGO/BOLT optimized repositories, and install `linux-cachyos` (BORE scheduler) — with safe automatic `x86-64-v1` fallback on older CPUs or VMs.
* **Memory & Storage Optimization**: Pre-configured `vm.max_map_count=2147483642` eliminates crashes and allocation bottlenecks in modern DirectX 12, Unreal Engine 5, and Proton/Wine gaming titles.
* **ZRAM with zstd Compression**: High-speed memory compression prevents out-of-memory slowdowns and eliminates disk-thrashing hitches during heavy gameplay.
* **GameMode Pre-Integrated**: Automatically sets CPU governors to peak performance, boosts GPU frequencies, and isolates background processes when launching games.
* **Cutting-Edge Graphics Pipeline**: Ships with the latest Mesa Vulkan drivers (including ACO shader compilation for AMD, Turnip for Snapdragon Adreno, and Apple AGX for Apple Silicon) plus Wayland direct tearing protocol support.

### 💿 Custom Graphical Installer (`caelaris-installer-gui`)
* **Modern Glassmorphic Wizard**: Fast, intuitive installer built with Python 3 and PyQt6.
* **Smart Btrfs Layout & Rollbacks (`grub-btrfs`)**: One-click automatic partitioning with subvolumes (`@`, `@home`, `@snapshots`), zstd compression, and `snapper` + `grub-btrfs` so every `pacman` update creates bootable rollback entries directly inside GRUB. Standard Ext4 is also available.
* **Custom Obsidian Glass GRUB & Plymouth Boot**: Replaces the legacy plain-text GRUB screen with a bespoke 1080p/4K frosted-glass GRUB theme (`/usr/share/grub/themes/caelaris`), `os-prober` dual-boot detection, a minimal pulsing Caelaris Plymouth splash on installed systems, and architecture-aware EFI fallback (`BOOTX64.EFI` / `BOOTAA64.EFI`).

### 🛡️ Security, Signed Repo & Native Applications
* **PGP-Signed `[caelaris]` Pacman Repository & UFW Firewall**: Native tools (`caelaris-tools`, `caelaris-grub-theme`, `caelaris-keyring`) are packaged and Ed25519 PGP-signed (`SigLevel = Required DatabaseOptional`) for full `pacman -Qo` / `pacman -Syu` tracking, paired with a pre-enabled `ufw` desktop firewall (`deny incoming`, `allow outgoing`) and out-of-the-box CUPS printing + Bluetooth.
* **Caelaris Store (`caelaris-store`)**: Unified software center with live search across Arch/`[caelaris]` (`pacman`), Flathub, and AUR (`yay`), real-time download speed (MB/s), live ETA, and 1-click updates.
* **Caelaris Defender (`caelaris-defender`)**: Local download & script heuristic scanner checking for suspicious patterns and disguised ELF binaries without collecting telemetry.
* **Caelaris About & Settings (`caelaris-about`)**: System dashboard displaying hardware specifications, live `sched-ext` scheduler controls, UFW firewall toggle, Btrfs snapshot status, and 1-click OS updates.
* **Caelaris Welcome (`caelaris-welcome`)**: Onboarding hub with automatic GPU driver detection (`nvidia-open-dkms`, AMD RADV, Intel QuickSync), 1-click `reflector` fastest mirror ranking, `sched-ext` / `x86-64-v3/v4` BORE tuning, and manual Btrfs snapshots.

### 💻 Multi-Architecture Hardware Support
* **x86_64 Flagship**: Optimized for modern gaming PCs, Intel/AMD custom rigs, and laptops.
* **ARM64 Laptops & PCs**: Native support for Apple Silicon Macs (M1/M2/M3/M4 via UTM & Asahi) and Qualcomm Snapdragon X Elite Copilot+ laptops.
* **Raspberry Pi & SBCs**: Dedicated builds for Raspberry Pi 5, 4, and 3B+.
* **Cloud & Server Editions**: Lean, headless images with Cloud-Init automation for hypervisors, VPS, and homelabs.

---

## ⚖️ Why Caelaris? (How It Compares to Other Distros)

Linux users frequently ask: *"Why not just use Arch, CachyOS, or Nobara?"* Here is how Caelaris fundamentally differs in architecture, target hardware, and design philosophy:

| Feature / Architecture | **Caelaris Linux** | **CachyOS** | **Nobara Linux** | **Vanilla Arch** |
| :--- | :--- | :--- | :--- | :--- |
| **Architectural Focus** | **Dual Flagship: x86_64 & Native ARM64 PCs** *(Snapdragon X Elite, Apple Silicon, etc.)* | x86_64 micro-architecture *(ARM is experimental / secondary)* | x86_64 only | Raw upstream x86_64 *(ARM is a separate community port)* |
| **Default Workflow** | **Pure Hyprland dynamic tiling + Waybar** *(< 400MB idle RAM)* with tri-desktop option | Traditional KDE Plasma / GNOME / Hyprland | Heavily customized KDE Plasma / GNOME | No desktop by default *(CLI)* |
| **Memory & Kernel Tuning** | **Valve `dmemcg` VRAM Booster + `sched-ext` (`scx-scheds`) + optional `x86-64-v3/v4` BORE (`caelaris-optimize-cpu`)** | BORE / EEVDF schedulers & `x86-64-v3/v4` compiler flags | WineSync / Fsync patched kernel & bundled launchers | Upstream generic kernel defaults |
| **System Delivery** | **Dedicated Python/PyQt6 GUI installer** + automated Btrfs subvolumes & quiet boot | Calamares installer | Calamares installer | Manual CLI `archinstall` / manual pacstrap |
| **Ecosystem Tools** | In-house Store, Defender, Updater & Hot-Switcher | CachyOS Package Installer & kernel manager | Nobara Welcome, Driver & Update manager | Upstream Arch tools (`pacman`) |
| **Continuous Integration** | Automated multi-arch GitHub Actions builds + QEMU UEFI smoke-tests & PGP-signed `[caelaris]` repo | Hosted package build infrastructure | Custom Fedora RPM build coprs | Official package maintainers |

> [!TIP]
> **Not a "Post-Install Script Distro"**: Caelaris is built from source using automated ISO generation workflows (`mkarchiso` & `pacstrap` matrices), custom device-tree handling for ARM64 laptops, kernel memory management daemons, and an independent suite of native system applications.

---

## 📥 Downloads & Official Releases

All release images are generated via automated, transparent GitHub Actions CI workflows.

| Edition | Target Hardware | Format | Download |
| :--- | :--- | :--- | :--- |
| **Flagship Edition** | Standard 64-bit PCs & Laptops (Intel / AMD) | Hybrid ISO (UEFI & BIOS) | [Download (x86_64)](https://github.com/kurokai-kun/caelaris-linux/releases/tag/rolling-release) |
| **ARM64 Laptop & PC** | Snapdragon X Elite Copilot+ PCs & Apple Silicon (UTM / Asahi) | Multi-part Hybrid ISO | [Download (ARM64 PC)](https://github.com/kurokai-kun/caelaris-linux/releases/tag/arm64-pc-release) |
| **Raspberry Pi** | Raspberry Pi 5, 4, 400 & 3B+ | Raw Disk Image (`.img.xz`) | [Download (RPi)](https://github.com/kurokai-kun/caelaris-linux/releases/tag/rpi-arm64-release) |
| **Cloud Edition** | Proxmox, OpenStack, KVM/QEMU, AWS EC2, Hetzner | Cloud-Init ISO | [Download (Cloud)](https://github.com/kurokai-kun/caelaris-linux/releases/tag/cloud-release) |
| **Server Edition** | Bare-metal & Virtualized Headless Servers | Minimal CLI ISO | [Download (Server)](https://github.com/kurokai-kun/caelaris-linux/releases/tag/server-release) |

> [!NOTE]
> For multi-part ISO releases (e.g. ARM64 Laptop & PC), download all part files and run `combine.bat` on Windows or `cat caelaris-*.iso.part-* > caelaris.iso` on macOS/Linux.

---

## 🚀 Quick Installation Guide

### 1. Create a Bootable Drive
Write the downloaded ISO image to a USB flash drive (minimum 8 GB recommended):
* **Recommended Utility (Cross-Platform)**: [Ventoy](https://www.ventoy.net/) (simply copy the `.iso` file onto the drive).
* **Alternative (Windows)**: [Rufus](https://rufus.ie/) (select *DD Image mode* if prompted).
* **Alternative (Linux / macOS)**:
  ```bash
  sudo dd if=caelaris.iso of=/dev/sdX bs=4M status=progress oflag=sync
  ```

### 2. Boot & Explore
1. Insert the USB drive and boot your computer (access your BIOS/UEFI boot menu via `F12`, `F11`, `F10`, or `Del`).
2. Select **Caelaris Linux** from the bootloader menu.
3. The live environment will load into an interactive live session. Feel free to test your hardware, Wi-Fi, display, and audio.

### 3. Launch the Installer
1. Click **Install Caelaris Linux** on the desktop.
2. Follow the setup wizard to choose your storage drive, partition layout (Btrfs or Ext4), username, and primary desktop session.
3. When the installation finishes, reboot and remove your USB installation drive.

---

## 🔒 Security & Privacy by Design

* **100% Open Source & Auditable**: Built transparently in public GitHub Actions environments.
* **Zero Telemetry**: No user tracking, behavioral analytics, or background data collection.
* **Clean State Guarantee**: Live build processes purge machine-specific identifiers (`/etc/machine-id`) and host SSH keys, ensuring unique, secure keys are generated on each user's machine at first boot.
* **Cryptographic Verification**: Every release includes official SHA256 checksums to verify download integrity before flashing.

---

## 🛠️ Building from Source

Caelaris Linux images can be built automatically via GitHub Actions or locally in an Arch Linux environment:

```bash
# Clone the repository
git clone https://github.com/kurokai-kun/caelaris-linux.git
cd caelaris-linux

# Make build scripts executable
chmod +x scripts/*.sh

# Build the Flagship KDE or GNOME ISO locally (requires Arch Linux with archiso installed)
sudo ./scripts/build.sh kde
```

---

<p align="center">
  <sub>Caelaris Linux is developed and maintained by the Caelaris Community. Built with Arch Linux.</sub>
</p>