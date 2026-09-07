{ pkgs, ... }:

{
  home.packages = with pkgs; [
    gnomeExtensions.blur-my-shell
    gnomeExtensions.user-themes
    gnomeExtensions.rounded-window-corners-reborn
    gnomeExtensions.dash-to-dock
    gnomeExtensions.logo-menu
    gnomeExtensions.unblank
    gnomeExtensions.saturation-extension
    gnomeExtensions.caffeine
    gnome-tweaks
    gnomeExtensions.gsconnect
  ];

  dconf.settings."org/gnome/shell" = {
    enabled-extensions = [
      "blur-my-shell@aunetx"
      "dash-to-dock@micxgx.gmail.com"
      "rounded-window-corners@fxgn"
      "user-theme@gnome-shell-extensions.gcampax.github.com"
      "logomenu@aryan_k"
      "unblank@sun.wxg@gmail.com"
      "saturation-extension@zb3.me"
      #"caffeine@patapon.info"
    ];
  };

  dconf.settings."org/gnome/settings-daemon/plugins.power" = {
    lid-close-suspend-with-external-monitor = false;
  };

  dconf.settings."org/gnome/settings-daemon/plugins/media-keys" = {
    custom-keybindings = [
      "/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/custom0/"
    ];
  };

  dconf.settings."org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/custom0" = {
    name = "Kitty Terminal";
    command = "kitty";
    binding = "<Super>Return";
  };

}
