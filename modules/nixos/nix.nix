# Nix daemon settings and unfree package support.
{ ... }:

{
  # --- Nix settings ---
  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];

  nixpkgs.config.allowUnfree = true;
}
