# System-wide package set.
{ pkgs, pkgs-unstable, ... }:

{
  # --- System packages ---
  environment.systemPackages = with pkgs; [
    neovim
    wget
    git
    gcc
    clang-tools
    powertop
    sbctl
    # Symlink Zed's 512x512 icon to additional hicolor sizes for icon lookup.
    (pkgs.runCommand "zed-extra-icons" { } ''
      mkdir -p $out/share/icons/hicolor/{48x48,64x64,96x96,128x128,256x256}/apps
      for size in 48x48 64x64 96x96 128x128 256x256; do
        ln -s ${pkgs.zed-editor}/share/icons/hicolor/512x512/apps/zed.png $out/share/icons/hicolor/$size/apps/zed.png
      done
    '')
    vulkan-tools
    mesa-demos
    libva-utils
    libnotify
    pkgs-unstable.opencode-desktop
  ];
}
