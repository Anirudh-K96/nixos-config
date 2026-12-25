# User account definition.
{ pkgs, username, ... }:

{
  # --- User account ---
  users.users.${username} = {
    isNormalUser = true;
    extraGroups = [ "wheel" ];
    shell = pkgs.fish;
  };
}
