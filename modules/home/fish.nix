# Fish shell configuration.
{ osConfig, ... }:

let
  host = osConfig.networking.hostName;
in
{
  # --- Fish ---
  programs.fish = {
    enable = true;
    interactiveShellInit = ''
      set -g fish_greeting ""
      pfetch
      set -g fish_color_autosuggestion "#4c3a70"
    '';
    shellAliases = {
      ll = "ls -l";
      update = "cd /etc/nixos; nix flake update; sudo nixos-rebuild switch --flake /etc/nixos/#${host}";
      rebuild = "sudo nixos-rebuild switch --flake /etc/nixos/#${host}";
    };
    functions = {
      refresh-icons = ''
        gtk-update-icon-cache -f -t ~/.local/share/icons/hicolor
        echo "Icon cache refreshed."
      '';
      sync = ''
        if test (count $argv) -eq 0
          echo "usage: sync \"commit message\""
          return 1
        end
        git -C /etc/nixos add -A
        and git -C /etc/nixos commit -m "$argv"
        and git -C /etc/nixos push
      '';
    };
  };
}
