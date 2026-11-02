{ pkgs, ... }:

{
  programs.git = {
    enable = true;
    settings = {
      user.name = "Anirudh Kosgi";
      user.email = "anirudh.kosgi@gmail.com";
      init.defaultBranch = "main";
    };
  };

  # GitHub CLI doubles as a credential helper for HTTPS
  programs.gh = {
    enable = true;
    gitCredentialHelper.enable = true;
  };
}
