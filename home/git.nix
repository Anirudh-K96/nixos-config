# Git and GitHub CLI configuration.
{ ... }:

{
  # --- Git ---
  programs.git = {
    enable = true;
    settings = {
      user.name = "Anirudh-K96";
      user.email = "anirudh.kosgi@gmail.com";
      init.defaultBranch = "main";
    };
  };

  # --- GitHub CLI ---
  programs.gh = {
    enable = true;
    gitCredentialHelper.enable = true;
  };
}
