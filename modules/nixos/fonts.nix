# System fonts.
{ pkgs, ... }:

{
  # --- Fonts ---
  fonts.packages = with pkgs; [
    adwaita-fonts
    nerd-fonts.jetbrains-mono
    nerd-fonts.geist-mono
  ];
}
