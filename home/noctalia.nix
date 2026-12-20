# Noctalia shell configuration.
{ inputs, pkgs-unstable, ... }:

{
  imports = [
    inputs.noctalia.homeModules.default
  ];

  # --- Noctalia ---
  programs.noctalia = {
    enable = true;
    package = pkgs-unstable.noctalia;

    settings = {
      shell.font_family = "Adwaita Sans";

      theme = {
        mode = "dark";
        source = "builtin";
        builtin = "Catppuccin";
      };

      wallpaper = {
        enabled = true;
        default.path = "${pkgs-unstable.noctalia}/share/noctalia/assets/noctalia-wallpaper.png";
      };

      plugins = {
        enabled = [ "noctalia/screen_recorder" ];
      };
    };
  };
}
