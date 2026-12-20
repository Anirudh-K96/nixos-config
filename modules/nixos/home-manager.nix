# NixOS Home Manager integration.
{ inputs, pkgs-unstable, ... }:

{
  imports = [
    inputs.home-manager.nixosModules.home-manager
  ];

  # --- Home Manager ---
  home-manager = {
    extraSpecialArgs = { inherit inputs pkgs-unstable; };
    useGlobalPkgs = true;
    useUserPackages = true;
    users.anirudh = import ../../home;
  };
}
