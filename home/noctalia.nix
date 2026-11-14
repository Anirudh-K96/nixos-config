{ inputs, ... }:
{
  imports = [
    inputs.noctalia.homeModules.default
  ];

  programs.noctalia = {
    enable = true;

    settings = {
      theme = {
        mode = "dark";
        source = "builtin";
        builtin = "Catppuccin";
      };

      wallpaper = {
        enabled = true;
        default.path = "/run/current-system/sw/share/backgrounds/gnome/adwaita-l.jpg";
      };

      plugins = {
        enabled = [ "noctalia/screen_recorder" ];
      };
    };
  };
}
