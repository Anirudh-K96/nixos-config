# Bootloader, swap resume, and kernel parameters.
{ lib, ... }:

{
  # --- Limine ---
  boot.loader = {
    limine = {
      enable = true;
      efiSupport = true;
      secureBoot.enable = true;
      maxGenerations = 5;
      extraEntries = ''
        /Windows
          protocol: efi
          path: guid(c7882bee-5fea-4762-a523-ae5415e0f310):/EFI/Microsoft/Boot/bootmgfw.efi
      '';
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

  # --- Boot filesystem (p4, FAT32 ESP) ---
  fileSystems."/boot".device =
    lib.mkForce "/dev/disk/by-partuuid/63ff4491-3bff-4706-89f8-1136702d01e6";
  fileSystems."/boot".fsType = lib.mkForce "vfat";
  fileSystems."/boot".options = lib.mkForce [ "umask=0077" ];

  # --- Windows ESP (p1, left unmounted) ---
  fileSystems."/boot/efi".enable = false;

  # --- Kernel parameters ---
  boot.resumeDevice = "/dev/disk/by-uuid/2873b7f2-11b3-454c-8811-d2e264479a81";
}
