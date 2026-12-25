# Hyprland desktop, removable drives, session environment, and input.
{ ... }:

{
  # --- Hyprland ---
  programs.hyprland.enable = true;

  # --- Removable drives ---
  services.udisks2.enable = true;
  services.gvfs.enable = true;

  # --- Environment ---
  environment.sessionVariables.NIXOS_OZONE_WL = "1";

  # --- Input ---
  services.libinput.enable = true;
}
