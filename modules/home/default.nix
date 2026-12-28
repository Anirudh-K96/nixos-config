# Home Manager entry point.
{
  config,
  inputs,
  pkgs,
  username,
  ...
}:

{
  imports = [
    inputs.zen-browser.homeModules.default
    ./fish.nix
    ./starship.nix
    ./spicetify.nix
    ./kitty.nix
    ./noctalia
    ./hyprland
    ./zen-browser.nix
    ./git.nix
    ./nvim
    ./zed.nix
    ./vesktop
    ./obsidian.nix
    ./luciole
    ./opencode
    ./hermes.nix
    ./hermes-codespace.nix
    ./packages.nix
  ];

  # --- Home identity ---
  home.username = username;
  home.homeDirectory = "/home/${username}";
  home.stateVersion = "26.05";

  # --- GTK ---
  # Luciole only follows the user-set GTK font, so mirror Noctalia's font.
  gtk = {
    enable = true;
    font = {
      name = config.programs.noctalia.settings.shell.font_family;
      size = 11;
    };
    iconTheme = {
      package = pkgs.tela-icon-theme;
      name = "Tela";
    };
  };

  # --- Pointer cursor ---
  home.pointerCursor = {
    enable = true;
    package = pkgs.bibata-cursors;
    name = "Bibata-Modern-Classic";
    size = 24;
    gtk.enable = true;
    x11.enable = true;
    hyprcursor.enable = true;
  };
}
