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

  # --- Screen shader ---
  xdg.configFile."hypr/shaders/screen-tune.glsl".source = ./screen-tune.glsl;
}
