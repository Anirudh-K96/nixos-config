{ inputs, pkgs, ... }:

{
  home.username = "anirudh";
  home.homeDirectory = "/home/anirudh";
  home.stateVersion = "26.05";

  imports = [
    inputs.zen-browser.homeModules.default
    ./home/fish.nix
    ./home/starship.nix
    ./home/spicetify.nix
    ./home/kitty.nix
    ./home/noctalia.nix
    ./home/hyprland.nix
    ./home/zen-browser.nix
  ];

  home.packages = with pkgs; [
    fastfetch
    cmatrix
    dysk
    obsidian
    rose-pine-cursor
    zed-editor
    nixd
    nixfmt
    vesktop
    bibata-cursors
    tree
    kitty
    opencode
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

  programs.home-manager.enable = true;
  programs.gpu-screen-recorder.enable = true;

}
