# Contributing to Caelaris Linux

Thank you for your interest in contributing to **Caelaris Linux**!

## Repository Structure

* `shared/` — Shared `pacman.conf`, `packages.common`, branding, and `airootfs/` overlay configurations & native utilities.
* `profiles/` — Edition profiles (`kde`, `gnome`, `server`, `cloud`).
* `packaging/` — Arch `PKGBUILD` definitions for `[caelaris]` (`caelaris-keyring`, `caelaris-tools`, `caelaris-grub-theme`).
* `installer/` — Calamares & `caelaris-installer-gui` configuration modules.
* `scripts/` — ISO & image build orchestrators (`build.sh`, `build_arm64_pc.sh`, `build_server.sh`, `build_cloud.sh`, `build_rpi.sh`).
* `.github/workflows/` — Automated CI workflows for ISOs, QEMU UEFI smoke-tests, and `[caelaris]` repo builds.

## Building Locally (Arch Linux)

```bash
git clone https://github.com/kurokai-kun/caelaris-linux.git
cd caelaris-linux
chmod +x scripts/*.sh

# Prepare build dependencies
sudo ./scripts/setup_build_env.sh

# Build Flagship x86_64 ISO (kde or gnome)
sudo ./scripts/build.sh kde
```

## Testing PKGBUILDs

```bash
cd packaging/caelaris-tools
CAELARIS_SRC="$(pwd)/../.." makepkg -s --noconfirm
```

## Pull Request Guidelines

1. Keep shell scripts POSIX/Bash compliant with Unix `LF` line endings.
2. Validate Python utilities (`caelaris-*`) with `python3 -m py_compile`.
3. Test changes in a VM (QEMU/VMware/UTM) before submitting PRs affecting bootloaders, `mkinitcpio`, or installers.
