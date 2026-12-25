# Noctalia shell configuration.
{
  inputs,
  lib,
  pkgs-unstable,
  ...
}:

let
  tomlSettings = builtins.fromTOML (builtins.readFile ./settings.toml);
in
{
  imports = [
    inputs.noctalia.homeModules.default
  ];

  # --- Noctalia ---
  programs.noctalia = {
    enable = true;
    package = pkgs-unstable.noctalia;

    settings = lib.recursiveUpdate tomlSettings {
      shell.font_family = "Adwaita Sans";

      theme = {
        mode = "dark";
        source = "custom";
        custom_palette = "Lilac AMOLED";
        builtin = "Noctalia";
        wallpaper_scheme = "m3-rainbow";
      };

      wallpaper = {
        enabled = true;
        default.path = "${pkgs-unstable.noctalia}/share/noctalia/assets/noctalia-wallpaper.png";
      };

      plugins = {
        enabled = [ "noctalia/screen_recorder" ];
      };

      widget = {
        Logo.custom_image = "${pkgs-unstable.noctalia}/share/noctalia/assets/images/distros/nixos.svg";
        control-center.custom_image = "${../../../assets/noctalia/NixOS.svg}";
        launcher.custom_image = "${pkgs-unstable.noctalia}/share/noctalia/assets/images/distros/nixos.svg";
      };
    };

    customPalettes."Lilac AMOLED" = builtins.fromJSON (builtins.readFile ./lilac-amoled-palette.json);
  };
}
