# Kitty terminal configuration.
{ ... }:

{
  # --- Kitty ---
  programs.kitty = {
    enable = true;

    font = {
      name = "GeistMono Nerd Font";
      size = 13;
    };

    settings = {
      background_opacity = "0.75";
      confirm_os_window_close = 0;
      window_padding_width = 10;
      hide_window_decorations = "yes";

      # Lilac AMOLED Colors
      foreground = "#e8d8ff";
      background = "#000000";
      selection_foreground = "#e8d8ff";
      selection_background = "#110d1a";
      cursor = "#e8d8ff";
      cursor_text_color = "#000000";
      url_color = "#b58fff";

      # Full 16-color palette (Standard)
      color0 = "#000000"; # Black / base
      color1 = "#ff6f9b"; # Red / love
      color2 = "#a8e6cf"; # Green / pine
      color3 = "#d8b4ff"; # Yellow / gold
      color4 = "#b58fff"; # Blue / iris
      color5 = "#e0c1ff"; # Magenta / rose
      color6 = "#4c3a70"; # Cyan / overlay
      color7 = "#c79aff"; # White (light gray) / subtle

      # Bright colors
      color8 = "#110d1a"; # Bright black (dim surface)
      color9 = "#ff6f9b"; # Bright red
      color10 = "#a8e6cf"; # Bright green
      color11 = "#d8b4ff"; # Bright yellow
      color12 = "#b58fff"; # Bright blue
      color13 = "#e0c1ff"; # Bright magenta
      color14 = "#4c3a70"; # Bright cyan
      color15 = "#e8d8ff"; # Bright white

      # Tabs
      active_tab_foreground = "#000000";
      active_tab_background = "#b58fff";
      inactive_tab_foreground = "#c79aff";
      inactive_tab_background = "#110d1a";

      # Windows
      active_border_color = "#b58fff";
      inactive_border_color = "#110d1a";
    };

    extraConfig = ''
      linux_display_server x11
    '';
  };
}
