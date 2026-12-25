# XDG desktop portals.
{ pkgs-unstable, ... }:

{
  # --- Portal ---
  xdg.portal.extraPortals = [
    pkgs-unstable.luciole
  ];
  xdg.portal.config.hyprland = {
    default = [
      "hyprland"
      "gtk"
    ];
    "org.freedom.impl.portal.FileChooser" = [ "luciole" ];
  };
}
