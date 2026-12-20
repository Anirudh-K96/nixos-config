# NixOS module entry point.
{ ... }:

{
  imports = [
    ./nix.nix
    ./home-manager.nix
    ./boot.nix
    ./power.nix
    ./graphics.nix
    ./networking.nix
    ./desktop.nix
    ./services.nix
    ./programs.nix
    ./users.nix
    ./packages.nix
  ];
}
