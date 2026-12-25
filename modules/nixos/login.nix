# Ly display manager and login animation.
{ pkgs, ... }:

{
  # --- Display manager ---
  services.displayManager.ly = {
    enable = true;
    settings = {
      animate = true;
      animation = "dur_file";
      bigclock = true;
      bigclock_fg = "0x00C8A5FF";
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

  # --- GNOME keyring ---
  services.gnome.gnome-keyring.enable = true;

  # --- Ly GNOME keyring PAM service ---
  security.pam.services.ly.enableGnomeKeyring = true;
}
