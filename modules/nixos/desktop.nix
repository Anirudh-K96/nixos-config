# Desktop environment, display manager, Hyprland, and fonts.
{ pkgs, pkgs-unstable, ... }:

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
  environment.etc."ly/blackhole.dur".source = ../../assets/ly-blackhole-minimal.dur;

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
