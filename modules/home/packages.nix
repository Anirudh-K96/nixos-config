# Home Manager user packages.
{ pkgs, pkgs-unstable, ... }:

{
  # --- User packages ---
  home.packages = with pkgs; [
    fastfetch
    cmatrix
    dysk
    obsidian
    zed-editor
    nixd
    nixfmt
    vesktop
    tree
    proton-vpn
    proton-pass
    obs-studio
    kdePackages.kdenlive
    man-pages
    libreoffice
    qbittorrent
    pfetch
    pkgs-unstable.luciole
    kicad
    mpv
    playerctl
    fetch
    antigravity-ide
    cava
    opencode-desktop
    tela-icon-theme
  ];
}
