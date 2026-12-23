<p align="center">
  <img src="assets/hero.svg" alt="voidinator — Declarative by default. Lilac by choice." width="100%">
</p>

<p align="center">
  <img src="https://img.shields.io/badge/NixOS-26.11_Zokor-4c3a70?style=for-the-badge&logo=nixos&logoColor=e8d8ff&labelColor=110d1a" alt="NixOS 26.11 Zokor">
  <img src="https://img.shields.io/badge/Nix-Flakes-4c3a70?style=for-the-badge&logo=nixos&logoColor=e8d8ff&labelColor=110d1a" alt="Nix Flakes">
  <img src="https://img.shields.io/badge/Home_Manager-release_26.11-4c3a70?style=for-the-badge&logo=nixos&logoColor=e8d8ff&labelColor=110d1a" alt="Home Manager release 26.11">
  <img src="https://img.shields.io/badge/Hyprland-4c3a70?style=for-the-badge&logo=hyprland&logoColor=e8d8ff&labelColor=110d1a" alt="Hyprland">
  <br>
  <img src="https://img.shields.io/badge/Wayland-compositor-4c3a70?style=for-the-badge&logo=wayland&logoColor=e8d8ff&labelColor=110d1a" alt="Wayland compositor">
  <img src="https://img.shields.io/badge/Noctalia-shell-4c3a70?style=for-the-badge&labelColor=110d1a" alt="Noctalia shell">
  <img src="https://img.shields.io/badge/Lua-Hyprland_config-4c3a70?style=for-the-badge&logo=lua&logoColor=e8d8ff&labelColor=110d1a" alt="Lua Hyprland config">
  <img src="https://img.shields.io/badge/GLSL-screen_shader-4c3a70?style=for-the-badge&logo=opengl&logoColor=e8d8ff&labelColor=110d1a" alt="GLSL screen shader">
  <br>
  <img src="https://img.shields.io/badge/Fish-shell-4c3a70?style=for-the-badge&logo=fishshell&logoColor=e8d8ff&labelColor=110d1a" alt="Fish shell">
  <img src="https://img.shields.io/badge/Kitty-terminal-4c3a70?style=for-the-badge&logo=kitty&logoColor=e8d8ff&labelColor=110d1a" alt="Kitty terminal">
  <img src="https://img.shields.io/badge/Zen_Browser-daily_driver-4c3a70?style=for-the-badge&logo=zenbrowser&logoColor=e8d8ff&labelColor=110d1a" alt="Zen Browser daily driver">
  <img src="https://img.shields.io/badge/Zed-editor-4c3a70?style=for-the-badge&logo=zedindustries&logoColor=e8d8ff&labelColor=110d1a" alt="Zed editor">
</p>

Personal NixOS flake for **voidinator**, a Dell Latitude 3420. One host, one user, one `flake.lock`: NixOS 26.11 on stable nixpkgs, Hyprland in Lua, Home Manager on `release-26.11`, and a slightly unreasonable amount of care put into a purple terminal.

---

## Desktop

One 1366×768 panel, Intel integrated graphics, and just enough compositor effects to make `SUPER + SHIFT + C` worth pressing.

<table>
  <tr>
    <td align="center" width="50%">
      <img src="assets/screenshots/desktop.jpg" alt="Clean Hyprland desktop with Noctalia bar, weather widget, and a rainy Seattle skyline wallpaper" width="100%">
      <br>
      <sub><b>quiet</b> · Noctalia bar, weather, and the overcast skyline</sub>
    </td>
    <td align="center" width="50%">
      <img src="assets/screenshots/workflow.jpg" alt="Tiled Hyprland desktop with Kitty, Zed editing flake.nix, and OpenCode Desktop" width="100%">
      <br>
      <sub><b>in use</b> · Kitty, Zed on <code>flake.nix</code>, OpenCode Desktop</sub>
    </td>
  </tr>
  <tr>
    <td colspan="2" align="center">
      <img src="assets/screenshots/terminal.png" alt="Fastfetch in Kitty showing NixOS 26.11, host, kernel, uptime, packages, and memory" width="56%">
      <br>
      <sub><b>fastfetch</b> · NixOS 26.11 on <code>voidinator</code>, served in AMOLED black and LILAC</sub>
    </td>
  </tr>
</table>

## LILAC

Not Catppuccin Mocha in a trench coat — **LILAC** is a custom [Noctalia](https://github.com/noctalia-dev/noctalia) palette declared via Home Manager in `home/noctalia.nix` and built around near-black surfaces, soft lilacs, one rose accent, and a little mint. It shows up across the screenshots, Kitty's 16-color scheme in `home/kitty.nix`, and the Starship prompt in `home/starship.nix`.

<p align="center">
  <img src="assets/palette.svg" alt="LILAC palette swatches: #000000 base, #110D1A surface, #4C3A70 overlay, #B58FFF iris, #D8B4FF lilac, #E0C1FF rose, #C79AFF subtle, #E8D8FF foreground, #FF6F9B love, #A8E6CF mint" width="100%">
</p>

## What's inside

### Declarative desktop

- **NixOS 26.11 (Zokor)** — stable `nixpkgs` and Home Manager `release-26.11` pinned in `flake.nix`; a separate `nixpkgs-unstable` input feeds newer toys like Noctalia and OpenCode Desktop.
- **Hyprland in Lua** — monitors, smooth curves and springs, dwindle layout, binds, and window rules live in `home/hyprland/hyprland.lua`, ending with `require("noctalia").apply_theme()` so Noctalia's color templates reach the compositor.
- **Noctalia shell** — bar, launcher, control center, notifications, wallpaper, weather, and the `noctalia/screen_recorder` plugin.
- **Terminal that matches** — Kitty with GeistMono Nerd Font, AMOLED-black background, 75% opacity, and the LILAC 16-color palette; Fish starts clean with `pfetch`; Starship adds git, language, time, and command-duration segments.
- **Toggleable screen shader** — `home/hyprland/screen-tune.glsl` gives the whole display a gentle **×1.10 saturation** and **×1.05 contrast** nudge. `SUPER + SHIFT + C` flips `decoration.screen_shader` at runtime.

### Apps, declared

- **Daily drivers** — Zen Browser, Zed, Neovim, Obsidian, Vesktop, Proton VPN, Proton Pass, qBittorrent, mpv, Luciole, and GitHub CLI.
- **Media kit** — OBS Studio, Kdenlive, `gpu-screen-recorder`, LibreOffice, and Spicetify with the Comfy theme plus `adblock`, `shuffle`, `fullScreen`, and `coverAmbience`.
- **EEE coursework** — KiCad, GCC, `clang-tools`, LibreOffice, and `nixd`/`nixfmt` for editing this flake itself.

### Laptop manners

- **Hardware** — Dell Latitude 3420 with Intel integrated graphics and Intel media/VA-API drivers.
- **Power** — suspends on lid close then hibernates after 2 minutes asleep; `power-profiles-daemon` and `upower`.
- **Small details** — `keyd` maps Right Shift to `/`, Bluetooth via `blueman`, NetworkManager with Wi-Fi powersave, and ModemManager off.
- **Boot** — Limine as the UEFI bootloader with Secure Boot signing via `sbctl`, `/boot` on a dedicated FAT32 ESP, and a Windows Boot Manager chainload entry.

## Repo map

```text
.
├── AGENTS.md                  # repo conventions for coding agents
├── opencode.jsonc             # OpenCode configuration
├── flake.nix                  # NixOS 26.11, unstable, Home Manager, Zen, Spicetify, Noctalia
├── flake.lock
├── scripts/
│   └── openrouter-refresh.py
├── hosts/
│   └── voidinator/            # host entrypoint + hardware-configuration.nix
├── modules/nixos/             # boot, power, graphics, networking, desktop, services...
├── home/
│   ├── hyprland/
│   │   ├── hyprland.lua       # Hyprland in Lua
│   │   └── screen-tune.glsl   # saturation / contrast screen shader
│   ├── fish.nix
│   ├── starship.nix
│   ├── kitty.nix
│   ├── noctalia.nix
│   ├── zen-browser.nix
│   ├── spicetify.nix
│   ├── git.nix
│   ├── packages.nix
│   └── default.nix
└── assets/                    # animated hero, palette strip, logo, screenshots
```

## Keys worth knowing

| Keys | Action |
| :--- | :--- |
| `SUPER + Return` | Open Kitty |
| `SUPER + Space` | Toggle Noctalia launcher |
| `SUPER + A` | Open Noctalia control center |
| `SUPER + Escape` | Toggle session menu |
| `SUPER + S` | Toggle scratchpad (`special:magic`) |
| `SUPER + SHIFT + C` | Toggle the screen saturation shader |
| `SUPER + SHIFT + R` | Toggle Noctalia screen recorder |
| `SUPER + V` / `SUPER + F` | Float / fullscreen active window |
| `Print` | Region screenshot via Noctalia |

## Rebuild

```bash
git clone https://github.com/Anirudh-K96/nixos-config.git /etc/nixos
cd /etc/nixos

nix flake check
nixos-rebuild build --flake .#voidinator
sudo nixos-rebuild switch --flake .#voidinator
```

Inside Fish there are a few small conveniences:

| Alias | What it does |
| :--- | :--- |
| `rebuild` | `sudo nixos-rebuild switch --flake /etc/nixos/#voidinator` |
| `update` | `cd /etc/nixos`, `nix flake update`, then `rebuild` |
| `refresh-icons` | Rebuilds the GTK hicolor icon cache after icon changes |
| `sync` | Stages, commits, and pushes all changes in `/etc/nixos` |

> [!WARNING]
> **This is a personal config, not a distribution.** Change the hostname, user, `hardware-configuration.nix`, and the resume UUID/kernel parameters in `modules/nixos/boot.nix` before switching your own machine — other laptops have opinions about `stateVersion` and swap.

> [!NOTE]
> `system.stateVersion` and `home.stateVersion` are intentionally still `"26.05"`. They track the compatibility defaults from the original install, not the current channel; `flake.nix` is what moves the system to 26.11.

---

<p align="center">
  <sub><b>Declared in Nix. Rendered on Wayland. Kept in LILAC.</b></sub><br>
  <sub><a href="https://github.com/Anirudh-K96/nixos-config">Anirudh-K96/nixos-config</a> · <code>voidinator</code></sub>
</p>
