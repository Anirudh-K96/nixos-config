# NixOS Home Manager integration.
{
  inputs,
  pkgs-unstable,
  username,
  gitName,
  gitEmail,
  ...
}:

{
  imports = [
    inputs.home-manager.nixosModules.home-manager
  ];

  # --- Home Manager ---
  home-manager = {
    extraSpecialArgs = {
      inherit
        inputs
        pkgs-unstable
        username
        gitName
        gitEmail
        ;
    };
    useGlobalPkgs = true;
    useUserPackages = true;
    users.${username} = import ../home;
  };
}
