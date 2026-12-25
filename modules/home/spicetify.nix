# Spicetify configuration.
{ inputs, pkgs, ... }:

{
  imports = [ inputs.spicetify-nix.homeManagerModules.default ];

  # --- Spicetify ---
  programs.spicetify =
    let
      spicePkgs = inputs.spicetify-nix.legacyPackages.${pkgs.stdenv.hostPlatform.system};
    in
    {
      enable = true;
      theme = spicePkgs.themes.comfy;

      enabledExtensions = with spicePkgs.extensions; [
        adblock
        shuffle
        fullScreen
        coverAmbience
      ];
    };
}
