{
  description = "Voidinator's Flake";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-26.11";
    nixpkgs-unstable.url = "github:nixos/nixpkgs/nixos-unstable";
    home-manager = {
      url = "github:nix-community/home-manager/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    spicetify-nix = {
      url = "github:Gerg-L/spicetify-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    zen-browser = {
      url = "github:0xc000022070/zen-browser-flake";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.home-manager.follows = "home-manager";
    };
    noctalia = {
      url = "github:noctalia-dev/noctalia";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    hermes-agent = {
      url = "github:NousResearch/hermes-agent";
      inputs.home-manager.follows = "home-manager";
    };
  };

  outputs =
    {
      self,
      nixpkgs,
      nixpkgs-unstable,
      ...
    }@inputs:
    let
      system = "x86_64-linux";
      # --- Personal identity (edit for a new user) ---
      username = "anirudh";
      gitName = "Anirudh-K96";
      gitEmail = "anirudh.kosgi@gmail.com";
      pkgs-unstable = import nixpkgs-unstable {
        inherit system;
        config.allowUnfree = true;
      };
    in
    {
      formatter.${system} = nixpkgs.legacyPackages.${system}.nixfmt-tree;

      checks.${system}.ly-dur-format = import ./checks/ly-dur-format.nix {
        pkgs = nixpkgs.legacyPackages.${system};
        asset = ./assets/lilac-blackhole-braille-balanced.dur;
      };

      nixosConfigurations.voidinator = nixpkgs.lib.nixosSystem {
        specialArgs = {
          inherit
            inputs
            pkgs-unstable
            username
            gitName
            gitEmail
            ;
        };
        modules = [ ./hosts/voidinator ];
      };
    };
}
