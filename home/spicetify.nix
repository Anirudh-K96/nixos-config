{ inputs, pkgs, ... }:
{
  # 1. Import the module directly from inputs
  imports = [ inputs.spicetify-nix.homeManagerModules.default ];

  # 2. Configure the program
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
