# Intel integrated graphics and NVIDIA MX450 (PRIME offload).
{ config, pkgs, ... }:

{
  # --- Graphics drivers ---
  hardware.graphics = {
    enable = true;

    extraPackages = with pkgs; [
      intel-media-driver # Intel Iris Xe (Gen11+, Tiger Lake+)
    ];
  };

  services.xserver.videoDrivers = [ "nvidia" ];

  hardware.nvidia = {
    package = config.boot.kernelPackages.nvidiaPackages.legacy_580;
    open = false;
    gsp.enable = false;
    modesetting.enable = true;

    powerManagement = {
      enable = true;
      finegrained = true;
    };

    prime = {
      offload = {
        enable = true;
        enableOffloadCmd = true;
      };
      intelBusId = "PCI:0:2:0";
      nvidiaBusId = "PCI:1:0:0";
    };
  };
}
