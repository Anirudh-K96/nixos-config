# System services: keyd and Bluetooth.
{ ... }:

{
  # --- Keyboard ---
  services.keyd = {
    enable = true;
    keyboards = {
      default = {
        ids = [ "*" ]; # Apply to all keyboards
        settings = {
          main = {
            rightshift = "/";
          };
        };
      };
    };
  };

  # --- Bluetooth ---
  hardware.bluetooth.enable = true;
  services.blueman.enable = true;
}
