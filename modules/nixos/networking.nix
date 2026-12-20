# Network and modem management.
{ ... }:

{
  # --- NetworkManager ---
  networking.networkmanager.enable = true;
  networking.networkmanager.wifi.powersave = true;

  # --- ModemManager ---
  networking.modemmanager.enable = false;
}
