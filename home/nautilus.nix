{ lib, pkgs, ... }:

{
  home.environment.sessionVariables = {
    GTK_ICON_THEME = "Adwaita";
  };
}