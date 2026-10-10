{ lib, home-pkg, ... }:

{
  home-manager.users.anirudh = {
    home.environment.sessionVariables = {
      GTK_ICON_THEME = "Adwaita";
    };
  };
}
