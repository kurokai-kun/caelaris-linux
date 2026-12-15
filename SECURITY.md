# Security Policy

## Repository & Package Signing

Official Caelaris Linux packages in the `[caelaris]` repository (`caelaris-keyring`, `caelaris-tools`, `caelaris-grub-theme`) are cryptographically signed with Ed25519 PGP signatures (`SigLevel = Required DatabaseOptional`).

* **Key ID / Fingerprint:** `BC169FF76A886002512BCC29E0943850793E5560`
* **Key UID:** `Caelaris Linux Repository <repo@caelarislinux.site>`
* **Keyring Package:** `caelaris-keyring` (`/usr/share/pacman/keyrings/caelaris.gpg`)

## Release Image Integrity

Every ISO and disk image published on GitHub Releases includes a `.sha256` checksum file:

```bash
sha256sum -c caelaris-linux-*.iso.sha256
```

## Security Defaults

* **UFW Firewall:** Pre-enabled (`deny incoming`, `allow outgoing`) on Desktop and Server editions.
* **Clean Live State:** `/etc/machine-id` is truncated and SSH host keys are removed during ISO generation so unique keys are generated per installation.
* **Zero Telemetry:** Caelaris Linux ships zero analytics, tracking daemons, or background data collection.

## Reporting a Vulnerability

If you discover a security vulnerability in Caelaris Linux packages, build scripts, or configurations, please open a private security advisory or report an issue at:

* https://github.com/kurokai-kun/caelaris-linux/security/advisories
* https://github.com/kurokai-kun/caelaris-linux/issues
