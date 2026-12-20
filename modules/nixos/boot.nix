# Bootloader, swap resume, and kernel parameters.
{ ... }:

{
  # --- GRUB ---
  boot.loader = {
    grub = {
      enable = true;
      efiSupport = true;
      device = "nodev";
      configurationLimit = 5;
      useOSProber = true;
      theme = ../../themes/grub-of-tsushima-black;
    };
    efi = {
      canTouchEfiVariables = true;
      efiSysMountPoint = "/boot/efi";
    };
  };

  # --- Kernel parameters ---
  boot.resumeDevice = "/dev/disk/by-uuid/2873b7f2-11b3-454c-8811-d2e264479a81";
  boot.kernelParams = [
    "resume=UUID=2873b7f2-11b3-454c-8811-d2e264479a81"
    "i915.enable_fbc=1"
    "i915.enable_psr=1"
    "i915.enable_dc=-1"
  ];
}
