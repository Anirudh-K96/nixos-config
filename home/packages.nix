# Home Manager user packages.
{ pkgs, ... }:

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
    libreoffice-fresh
    qbittorrent
    pfetch
    nautilus
    kicad
    mpv
  ];
}
