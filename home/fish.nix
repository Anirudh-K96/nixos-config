# Fish shell configuration.
{ ... }:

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
      update = "cd /etc/nixos; nix flake update; sudo nixos-rebuild switch --flake /etc/nixos/#voidinator";
      rebuild = "sudo nixos-rebuild switch --flake /etc/nixos/#voidinator";
    };
    functions = {
      refresh-icons = ''
        gtk-update-icon-cache -f -t ~/.local/share/icons/hicolor
        echo "Icon cache refreshed."
      '';
    };
  };
}
