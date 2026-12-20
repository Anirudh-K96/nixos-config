# Home Manager entry point.
{ inputs, pkgs, ... }:

{
  imports = [
    inputs.zen-browser.homeModules.default
    ./fish.nix
    ./starship.nix
    ./spicetify.nix
    ./kitty.nix
    ./noctalia.nix
    ./hyprland
    ./zen-browser.nix
    ./git.nix
    ./packages.nix
  ];

  # --- Home identity ---
  home.username = "anirudh";
  home.homeDirectory = "/home/anirudh";
  home.stateVersion = "26.05";

  # --- Pointer cursor ---
  home.pointerCursor = {
    package = pkgs.bibata-cursors;
    name = "Bibata-Modern-Classic";
    size = 24;
    gtk.enable = true;
    x11.enable = true;
    hyprcursor.enable = true;
  };
}
