# Host definition for voidinator (imports and host identity).
{ ... }:

{
  imports = [
    ./hardware-configuration.nix
    ../../modules/nixos
  ];

  # --- Host identity ---
  networking.hostName = "voidinator";
  time.timeZone = "Asia/Kolkata";
  system.stateVersion = "26.05";
}
