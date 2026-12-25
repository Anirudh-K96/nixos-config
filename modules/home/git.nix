# Git and GitHub CLI configuration.
{ gitName, gitEmail, ... }:

{
  # --- Git ---
  programs.git = {
    enable = true;
    settings = {
      user.name = gitName;
      user.email = gitEmail;
      init.defaultBranch = "main";
    };
  };

  # --- GitHub CLI ---
  programs.gh = {
    enable = true;
    gitCredentialHelper.enable = true;
  };
}
