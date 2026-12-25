<p align="center">
  <img src="assets/hero.svg" alt="voidinator — Declarative by default. Lilac by choice." width="100%">
</p>

Personal NixOS flake for **voidinator**: NixOS 26.11, Hyprland in Lua, Home Manager, Noctalia, and the LILAC palette.

<table>
  <tr>
    <td align="center" width="50%">
      <img src="assets/screenshots/desktop.jpg" alt="Hyprland desktop with Noctalia bar and wallpaper" width="100%">
      <br><sub>quiet · desktop and Noctalia bar</sub>
    </td>
    <td align="center" width="50%">
      <img src="assets/screenshots/workflow.jpg" alt="Tiled Hyprland desktop with Kitty, Zed, and OpenCode Desktop" width="100%">
      <br><sub>in use · Kitty, Zed, OpenCode Desktop</sub>
    </td>
  </tr>
  <tr>
    <td colspan="2" align="center">
      <img src="assets/screenshots/terminal.png" alt="Fastfetch in Kitty" width="56%">
      <br><sub>fastfetch · NixOS 26.11 in AMOLED black and LILAC</sub>
    </td>
  </tr>
</table>

<p align="center">
  <img src="assets/palette.svg" alt="LILAC palette swatches" width="100%">
</p>

## Layout

```text
.
├── flake.nix                  # inputs, username, formatter, ly check, hosts
├── hosts/voidinator/          # host identity, hardware, boot, GPU bus IDs
├── modules/nixos/             # NixOS modules, one concern per file
├── modules/home/              # Home Manager modules and Hyprland config
├── checks/                    # Ly .dur format check
├── assets/                    # hero, palette, boot/ly art, screenshots
├── scripts/                   # helper scripts
├── AGENTS.md                  # repo conventions
└── flake.lock
```

The username is declared once as `username` in `flake.nix` and passed to both NixOS and Home Manager. Hyprland's Lua config is `modules/home/hyprland/hyprland.lua`.

## Another machine

1. **Copy the host folder** and point the flake at it:

   ```bash
   git clone https://github.com/Anirudh-K96/nixos-config.git /etc/nixos
   cd /etc/nixos
   cp -r hosts/voidinator hosts/<host>
   ```

   In `flake.nix`, set `username` and add a `nixosConfigurations.<host>` entry whose `modules = [ ./hosts/<host> ];` (the existing `voidinator` attribute shows the shape). If the host name changes, update the `#voidinator` in the Fish aliases in `modules/home/fish.nix`.

2. **Generate `hardware-configuration.nix`** for the new machine:

   ```bash
   sudo nixos-generate-config --root /mnt
   cp /mnt/etc/nixos/hardware-configuration.nix hosts/<host>/hardware-configuration.nix
   ```

   Set the real disk IDs in `hosts/<host>/hardware-configuration.nix` and `hosts/<host>/default.nix` (`boot.resumeDevice`). This repo puts the FAT32 ESP at `/boot`; adjust `boot.loader.efi.efiSysMountPoint` in `modules/nixos/boot.nix` and the `/boot` filesystem entry if your ESP lives elsewhere.

3. **Change host settings** in `hosts/<host>/default.nix`: hostname, timezone, `system.stateVersion`, resume UUID, GPU bus IDs from `lspci` (`PCI:bus:device:function`), and the Limine Windows entry (remove it if not dual-booting). Also set `home.stateVersion` in `modules/home/default.nix`.

4. **Change your identity**: `username` in `flake.nix` and git `user.name` / `user.email` in `modules/home/git.nix`.

5. **Check monitors and input** in `modules/home/hyprland/hyprland.lua` (output, mode, scale, monitor-specific rules).

6. **Start with Secure Boot disabled**: set `boot.loader.limine.secureBoot.enable = false;` in `hosts/<host>/default.nix` until the first boot works. Then:

   ```bash
   git add -A
   nix fmt
   nix flake check
   sudo nixos-rebuild switch --flake .#<host>
   ```

### Enabling Secure Boot

Secure Boot in this setup signs Limine with `sbctl`:

1. In firmware settings, clear/reset Secure Boot keys so the machine is in **Setup Mode** (the menu name varies by vendor).
2. On NixOS, generate and enroll your keys (keep `-m` if you dual-boot Windows or need Microsoft-signed option ROMs):

   ```bash
   sudo sbctl create-keys
   sudo sbctl enroll-keys -m -f
   ```

3. Set `boot.loader.limine.secureBoot.enable = true;`, rebuild with `sudo nixos-rebuild switch --flake .#<host>`, then reboot into firmware and enable Secure Boot.
4. Verify with `sbctl status` and `sbctl verify`.

## Rebuild

```bash
git add -A
nix fmt
nix flake check
nixos-rebuild build --flake .#voidinator   # build only
sudo nixos-rebuild switch --flake .#voidinator
```

[![GitHub](https://img.shields.io/badge/Anirudh-K96/nixos-config-4c3a70?style=flat-square&labelColor=110d1a)](https://github.com/Anirudh-K96/nixos-config)
