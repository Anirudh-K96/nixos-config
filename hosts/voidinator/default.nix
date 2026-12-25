# Host definition for voidinator (imports and host identity).
{ ... }:

{
  imports = [
    ./hardware-configuration.nix
    ../../modules/nixos
  ];

  # --- Host identity ---
  networking.hostName = "voidinator";
  time.timeZone = "Asia/Kolkata";
  system.stateVersion = "26.05";

  # --- Boot ---
  boot.loader.limine.secureBoot.enable = true;
  boot.loader.limine.extraEntries = ''
    /Windows
      protocol: efi
      path: guid(c7882bee-5fea-4762-a523-ae5415e0f310):/EFI/Microsoft/Boot/bootmgfw.efi
  '';
  boot.resumeDevice = "/dev/disk/by-uuid/2873b7f2-11b3-454c-8811-d2e264479a81";

  # --- GPU bus IDs ---
  hardware.nvidia.prime.intelBusId = "PCI:0:2:0";
  hardware.nvidia.prime.nvidiaBusId = "PCI:1:0:0";
}
