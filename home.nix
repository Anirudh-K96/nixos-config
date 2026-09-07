{ inputs, pkgs, ... }:

{
  home.username = "anirudh";
  home.homeDirectory = "/home/anirudh";
  home.stateVersion = "26.05";

  imports = [
    inputs.zen-browser.homeModules.default
    ./home/fish.nix
    ./home/starship.nix
    #./home/gnome.nix
    ./home/spicetify.nix
    ./home/kitty.nix
    ./home/noctalia.nix
    ./home/hyprland.nix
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
    signal-desktop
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
  ];

  programs.home-manager.enable = true;

  programs.zen-browser = {
    enable = true;
    setAsDefaultBrowser = true;
    policies = {
      DisableTelemetry = true;
      DisableAppUpdate = true;
    };
  };
}
