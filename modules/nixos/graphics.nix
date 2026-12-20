# Intel integrated graphics support.
{ pkgs, ... }:

{
  # --- Graphics drivers ---
  hardware.graphics = {
    enable = true;

    extraPackages = with pkgs; [
      intel-media-driver # Intel Iris Xe (Gen11+, Tiger Lake+)
      intel-vaapi-driver # Legacy for older Intel
      libvdpau-va-gl
    ];
  };
}
