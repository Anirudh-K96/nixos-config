# Bootloader and kernel parameters.
{ ... }:

{
  # --- Limine ---
  boot.loader = {
    limine = {
      enable = true;
      efiSupport = true;
      maxGenerations = 5;
      style = {
        wallpapers = [ ../../assets/limine.jpg ];
        wallpaperStyle = "stretched";
        interface = {
          branding = "voidinator";
          brandingColor = "c8a5ff";
          helpColor = "b58fff";
          helpColorBright = "ebdeff";
        };
        graphicalTerminal = {
          palette = "000000;ff6f9b;a8e6cf;d8b4ff;b58fff;c79aff;e0c1ff;e8d8ff";
          brightPalette = "4c3a70;ff8cb3;b8f0d8;e6d1ff;c9a8ff;d4b8ff;f0e0ff;f5f0ff";
          foreground = "e8d8ff";
          background = "ff000000";
          margin = 0;
        };
      };
    };
    efi = {
      canTouchEfiVariables = true;
      efiSysMountPoint = "/boot";
    };
  };
}
