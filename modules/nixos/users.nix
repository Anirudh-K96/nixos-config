# User account definition.
{ pkgs, ... }:

{
  # --- User account ---
  users.users.anirudh = {
    isNormalUser = true;
    extraGroups = [ "wheel" ];
    shell = pkgs.fish;
  };
}
