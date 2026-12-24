# Desktop environment, display manager, Hyprland, and fonts.
{ pkgs, pkgs-unstable, ... }:

let
  # Cozette 6x13 keeps the 170x48 animation fitting the 1366x768 console.
  # nixpkgs leaves U+2800 out of its codepoint set, so add it explicitly.
  consoleFont = pkgs.cozette.override {
    codepoints = [ "U+2800" ] ++ import (pkgs.path + "/pkgs/by-name/co/cozette/default-codepoints.nix");
  };

  # Ly 1.5.0 console palette and corner customization.
  # - bigclock_fg: dedicated foreground for the big clock (defaults to UI fg)
  #   value "0x00AA00AA" maps to console palette slot 5, which console.colors
  #   below sets to #C8A5FF (LILAC). If unset, uses default fg.
  # - corner_top_left / corner_bottom_left: empty string removes corner widgets
  #   (replaces deprecated hide_key_hints and hide_version_string).
  # - console.colors: 16-color LILAC AMOLED palette for VT
in
{
  # --- Display manager ---
  services.displayManager.ly = {
    enable = true;
    settings = {
      animate = true;
      animation = "dur_file";
      bigclock = true;
      bigclock_fg = "0x00AA00AA";
      corner_bottom_left = "";
      corner_top_left = "";
      dur_file_path = "/etc/ly/blackhole.dur";
      dur_offset_alignment = "center";
      dur_x_offset = 0;
      dur_y_offset = 0;
      full_color = true;
    };
    package = pkgs.ly;
  };

  # --- Ly animation ---
  environment.etc."ly/blackhole.dur".source = ../../assets/lilac-blackhole-braille-balanced.dur;

  # --- Console font and palette ---
  console.packages = [ consoleFont ];
  console.font = "${consoleFont}/share/consolefonts/cozette6x13.psfu";
  # LILAC 16-color palette. The Linux VT quantises Ly's truecolor SGR output
  # to these slots: animation uses 7/8/13/15 (subtle, dim surface, rose,
  # foreground) and the big clock uses slot 5 for #C8A5FF.
  console.colors = [
    "000000"
    "ff6f9b"
    "a8e6cf"
    "d8b4ff"
    "b58fff"
    "c8a5ff"
    "4c3a70"
    "c79aff"
    "4c3a70"
    "ff6f9b"
    "a8e6cf"
    "d8b4ff"
    "b58fff"
    "e0c1ff"
    "4c3a70"
    "e8d8ff"
  ];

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
    "org.freedom.impl.portal.FileChooser" = [ "luciole" ];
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
