<p align="center">
  <img src="assets/hero.svg" alt="voidinator — Declarative by default. Lilac by choice." width="100%">
</p>

Personal NixOS flake for **voidinator**: NixOS 26.11, Hyprland in Lua, Home Manager, Noctalia, and the LILAC palette.

<table>
  <tr>
    <td align="center" width="50%">
      <img src="assets/screenshots/desktop.jpg" alt="Hyprland desktop with LILAC-noctalia bar and customized wallpaper" width="100%">
      <br><sub>quiet · desktop environment with Noctalia bar</sub>
    </td>
    <td align="center" width="50%">
      <img src="assets/limine.jpg" alt="Limine boot loader — LILAC theme, transparent terminal and NixOS logo" width="100%">
      <br><sub>boot · LILAC palette 16:9 resolution</sub>
    </td>
  </tr>
  <tr>
    <td align="center" width="50%">
      <img src="assets/screenshots/terminal.png" alt="Kitty terminal running fastfetch with LILAC color palette" width="56%">
      <br><sub>fastfetch · NixOS 26.11 AMOLED black + LILAC accents</sub>
    </td>
    <td align="center" width="50%">
      <img src="assets/screenshots/ly_display.jpg" alt="Noctalia display manager showing LILAC palette on Hyprland" width="56%">
      <br><sub>display · Noctalia bar with LILAC window controls</sub>
    </td>
  </tr>
</table>

<p align="center">
  <img src="assets/palette.svg" alt="LILAC palette swatches" width="100%">
</p>

## Layout

```text
.
├── flake.nix                  # inputs, identity, formatter, ly check, hosts
├── hosts/voidinator/          # host identity, hardware, boot, graphics
├── modules/nixos/             # NixOS modules, one concern per file
├── modules/home/              # Home Manager modules and Hyprland config
├── checks/                    # Ly .dur format check
├── assets/                    # hero, palette, boot/ly art, screenshots
├── scripts/                   # helper scripts
├── AGENTS.md                  # repo conventions
└── flake.lock
```

The username, git name and git email are declared once in `flake.nix` and passed to NixOS and Home Manager. Hyprland's Lua config is `modules/home/hyprland/hyprland.lua`.

## Another machine

**Important**: GTK theme, Qt theming and most Zen preferences and extensions are not declared in this config. The setup has not been tested with a fresh user or a clean install.

### Fresh install from the NixOS installer

1. **Partition and mount**: boot a NixOS live medium, partition the disk, and mount at `/mnt`:
   ```bash
   # Example: create EFI (512M) and root partitions
   sudo fdisk /dev/sdX
   sudo mkfs.fat -F32 /dev/sdX1
   sudo mount /dev/sdX2 /mnt
   sudo nixos-generate-config --root /mnt
   ```

2. **Clone the repo** and add the host folder:
   ```bash
   git clone https://github.com/Anirudh-K96/nixos-config.git /mnt/etc/nixos
   sudo mkdir -p /mnt/etc/nixos/voidinator
   sudo cp -r /etc/nixos/hosts/voidinator /mnt/etc/nixos/voidinator
   ```

3. **Set username, git identity, disk and bus IDs** in `hosts/voidinator/default.nix` and `hosts/voidinator/graphics.nix`:
   - Set `username`, `hostname`, `timezone`, `system.stateVersion`
   - Set GPU bus IDs in `graphics.nix`
   - Set `boot.resumeDevice` if needed
   - Keep `boot.loader.limine.secureBoot.enable = false;` until first boot works

4. **Warn to back up dbx before clearing keys**: Before enabling Secure Boot, back up the dbx database:
   ```bash
   sudo sbctl backup
   # Firmware-level backup of dbx is also recommended
   ```

5. **Keep Secure Boot off** in `hosts/voidinator/default.nix`:
   ```nix
   boot.loader.limine.secureBoot.enable = false;
   ```

6. **Install NixOS**:
   ```bash
   sudo nixos-install --flake /etc/nixos/#voidinator
   ```

7. **Set the user password**:
   ```bash
   sudo passwd <username>
   ```

8. **Reboot**:
   ```bash
   reboot
   ```

9. **Enable Secure Boot** after first successful boot into firmware (machine must be in Setup Mode):
   ```bash
   sudo sbctl create-keys
   sudo sbctl enroll-keys -m -f
   # Set `boot.loader.limine.secureBoot.enable = true;` and rebuild
   sudo nixos-rebuild switch --flake .#voidinator
   # Reboot and enable Secure Boot in firmware
   ```
   *Verify with `sbctl status` and `sbctl verify`.*

10. **Every command above is marked untested** — review for your specific hardware before running. Adjust disk partitions, GPU IDs, and host settings as needed.

- `assets/lilac-blackhole-braille-balanced.dur` (Ly login animation) is built for 1366x768 displays.
- `assets/limine.jpg` (Limine boot art) is 16:9.
- Noctalia community templates (`spicetify`, `neovim`, `obsidian`, `zed`, `discord`, `hyprtoolkit`) and the `noctalia/screen_recorder` plugin download from the network on first run, so first login needs internet. `shell.offline_mode = true` prevents these downloads.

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
