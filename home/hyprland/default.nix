# Hyprland configuration via Home Manager.
{ ... }:

{
  # --- Hyprland ---
  wayland.windowManager.hyprland = {
    enable = true;
    configType = "lua";
    package = null;
    portalPackage = null;
    extraConfig = builtins.readFile ./hyprland.lua;
  };
}
