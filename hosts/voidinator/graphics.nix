# Intel integrated graphics and NVIDIA MX450 (PRIME offload) for voidinator.
{ config, pkgs, ... }:

{
  # --- Intel iGPU ---
  hardware.graphics.extraPackages = with pkgs; [
    intel-media-driver # Intel Iris Xe (Gen11+, Tiger Lake+)
  ];

  # --- NVIDIA PRIME offload ---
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
      intelBusId = "PCI:0:2:0";
      nvidiaBusId = "PCI:1:0:0";
      offload = {
        enable = true;
        enableOffloadCmd = true;
      };
    };
  };

  # --- Graphics diagnostics ---
  environment.systemPackages = with pkgs; [
    vulkan-tools
    mesa-demos
    libva-utils
  ];
}
