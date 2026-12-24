# Desktop environment, display manager, Hyprland, and fonts.
{ pkgs, pkgs-unstable, ... }:

let
  # Cozette 6x13 keeps the 170x48 animation fitting the 1366x768 console.
  # nixpkgs leaves U+2800 out of its codepoint set, so add it explicitly.
  consoleFont = pkgs.cozette.override {
    codepoints = [ "U+2800" ] ++ import (pkgs.path + "/pkgs/by-name/co/cozette/default-codepoints.nix");
  };
in
{
  # --- Display manager ---
  services.displayManager.ly = {
    enable = true;
    settings = {
      animate = true;
      animation = "dur_file";
      bigclock = true;
      dur_file_path = "/etc/ly/blackhole.dur";
      dur_offset_alignment = "center";
      dur_x_offset = 0;
      dur_y_offset = 0;
      hide_key_hints = true;
      load = true;
    };
  };

  # --- Ly animation ---
  environment.etc."ly/blackhole.dur".source = ../../assets/lilac-blackhole-braille-balanced.dur;

  # --- Console font ---
  console.packages = [ consoleFont ];
  console.font = "${consoleFont}/share/consolefonts/cozette6x13.psfu";

  # --- Hyprland ---
  programs.hyprland.enable = true;

  # --- Audio ---
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    pulse.enable = true;
    wireplumber.enable = true;
  };
  security.rtkit.enable = true;

  # --- Removable drives ---
  services.udisks2.enable = true;
  services.gvfs.enable = true;

  # --- XDG Desktop Portal ---
  xdg.portal.extraPortals = [
    pkgs-unstable.luciole
  ];
  xdg.portal.config.hyprland = {
    default = [
      "hyprland"
      "gtk"
    ];
    "org.freedesktop.impl.portal.FileChooser" = [ "luciole" ];
  };

  # --- Environment ---
  environment.sessionVariables.NIXOS_OZONE_WL = "1";

  # --- Input ---
  services.libinput.enable = true;

  # --- Fonts ---
  fonts.packages = with pkgs; [
    adwaita-fonts
    nerd-fonts.jetbrains-mono
    nerd-fonts.geist-mono
  ];
}
